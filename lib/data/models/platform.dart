import 'package:freezed_annotation/freezed_annotation.dart';

part 'platform.freezed.dart';
part 'platform.g.dart';

@freezed
abstract class UserContact with _$UserContact {
  const factory UserContact({
    required String id,
    required String nama,
    required String email,
    @Default('') String noHp,
    required String role,
    required String updatedAt,
  }) = _UserContact;

  factory UserContact.fromJson(Map<String, dynamic> json) => _$UserContactFromJson(json);
}

@freezed
abstract class MaintenanceRecord with _$MaintenanceRecord {
  const factory MaintenanceRecord({
    required String id,
    required String vendorId,
    required String productId,
    required String description,
    @Default(0) int cost,
    required String startDate,
    String? endDate,
    @Default('berjalan') String status,
    required String createdAt,
  }) = _MaintenanceRecord;

  factory MaintenanceRecord.fromJson(Map<String, dynamic> json) => _$MaintenanceRecordFromJson(json);
}

@freezed
abstract class Dispute with _$Dispute {
  const factory Dispute({
    required String id,
    required String rentalId,
    required String vendorId,
    required String renterId,
    required String reporterId,
    required String reporterName,
    required String reporterRole,
    required String category,
    required String description,
    @Default('terbuka') String status,
    String? decision,
    String? winner,
    @Default(0) int compensation,
    required String createdAt,
    String? resolvedAt,
  }) = _Dispute;

  factory Dispute.fromJson(Map<String, dynamic> json) => _$DisputeFromJson(json);
}

@freezed
abstract class CustomerNote with _$CustomerNote {
  const factory CustomerNote({
    required String vendorId,
    required String userId,
    @Default('') String note,
    @Default(false) bool blacklisted,
    required String updatedAt,
  }) = _CustomerNote;

  factory CustomerNote.fromJson(Map<String, dynamic> json) => _$CustomerNoteFromJson(json);
}

@freezed
abstract class ModerationFlag with _$ModerationFlag {
  const factory ModerationFlag({
    required String targetId,
    required String type,
    required String reason,
    required String createdAt,
  }) = _ModerationFlag;

  factory ModerationFlag.fromJson(Map<String, dynamic> json) => _$ModerationFlagFromJson(json);
}

@freezed
abstract class CategoryOverride with _$CategoryOverride {
  const factory CategoryOverride({
    required int categoryId,
    required bool rentable,
    String? vendorId,
    String? label,
    required String updatedAt,
  }) = _CategoryOverride;

  factory CategoryOverride.fromJson(Map<String, dynamic> json) => _$CategoryOverrideFromJson(json);
}

@freezed
abstract class ReviewReply with _$ReviewReply {
  const factory ReviewReply({
    required String reviewId,
    required String vendorId,
    required String text,
    required String createdAt,
  }) = _ReviewReply;

  factory ReviewReply.fromJson(Map<String, dynamic> json) => _$ReviewReplyFromJson(json);
}
