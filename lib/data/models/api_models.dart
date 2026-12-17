// ignore_for_file: invalid_annotation_target

import 'package:freezed_annotation/freezed_annotation.dart';

part 'api_models.freezed.dart';
part 'api_models.g.dart';

int _toInt(Object? v) => v is num ? v.toInt() : (num.tryParse('${v ?? ''}') ?? 0).toInt();
double _toDouble(Object? v) => v is num ? v.toDouble() : (double.tryParse('${v ?? ''}') ?? 0);

Object? _readCategoryId(Map<dynamic, dynamic> json, String key) {
  final category = json['category'];
  return json[key] ?? (category is Map ? category['id'] : null);
}

Object? _readImageUrl(Map<dynamic, dynamic> json, String key) => json['image_url'] ?? json[key];

@freezed
abstract class LoginData with _$LoginData {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory LoginData({
    required MolaUser user,
    required String token,
    @Default('Bearer') String tokenType,
  }) = _LoginData;

  factory LoginData.fromJson(Map<String, dynamic> json) => _$LoginDataFromJson(json);
}

@freezed
abstract class MolaUser with _$MolaUser {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory MolaUser({
    required int id,
    required String name,
    required String email,
    String? phone,
    @Default('customer') String role,
  }) = _MolaUser;

  factory MolaUser.fromJson(Map<String, dynamic> json) => _$MolaUserFromJson(json);
}

@freezed
abstract class MolaProfile with _$MolaProfile {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory MolaProfile({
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

@freezed
abstract class ProfileData with _$ProfileData {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory ProfileData({
    required MolaUser user,
    MolaProfile? profile,
  }) = _ProfileData;

  factory ProfileData.fromJson(Map<String, dynamic> json) => _$ProfileDataFromJson(json);
}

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

@freezed
abstract class MolaProduct with _$MolaProduct {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory MolaProduct({
    required int id,
    @JsonKey(readValue: _readCategoryId, fromJson: _toInt) required int categoryId,
    required String name,
    required String slug,
    @Default('') String sku,
    @Default('') String description,
    @JsonKey(fromJson: _toInt) required int price,
    @JsonKey(fromJson: _toInt) required int stock,
    @JsonKey(fromJson: _toDouble) @Default(0) double weight,
    @Default(true) bool isActive,
    @JsonKey(readValue: _readImageUrl) String? image,
    String? createdAt,
    String? updatedAt,
    MolaCategory? category,
  }) = _MolaProduct;

  factory MolaProduct.fromJson(Map<String, dynamic> json) => _$MolaProductFromJson(json);
}

@freezed
abstract class ProductListData with _$ProductListData {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory ProductListData({
    required List<MolaProduct> products,
    required Pagination pagination,
  }) = _ProductListData;

  factory ProductListData.fromJson(Map<String, dynamic> json) => _$ProductListDataFromJson(json);
}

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

@freezed
abstract class CartItem with _$CartItem {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory CartItem({
    required int id,
    required int productId,
    required int quantity,
    required MolaProduct product,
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

@freezed
abstract class CartItemRequest with _$CartItemRequest {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory CartItemRequest({
    required int productId,
    required int quantity,
  }) = _CartItemRequest;

  factory CartItemRequest.fromJson(Map<String, dynamic> json) => _$CartItemRequestFromJson(json);
}

@freezed
abstract class HistoryItem with _$HistoryItem {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory HistoryItem({
    required int id,
    required String activity,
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

@freezed
abstract class NotificationItem with _$NotificationItem {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory NotificationItem({
    required int id,
    required String title,
    required String message,
    @Default(false) bool isRead,
    String? type,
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

@freezed
abstract class SuccessMessage with _$SuccessMessage {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory SuccessMessage({
    required String message,
  }) = _SuccessMessage;

  factory SuccessMessage.fromJson(Map<String, dynamic> json) => _$SuccessMessageFromJson(json);
}
