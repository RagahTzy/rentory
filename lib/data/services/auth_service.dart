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

class AuthSession {
  final MolaUser userApi;
  final MolaProfile? profileApi;
  final User user;
  const AuthSession(this.userApi, this.profileApi, this.user);
}

class AuthService {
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
    if (json is Map<String, dynamic> && json['token'] is String && json['user'] is Map) {
      final loginData = LoginData.fromJson(json);
      await TokenStorage.saveToken(loginData.token);
      return await fetchCurrentUser();
    }
    return await loginWithApi(email, password);
  }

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
      await TokenStorage.clear();
      rethrow;
    }
  }

  static Future<AuthSession> fetchCurrentUser() async {
    final json = await ApiClient.get(ApiConstants.profile) as Map<String, dynamic>;
    final profileData = ProfileData.fromJson(json);
    await TokenStorage.saveProfile(json);
    return await _sessionFromProfileData(profileData);
  }

  static Future<ProfileData> updateProfile(UpdateProfileRequest request) async {
    final json = await ApiClient.put(
      ApiConstants.updateProfile,
      body: request.toJson(),
    ) as Map<String, dynamic>;
    final profileData = ProfileData.fromJson(json);
    await TokenStorage.saveProfile(json);
    return profileData;
  }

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
    final avatarUrl = json['avatar'] as String?;
    if (avatarUrl != null) {
      final cached = await TokenStorage.getCachedProfile();
      if (cached != null) {
        cached['profile'] = {'avatar': avatarUrl};
        await TokenStorage.saveProfile(cached);
      }
    }
    return avatarUrl ?? '';
  }

  static Future<void> deleteAvatar() async {
    await ApiClient.delete(ApiConstants.deleteAvatar);
    final cached = await TokenStorage.getCachedProfile();
    if (cached != null) {
      cached['profile'] = {'avatar': null};
      await TokenStorage.saveProfile(cached);
    }
  }

  static Future<AuthSession?> restoreSession() async {
    final token = await TokenStorage.getAccessToken();
    if (token == null) return null;

    try {
      return await fetchCurrentUser();
    } on ApiException catch (e) {
      if (e.isUnauthorized) {
        await TokenStorage.clear();
        return null;
      }
      final cached = await TokenStorage.getCachedProfile();
      if (cached == null) return null;
      final profileData = ProfileData.fromJson(cached);
      return await _sessionFromProfileData(profileData);
    }
  }

  static Future<void> logout() async {
    try {
      await ApiClient.post(ApiConstants.logout);
    } finally {
      await TokenStorage.clear();
    }
  }

  static Future<AuthSession> _sessionFromProfileData(ProfileData data) async {
    final user = await userFromMola(data.user, data.profile);
    final blocked = PlatformService.blockReasonNow(user.id);
    if (blocked != null) {
      await TokenStorage.clear();
      throw ApiException('Akun kamu diblokir admin: $blocked', statusCode: 403);
    }
    try {
      await PlatformService.saveContact(user);
    } catch (_) {
    }
    return AuthSession(data.user, data.profile, user);
  }

  static Future<User> userFromMola(MolaUser apiUser, MolaProfile? profile) async {
    final id = '${apiUser.id}';
    final isAdmin = apiUser.role == 'admin' || isLocalAdmin(id);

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

    final fullName = profile?.fullName;
    final nama = (fullName != null && fullName.isNotEmpty) ? fullName : apiUser.name;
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
