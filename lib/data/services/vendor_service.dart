// lib/data/services/vendor_service.dart
//
// Service untuk mengelola data vendor (toko) di local storage (Hive).
// Digunakan untuk registrasi pengusaha baru & pengelolaan toko existing.

import 'dart:convert';
import 'dart:math';

import 'package:hive_flutter/hive_flutter.dart';
import '../mock/vendor_mock.dart' as mock;
import '../models/vendor.dart';
import 'app_notify.dart';

class VendorService {
  /// Toko milik user (Mola user ID). Satu pintu untuk semua layar.
  ///
  /// Urutan: Hive DULU (toko hasil daftar/edit di aplikasi), baru vendor_mock.
  /// Jadi kalau toko mock diedit lewat Profil Toko, salinan di Hive yang dipakai.
  static Future<Vendor?> findByUserId(String userId) async {
    return await getVendorByUserId(userId) ?? mock.getVendorByUserId(userId);
  }

  static const String _boxName = 'vendors';
  static const String _keyPrefix = 'vendor_';

  /// Buka box Hive (dipanggil sekali di main.dart setelah Hive.initFlutter)
  static Future<Box> openBox() async {
    if (!Hive.isBoxOpen(_boxName)) {
      return await Hive.openBox(_boxName);
    }
    return Hive.box(_boxName);
  }

  /// Vendor → Map yang isinya tipe dasar saja.
  /// `vendor.toJson()` menaruh objek BankAccount apa adanya di 'rekening'
  /// (tanpa explicit_to_json), dan Hive menolak tipe tanpa adapter.
  static Map<String, dynamic> _toBox(Vendor vendor) =>
      {...vendor.toJson(), 'rekening': vendor.rekening.toJson()};

  /// Map dari Hive → Vendor. Map bersarang dari Hive bertipe
  /// `Map<dynamic, dynamic>`, jadi dikonversi dalam (deep) dulu.
  static Vendor _fromBox(dynamic raw) =>
      Vendor.fromJson(jsonDecode(jsonEncode(raw)) as Map<String, dynamic>);

  /// Simpan vendor baru atau update existing
  /// Return vendor yang disimpan (dengan id yang sama)
  static Future<Vendor> saveVendor(Vendor vendor) async {
    final box = await openBox();
    await box.put('$_keyPrefix${vendor.id}', _toBox(vendor));
    return vendor;
  }

  /// Ambil vendor by ID
  static Future<Vendor?> getVendorById(String id) async {
    final box = await openBox();
    final json = box.get('$_keyPrefix$id');
    if (json == null) return null;
    return _fromBox(json);
  }

  /// Ambil vendor by userId (Mola API user ID)
  static Future<Vendor?> getVendorByUserId(String userId) async {
    final box = await openBox();
    for (final key in box.keys) {
      final json = box.get(key);
      if (json != null) {
        final vendor = _fromBox(json);
        if (vendor.userId == userId) return vendor;
      }
    }
    return null;
  }

  /// Ambil semua vendor aktif (statusVerifikasi == 'aktif')
  static Future<List<Vendor>> getActiveVendors() async {
    final box = await openBox();
    final result = <Vendor>[];
    for (final key in box.keys) {
      final json = box.get(key);
      if (json != null) {
        final vendor = _fromBox(json);
        if (vendor.isActive) result.add(vendor);
      }
    }
    return result;
  }

  /// Ambil vendor by kota (aktif only)
  static Future<List<Vendor>> getVendorsByKota(String kota) async {
    final box = await openBox();
    final result = <Vendor>[];
    for (final key in box.keys) {
      final json = box.get(key);
      if (json != null) {
        final vendor = _fromBox(json);
        if (vendor.isActive && vendor.kota.toLowerCase() == kota.toLowerCase()) {
          result.add(vendor);
        }
      }
    }
    return result;
  }

  /// Ambil vendor nearby (Haversine, aktif only)
  static Future<List<Vendor>> getNearbyVendors(
    double userLat,
    double userLng, {
    double radiusKm = 10,
  }) async {
    final active = await getActiveVendors();
    return active
        .where((v) => _haversine(userLat, userLng, v.latitude, v.longitude) <= radiusKm)
        .toList()
      ..sort((a, b) => _haversine(userLat, userLng, a.latitude, a.longitude)
          .compareTo(_haversine(userLat, userLng, b.latitude, b.longitude)));
  }

  /// Versi sinkron untuk layar (box sudah dibuka di main.dart): vendor_mock
  /// ditimpa salinan Hive + toko baru. Satu sumber untuk semua layar, supaya
  /// perubahan Profil Toko terlihat oleh penyewa.
  static List<Vendor> allVendorsNow() {
    final byId = {for (final v in mock.mockVendors) v.id: v};
    if (Hive.isBoxOpen(_boxName)) {
      final box = Hive.box(_boxName);
      for (final key in box.keys) {
        final raw = box.get(key);
        if (raw == null) continue;
        try {
          final v = _fromBox(raw);
          byId[v.id] = v;
        } catch (_) {
          // data rusak di Hive diabaikan
        }
      }
    }
    return byId.values.toList();
  }

  static Vendor? vendorById(String id) {
    for (final v in allVendorsNow()) {
      if (v.id == id) return v;
    }
    return null;
  }

  /// Toko aktif saja (toko menunggu/ditolak tidak tampil ke penyewa).
  static List<Vendor> activeVendorsNow() => allVendorsNow().where((v) => v.isActive).toList();

  /// Semua toko (semua status): vendor_mock ditimpa salinan Hive (id sama),
  /// ditambah toko baru hasil "Daftar Toko". Dipakai admin.
  static Future<List<Vendor>> allVendors() async {
    final box = await openBox();
    final byId = {for (final v in mock.mockVendors) v.id: v};
    for (final key in box.keys) {
      final json = box.get(key);
      if (json == null) continue;
      try {
        final v = _fromBox(json);
        byId[v.id] = v;
      } catch (_) {
        // data rusak di Hive diabaikan
      }
    }
    return byId.values.toList();
  }

  /// Ubah status verifikasi toko (admin). Disimpan ke Hive, jadi toko mock
  /// pun ikut berubah (salinan Hive menimpa mock).
  static Future<Vendor> setVerificationStatus(Vendor vendor, String status, {String? alasan}) async {
    final saved = await saveVendor(vendor.copyWith(
      statusVerifikasi: status,
      alasanTolak: alasan,
    ));
    final approved = status == 'aktif';
    await AppNotify.user(
      vendor.userId,
      title: approved ? 'Toko disetujui' : 'Pendaftaran toko ditolak',
      body: approved
          ? '${vendor.namaToko} sudah aktif. Keluar lalu masuk lagi untuk membuka Dashboard Toko.'
          : '${vendor.namaToko} ditolak admin: ${alasan ?? '-'}',
      type: approved ? 'booking_confirmed' : 'booking_rejected',
    );
    return saved;
  }

  /// Hapus vendor
  static Future<void> deleteVendor(String id) async {
    final box = await openBox();
    await box.delete('$_keyPrefix$id');
  }

  /// Cek apakah userId sudah punya vendor
  static Future<bool> hasVendor(String userId) async {
    final vendor = await findByUserId(userId);
    return vendor != null;
  }

  /// Generate ID vendor baru (vnd_XXX).
  /// ID di vendor_mock juga dihitung, supaya toko baru tidak bentrok dengan
  /// toko mock (dulu box kosong → 'vnd_001' = sama dengan Sewa Kamera Jaya).
  static Future<String> generateVendorId() async {
    final box = await openBox();
    final ids = [
      ...box.keys.map((k) => k.toString().replaceFirst(_keyPrefix, '')),
      ...mock.mockVendors.map((v) => v.id),
    ];
    int maxNum = 0;
    for (final id in ids) {
      if (id.startsWith('vnd_')) {
        final num = int.tryParse(id.substring(4)) ?? 0;
        if (num > maxNum) maxNum = num;
      }
    }
    return 'vnd_${(maxNum + 1).toString().padLeft(3, '0')}';
  }

  /// Haversine formula untuk jarak (km)
  static double _haversine(double lat1, double lng1, double lat2, double lng2) {
    const R = 6371.0;
    final dLat = _deg2rad(lat2 - lat1);
    final dLng = _deg2rad(lng2 - lng1);
    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_deg2rad(lat1)) * cos(_deg2rad(lat2)) * sin(dLng / 2) * sin(dLng / 2);
    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return R * c;
  }

  static double _deg2rad(double deg) => deg * pi / 180;
}