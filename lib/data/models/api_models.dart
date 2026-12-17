// lib/data/models/api_models.dart
// ignore_for_file: invalid_annotation_target
//
// Model untuk response Mola Store API (https://mola.forloop.my.id/api).
// Semua response dibungkus: {success: bool, message: String, data: dynamic}.
// File ini hanya memodelkan bagian `data` (sudah diekstrak oleh ApiClient).

import 'package:freezed_annotation/freezed_annotation.dart';

part 'api_models.freezed.dart';
part 'api_models.g.dart';

// Konverter toleran: Mola kadang mengirim angka sebagai teks ("149000.00").
int _toInt(Object? v) => v is num ? v.toInt() : (num.tryParse('${v ?? ''}') ?? 0).toInt();
double _toDouble(Object? v) => v is num ? v.toDouble() : (double.tryParse('${v ?? ''}') ?? 0);

/// `category_id` jika ada; kalau tidak, ambil dari objek `category.id`.
Object? _readCategoryId(Map<dynamic, dynamic> json, String key) {
  final category = json['category'];
  return json[key] ?? (category is Map ? category['id'] : null);
}

/// Utamakan `image_url` (URL lengkap) daripada `image` (path relatif).
Object? _readImageUrl(Map<dynamic, dynamic> json, String key) => json['image_url'] ?? json[key];

/// ===========================================================================
/// AUTH MODELS
/// ===========================================================================

/// Data dari response login: {success, message, data: {user, token, token_type}}
@freezed
abstract class LoginData with _$LoginData {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory LoginData({
    required MolaUser user,
    required String token,
    @Default('Bearer') String tokenType,
  }) = _LoginData;

  factory LoginData.fromJson(Map<String, dynamic> json) {
    // Handle nested response: {success, message, data: {user, token, token_type}}
    final data = json['data'] as Map<String, dynamic>?;
    if (data != null) {
      return _$LoginDataFromJson(data);
    }
    // Fallback: direct structure
    return _$LoginDataFromJson(json);
  }
}

/// User dari endpoint login / profile
@freezed
abstract class MolaUser with _$MolaUser {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory MolaUser({
    required int id,
    required String name,
    required String email,
    String? phone,
    @Default('customer') String role, // 'customer' | 'admin' (dari API)
  }) = _MolaUser;

  factory MolaUser.fromJson(Map<String, dynamic> json) => _$MolaUserFromJson(json);
}

/// Profil lengkap dari GET /profile
@freezed
abstract class MolaProfile with _$MolaProfile {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory MolaProfile({
    // Nullable: akun baru belum mengisi profil (full_name bisa null).
    String? fullName,
    String? gender,
    String? birthDate,
    String? avatar,
    String? address,
    String? city,
    String? province,
    String? postalCode,
  }) = _MolaProfile;

  factory MolaProfile.fromJson(Map<String, dynamic> json) => _$MolaProfileFromJson(json);
}

/// Data gabungan dari GET /profile: {user, profile}
@freezed
abstract class ProfileData with _$ProfileData {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory ProfileData({
    required MolaUser user,
    // Nullable: GET /profile akun yang baru register → "profile": null.
    // Dulu `required` → TypeError "Null is not a subtype of Map" saat daftar.
    MolaProfile? profile,
  }) = _ProfileData;

  factory ProfileData.fromJson(Map<String, dynamic> json) => _$ProfileDataFromJson(json);
}

/// Request body untuk update profile
@freezed
abstract class UpdateProfileRequest with _$UpdateProfileRequest {
  @JsonSerializable(fieldRename: FieldRename.snake, includeIfNull: false)
  const factory UpdateProfileRequest({
    String? name,
    String? phone,
    String? fullName,
    String? gender,
    String? birthDate,
    String? address,
    String? city,
    String? province,
    String? postalCode,
  }) = _UpdateProfileRequest;

  factory UpdateProfileRequest.fromJson(Map<String, dynamic> json) => _$UpdateProfileRequestFromJson(json);
}

/// ===========================================================================
/// CATEGORY MODELS
/// ===========================================================================

@freezed
abstract class MolaCategory with _$MolaCategory {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory MolaCategory({
    required int id,
    required String name,
    required String slug,
    String? description,
    String? image,
    @Default(true) bool isActive,
    @Default(0) int productsCount,
    String? createdAt,
    String? updatedAt,
  }) = _MolaCategory;

  factory MolaCategory.fromJson(Map<String, dynamic> json) => _$MolaCategoryFromJson(json);
}

/// ===========================================================================
/// PRODUCT MODELS
/// ===========================================================================

@freezed
abstract class MolaProduct with _$MolaProduct {
  @JsonSerializable(fieldRename: FieldRename.snake)
  // Bentuk ASLI GET /products (dicek 2026-12-16) berbeda dari dokumentasi:
  //   - tidak ada `category_id`, yang ada `category: {id, name, slug}`
  //   - `price` & `weight` berupa teks desimal: "149000.00", "150.00"
  //   - `image` = path relatif; URL lengkap ada di `image_url`
  const factory MolaProduct({
    required int id,
    @JsonKey(readValue: _readCategoryId, fromJson: _toInt) required int categoryId,
    required String name,
    required String slug,
    @Default('') String sku,
    @Default('') String description,
    @JsonKey(fromJson: _toInt) required int price, // Harga dalam IDR (rupiah)
    @JsonKey(fromJson: _toInt) required int stock,
    @JsonKey(fromJson: _toDouble) @Default(0) double weight,
    @Default(true) bool isActive,
    @JsonKey(readValue: _readImageUrl) String? image, // URL gambar lengkap
    String? createdAt,
    String? updatedAt,
    // Relasi (opsional, tergantung include)
    MolaCategory? category,
  }) = _MolaProduct;

  factory MolaProduct.fromJson(Map<String, dynamic> json) => _$MolaProductFromJson(json);
}

/// Response paginasi produk: {products: [...], pagination: {...}}
@freezed
abstract class ProductListData with _$ProductListData {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory ProductListData({
    required List<MolaProduct> products,
    required Pagination pagination,
  }) = _ProductListData;

  factory ProductListData.fromJson(Map<String, dynamic> json) => _$ProductListDataFromJson(json);
}

/// ===========================================================================
/// PAGINATION
/// ===========================================================================

@freezed
abstract class Pagination with _$Pagination {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory Pagination({
    required int currentPage,
    required int perPage,
    required int total,
    int? lastPage,
    String? nextPageUrl,
    String? prevPageUrl,
    int? from,
    int? to,
  }) = _Pagination;

  factory Pagination.fromJson(Map<String, dynamic> json) => _$PaginationFromJson(json);
}

/// ===========================================================================
/// CART MODELS
/// ===========================================================================

@freezed
abstract class CartItem with _$CartItem {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory CartItem({
    required int id, // cart_item id
    required int productId,
    required int quantity,
    required MolaProduct product, // Nested product detail
    String? createdAt,
    String? updatedAt,
  }) = _CartItem;

  factory CartItem.fromJson(Map<String, dynamic> json) => _$CartItemFromJson(json);
}

@freezed
abstract class CartData with _$CartData {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory CartData({
    required List<CartItem> items,
    required int totalItems,
    required int totalPrice,
  }) = _CartData;

  factory CartData.fromJson(Map<String, dynamic> json) => _$CartDataFromJson(json);
}

/// Request body untuk add/update cart item
@freezed
abstract class CartItemRequest with _$CartItemRequest {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory CartItemRequest({
    required int productId,
    required int quantity,
  }) = _CartItemRequest;

  factory CartItemRequest.fromJson(Map<String, dynamic> json) => _$CartItemRequestFromJson(json);
}

/// ===========================================================================
/// HISTORY MODELS
/// ===========================================================================

@freezed
abstract class HistoryItem with _$HistoryItem {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory HistoryItem({
    required int id,
    required String activity, // 'login', 'logout', 'order', dll
    String? description,
    Map<String, dynamic>? metadata,
    String? ipAddress,
    String? userAgent,
    required String createdAt,
  }) = _HistoryItem;

  factory HistoryItem.fromJson(Map<String, dynamic> json) => _$HistoryItemFromJson(json);
}

@freezed
abstract class HistoryListData with _$HistoryListData {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory HistoryListData({
    required List<HistoryItem> histories,
    required Pagination pagination,
  }) = _HistoryListData;

  factory HistoryListData.fromJson(Map<String, dynamic> json) => _$HistoryListDataFromJson(json);
}

/// ===========================================================================
/// NOTIFICATION MODELS
/// ===========================================================================

@freezed
abstract class NotificationItem with _$NotificationItem {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory NotificationItem({
    required int id,
    required String title,
    required String message,
    @Default(false) bool isRead,
    String? type, // 'order', 'promo', 'system', dll
    Map<String, dynamic>? data,
    required String createdAt,
  }) = _NotificationItem;

  factory NotificationItem.fromJson(Map<String, dynamic> json) => _$NotificationItemFromJson(json);
}

@freezed
abstract class NotificationListData with _$NotificationListData {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory NotificationListData({
    required List<NotificationItem> notifications,
    required Pagination pagination,
  }) = _NotificationListData;

  factory NotificationListData.fromJson(Map<String, dynamic> json) => _$NotificationListDataFromJson(json);
}

/// ===========================================================================
/// GENERIC SUCCESS RESPONSE (untuk endpoint yang cuma return success/message)
/// ===========================================================================

@freezed
abstract class SuccessMessage with _$SuccessMessage {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory SuccessMessage({
    required String message,
  }) = _SuccessMessage;

  factory SuccessMessage.fromJson(Map<String, dynamic> json) => _$SuccessMessageFromJson(json);
}
