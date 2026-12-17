// lib/data/services/auth_service.dart
//
// Autentikasi menggunakan Mola Store API (https://mola.forloop.my.id/api).
// Endpoint: register, login, logout, profile (GET/PUT), avatar (POST/DELETE).
// Token format: "14|xxxxxxxx" (bukan JWT, tidak ada refresh token).

import 'dart:io';

import 'package:http/http.dart' as http;

import '../../core/constants/api_constants.dart';
import '../../core/constants/app_constants.dart';
import '../mock/admin_mock.dart';
import '../models/api_models.dart';
import '../models/user.dart';
import '../models/vendor.dart';
import 'api_client.dart';
import 'platform_service.dart';
import 'token_storage.dart';
import 'vendor_service.dart';

/// Hasil sesi login Mola API: profil dari API + User internal aplikasi.
class AuthSession {
  final MolaUser userApi;
  final MolaProfile? profileApi;
  final User user;
  const AuthSession(this.userApi, this.profileApi, this.user);
}

class AuthService {
  /// Register akun baru.
  /// POST /register {name, email, phone, password, password_confirmation}
  static Future<AuthSession> register({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String passwordConfirmation,
  }) async {
    final json = await ApiClient.post(
      ApiConstants.register,
      auth: false,
      body: {
        'name': name,
        'email': email,
        'phone': phone,
        'password': password,
        'password_confirmation': passwordConfirmation,
      },
    );
    // Bentuk respons /register tidak terdokumentasi pasti. Kalau sudah berisi
    // {user, token} → pakai tokennya. Kalau tidak (mis. hanya data user),
    // akun tetap sudah terbuat → login biasa dengan email & password tadi.
    if (json is Map<String, dynamic> && json['token'] is String && json['user'] is Map) {
      final loginData = LoginData.fromJson(json);
      await TokenStorage.saveToken(loginData.token);
      return await fetchCurrentUser();
    }
    return await loginWithApi(email, password);
  }

  /// Login dengan EMAIL + password langsung (tidak perlu cari username).
  /// POST /login {email, password} → {user, token, token_type}
  static Future<AuthSession> loginWithApi(String email, String password) async {
    final json = await ApiClient.post(
      ApiConstants.login,
      auth: false,
      body: {'email': email, 'password': password},
    );
    final loginData = LoginData.fromJson(json as Map<String, dynamic>);
    await TokenStorage.saveToken(loginData.token);

    try {
      return await fetchCurrentUser();
    } catch (_) {
      // Jangan tinggalkan token "setengah jadi" kalau profil gagal diambil.
      await TokenStorage.clear();
      rethrow;
    }
  }

  /// GET /profile (butuh Bearer token) → {user, profile}
  static Future<AuthSession> fetchCurrentUser() async {
    final json = await ApiClient.get(ApiConstants.profile) as Map<String, dynamic>;
    final profileData = ProfileData.fromJson(json);
    await TokenStorage.saveProfile(json);
    return await _sessionFromProfileData(profileData);
  }

  /// Update profil pengguna.
  /// PUT /profile (butuh Bearer token) — field opsional
  static Future<ProfileData> updateProfile(UpdateProfileRequest request) async {
    final json = await ApiClient.put(
      ApiConstants.updateProfile,
      body: request.toJson(),
    ) as Map<String, dynamic>;
    final profileData = ProfileData.fromJson(json);
    await TokenStorage.saveProfile(json);
    return profileData;
  }

  /// Upload avatar (multipart/form-data).
  /// POST /profile/avatar field `avatar` (file)
  static Future<String> uploadAvatar(String filePath) async {
    final file = http.MultipartFile.fromBytes(
      'avatar',
      await File(filePath).readAsBytes(),
      filename: filePath.split('/').last,
    );
    final json = await ApiClient.postMultipart(
      ApiConstants.uploadAvatar,
      fields: {},
      files: [file],
    ) as Map<String, dynamic>;
    // Response: {success, message, data: {avatar: "url"}}
    final avatarUrl = json['avatar'] as String?;
    if (avatarUrl != null) {
      // Update cached profile
      final cached = await TokenStorage.getCachedProfile();
      if (cached != null) {
        cached['profile'] = {'avatar': avatarUrl};
        await TokenStorage.saveProfile(cached);
      }
    }
    return avatarUrl ?? '';
  }

  /// Hapus avatar.
  /// DELETE /profile/avatar
  static Future<void> deleteAvatar() async {
    await ApiClient.delete(ApiConstants.deleteAvatar);
    // Update cached profile
    final cached = await TokenStorage.getCachedProfile();
    if (cached != null) {
      cached['profile'] = {'avatar': null};
      await TokenStorage.saveProfile(cached);
    }
  }

  /// Dipanggil saat aplikasi dibuka: pulihkan sesi dari token tersimpan.
  /// Mola token tidak punya expiry di token → cek via request ke /profile.
  static Future<AuthSession?> restoreSession() async {
    final token = await TokenStorage.getAccessToken();
    if (token == null) return null;

    // Mola token tidak bisa dicek expiry secara lokal (bukan JWT).
    // Langsung coba fetch profile; kalau 401 → token invalid.
    try {
      return await fetchCurrentUser();
    } on ApiException catch (e) {
      if (e.isUnauthorized) {
        await TokenStorage.clear();
        return null;
      }
      // Gagal jaringan, tapi token mungkin masih berlaku → pakai profil cache.
      final cached = await TokenStorage.getCachedProfile();
      if (cached == null) return null;
      final profileData = ProfileData.fromJson(cached);
      return await _sessionFromProfileData(profileData);
    }
  }

  /// Logout: hapus token di server LALU hapus local storage.
  /// POST /logout (butuh Bearer token)
  static Future<void> logout() async {
    try {
      await ApiClient.post(ApiConstants.logout);
    } finally {
      await TokenStorage.clear();
    }
  }

  static Future<AuthSession> _sessionFromProfileData(ProfileData data) async {
    final user = await userFromMola(data.user, data.profile);
    // Blokir dari admin (Moderasi → Pengguna): sesi tidak dibuat sama sekali.
    final blocked = PlatformService.blockReasonNow(user.id);
    if (blocked != null) {
      await TokenStorage.clear();
      throw ApiException('Akun kamu diblokir admin: $blocked', statusCode: 403);
    }
    // Buku kontak lokal: nama penyewa untuk toko & admin (Mola API tidak punya daftar user).
    try {
      await PlatformService.saveContact(user);
    } catch (_) {
      // Tidak kritis (mis. Hive belum siap): login tetap jalan.
    }
    return AuthSession(data.user, data.profile, user);
  }

  /// Bentuk User aplikasi dari data Mola API.
  ///
  /// Role mapping:
  /// - Mola `role: 'admin'` ATAU ID ada di `admin_mock.dart` (adminUserIds) → App `admin`
  /// - Mola `role: 'customer'` + punya toko di vendor_mock ATAU Hive (VendorService) → App `pengusaha`
  /// - Mola `role: 'customer'` tanpa toko → App `penyewa`
  static Future<User> userFromMola(MolaUser apiUser, MolaProfile? profile) async {
    final id = '${apiUser.id}';
    final isAdmin = apiUser.role == 'admin' || isLocalAdmin(id);

    // Toko milik user: Hive (hasil daftar/edit di aplikasi) lalu vendor_mock.
    final Vendor? vendor = isAdmin ? null : await VendorService.findByUserId(id);

    final String role;
    final String status;
    if (isAdmin) {
      role = AppConstants.roleAdmin;
      status = AppConstants.statusAktif;
    } else if (vendor != null) {
      role = AppConstants.rolePengusaha;
      status = vendor.statusVerifikasi == AppConstants.statusMenunggu
          ? 'menunggu_verifikasi'
          : vendor.statusVerifikasi;
    } else {
      role = AppConstants.rolePenyewa;
      status = AppConstants.statusAktif;
    }

    // Nama: pakai profile.fullName kalau ada, fallback ke apiUser.name
    final fullName = profile?.fullName;
    final nama = (fullName != null && fullName.isNotEmpty) ? fullName : apiUser.name;
    // No HP: pakai apiUser.phone atau profile phone (profile tidak punya phone terpisah)
    final noHp = apiUser.phone;

    return User(
      id: id,
      email: apiUser.email,
      nama: nama,
      noHp: noHp ?? '',
      role: role,
      isVerified: status == AppConstants.statusAktif,
      status: status,
      alamat: profile != null
          ? [profile.address, profile.city, profile.province, profile.postalCode]
              .whereType<String>()
              .where((s) => s.isNotEmpty)
              .join(', ')
          : null,
      vendorId: vendor?.id,
    );
  }
}