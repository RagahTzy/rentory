import 'dart:convert';
import 'dart:math';

import 'package:hive_flutter/hive_flutter.dart';
import '../mock/vendor_mock.dart' as mock;
import '../models/vendor.dart';
import 'app_notify.dart';

class VendorService {
  static Future<Vendor?> findByUserId(String userId) async {
    return await getVendorByUserId(userId) ?? mock.getVendorByUserId(userId);
  }

  static const String _boxName = 'vendors';
  static const String _keyPrefix = 'vendor_';

  static Future<Box> openBox() async {
    if (!Hive.isBoxOpen(_boxName)) {
      return await Hive.openBox(_boxName);
    }
    return Hive.box(_boxName);
  }

  static Map<String, dynamic> _toBox(Vendor vendor) =>
      {...vendor.toJson(), 'rekening': vendor.rekening.toJson()};

  static Vendor _fromBox(dynamic raw) =>
      Vendor.fromJson(jsonDecode(jsonEncode(raw)) as Map<String, dynamic>);

  static Future<Vendor> saveVendor(Vendor vendor) async {
    final box = await openBox();
    await box.put('$_keyPrefix${vendor.id}', _toBox(vendor));
    return vendor;
  }

  static Future<Vendor?> getVendorById(String id) async {
    final box = await openBox();
    final json = box.get('$_keyPrefix$id');
    if (json == null) return null;
    return _fromBox(json);
  }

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

  static List<Vendor> activeVendorsNow() => allVendorsNow().where((v) => v.isActive).toList();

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
      }
    }
    return byId.values.toList();
  }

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

  static Future<void> deleteVendor(String id) async {
    final box = await openBox();
    await box.delete('$_keyPrefix$id');
  }

  static Future<bool> hasVendor(String userId) async {
    final vendor = await findByUserId(userId);
    return vendor != null;
  }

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
