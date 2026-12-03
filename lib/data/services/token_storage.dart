// lib/data/services/token_storage.dart
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_constants.dart';

/// Penyimpanan token & sesi login secara lokal memakai SharedPreferences.
/// Mola API token format: "14|xxxxxxxx" (bukan JWT, tidak ada expiry di token).
class TokenStorage {
  static const String _keyCachedProfile = 'cached_profile';

  /// Simpan access token setelah login berhasil.
  /// Mola API tidak mengembalikan refresh token.
  static Future<void> saveToken(String accessToken) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.keyAuthToken, accessToken);
  }

  /// Ambil access token setiap kali request butuh autentikasi.
  static Future<String?> getAccessToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(AppConstants.keyAuthToken);
  }

  /// Cache profil (JSON dari /profile) agar sesi tetap bisa dipulihkan saat offline.
  static Future<void> saveProfile(Map<String, dynamic> json) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyCachedProfile, jsonEncode(json));
  }

  static Future<Map<String, dynamic>?> getCachedProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_keyCachedProfile);
    if (raw == null) return null;
    try {
      return jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  /// Hapus semua data sesi (dipanggil saat logout / token tidak valid).
  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.keyAuthToken);
    await prefs.remove(_keyCachedProfile);
    await prefs.remove(AppConstants.keyUserId);
    await prefs.remove(AppConstants.keyUserRole);
  }

  /// Mola API token bukan JWT (format: "14|xxxxxxxx"), jadi tidak bisa cek expiry dari token.
  /// Mengembalikan false (tidak kedaluwarsa) — server yang akan menolak dengan 401 kalau token tidak valid.
  static bool isTokenExpired(String token) => false;
}