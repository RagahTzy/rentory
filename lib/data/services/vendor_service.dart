// lib/data/services/vendor_service.dart
//
// Service untuk mengelola data vendor (toko) di local storage (Hive).
// Digunakan untuk registrasi pengusaha baru & pengelolaan toko existing.

import 'dart:math';

import 'package:hive_flutter/hive_flutter.dart';
import '../models/vendor.dart';

class VendorService {
  static const String _boxName = 'vendors';
  static const String _keyPrefix = 'vendor_';

  /// Buka box Hive (dipanggil sekali di main.dart setelah Hive.initFlutter)
  static Future<Box> openBox() async {
    if (!Hive.isBoxOpen(_boxName)) {
      return await Hive.openBox(_boxName);
    }
    return Hive.box(_boxName);
  }

  /// Simpan vendor baru atau update existing
  /// Return vendor yang disimpan (dengan id yang sama)
  static Future<Vendor> saveVendor(Vendor vendor) async {
    final box = await openBox();
    await box.put('$_keyPrefix${vendor.id}', vendor.toJson());
    return vendor;
  }

  /// Ambil vendor by ID
  static Future<Vendor?> getVendorById(String id) async {
    final box = await openBox();
    final json = box.get('$_keyPrefix$id');
    if (json == null) return null;
    return Vendor.fromJson(Map<String, dynamic>.from(json));
  }

  /// Ambil vendor by userId (Mola API user ID)
  static Future<Vendor?> getVendorByUserId(String userId) async {
    final box = await openBox();
    for (final key in box.keys) {
      final json = box.get(key);
      if (json != null) {
        final vendor = Vendor.fromJson(Map<String, dynamic>.from(json));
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
        final vendor = Vendor.fromJson(Map<String, dynamic>.from(json));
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
        final vendor = Vendor.fromJson(Map<String, dynamic>.from(json));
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

  /// Hapus vendor
  static Future<void> deleteVendor(String id) async {
    final box = await openBox();
    await box.delete('$_keyPrefix$id');
  }

  /// Cek apakah userId sudah punya vendor
  static Future<bool> hasVendor(String userId) async {
    final vendor = await getVendorByUserId(userId);
    return vendor != null;
  }

  /// Generate ID vendor baru (vnd_XXX)
  static Future<String> generateVendorId() async {
    final box = await openBox();
    int maxNum = 0;
    for (final key in box.keys) {
      final str = key.toString().replaceFirst(_keyPrefix, '');
      if (str.startsWith('vnd_')) {
        final numStr = str.substring(4);
        final num = int.tryParse(numStr) ?? 0;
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