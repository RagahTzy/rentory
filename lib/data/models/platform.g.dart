// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'platform.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_UserContact _$UserContactFromJson(Map<String, dynamic> json) => _UserContact(
  id: json['id'] as String,
  nama: json['nama'] as String,
  email: json['email'] as String,
  noHp: json['no_hp'] as String? ?? '',
  role: json['role'] as String,
  updatedAt: json['updated_at'] as String,
);

Map<String, dynamic> _$UserContactToJson(_UserContact instance) =>
    <String, dynamic>{
      'id': instance.id,
      'nama': instance.nama,
      'email': instance.email,
      'no_hp': instance.noHp,
      'role': instance.role,
      'updated_at': instance.updatedAt,
    };

_MaintenanceRecord _$MaintenanceRecordFromJson(Map<String, dynamic> json) =>
    _MaintenanceRecord(
      id: json['id'] as String,
      vendorId: json['vendor_id'] as String,
      productId: json['product_id'] as String,
      description: json['description'] as String,
      cost: (json['cost'] as num?)?.toInt() ?? 0,
      startDate: json['start_date'] as String,
      endDate: json['end_date'] as String?,
      status: json['status'] as String? ?? 'berjalan',
      createdAt: json['created_at'] as String,
    );

Map<String, dynamic> _$MaintenanceRecordToJson(_MaintenanceRecord instance) =>
    <String, dynamic>{
      'id': instance.id,
      'vendor_id': instance.vendorId,
      'product_id': instance.productId,
      'description': instance.description,
      'cost': instance.cost,
      'start_date': instance.startDate,
      'end_date': instance.endDate,
      'status': instance.status,
      'created_at': instance.createdAt,
    };

_Dispute _$DisputeFromJson(Map<String, dynamic> json) => _Dispute(
  id: json['id'] as String,
  rentalId: json['rental_id'] as String,
  vendorId: json['vendor_id'] as String,
  renterId: json['renter_id'] as String,
  reporterId: json['reporter_id'] as String,
  reporterName: json['reporter_name'] as String,
  reporterRole: json['reporter_role'] as String,
  category: json['category'] as String,
  description: json['description'] as String,
  status: json['status'] as String? ?? 'terbuka',
  decision: json['decision'] as String?,
  winner: json['winner'] as String?,
  compensation: (json['compensation'] as num?)?.toInt() ?? 0,
  createdAt: json['created_at'] as String,
  resolvedAt: json['resolved_at'] as String?,
);

Map<String, dynamic> _$DisputeToJson(_Dispute instance) => <String, dynamic>{
  'id': instance.id,
  'rental_id': instance.rentalId,
  'vendor_id': instance.vendorId,
  'renter_id': instance.renterId,
  'reporter_id': instance.reporterId,
  'reporter_name': instance.reporterName,
  'reporter_role': instance.reporterRole,
  'category': instance.category,
  'description': instance.description,
  'status': instance.status,
  'decision': instance.decision,
  'winner': instance.winner,
  'compensation': instance.compensation,
  'created_at': instance.createdAt,
  'resolved_at': instance.resolvedAt,
};

_CustomerNote _$CustomerNoteFromJson(Map<String, dynamic> json) =>
    _CustomerNote(
      vendorId: json['vendor_id'] as String,
      userId: json['user_id'] as String,
      note: json['note'] as String? ?? '',
      blacklisted: json['blacklisted'] as bool? ?? false,
      updatedAt: json['updated_at'] as String,
    );

Map<String, dynamic> _$CustomerNoteToJson(_CustomerNote instance) =>
    <String, dynamic>{
      'vendor_id': instance.vendorId,
      'user_id': instance.userId,
      'note': instance.note,
      'blacklisted': instance.blacklisted,
      'updated_at': instance.updatedAt,
    };

_ModerationFlag _$ModerationFlagFromJson(Map<String, dynamic> json) =>
    _ModerationFlag(
      targetId: json['target_id'] as String,
      type: json['type'] as String,
      reason: json['reason'] as String,
      createdAt: json['created_at'] as String,
    );

Map<String, dynamic> _$ModerationFlagToJson(_ModerationFlag instance) =>
    <String, dynamic>{
      'target_id': instance.targetId,
      'type': instance.type,
      'reason': instance.reason,
      'created_at': instance.createdAt,
    };

_CategoryOverride _$CategoryOverrideFromJson(Map<String, dynamic> json) =>
    _CategoryOverride(
      categoryId: (json['category_id'] as num).toInt(),
      rentable: json['rentable'] as bool,
      vendorId: json['vendor_id'] as String?,
      label: json['label'] as String?,
      updatedAt: json['updated_at'] as String,
    );

Map<String, dynamic> _$CategoryOverrideToJson(_CategoryOverride instance) =>
    <String, dynamic>{
      'category_id': instance.categoryId,
      'rentable': instance.rentable,
      'vendor_id': instance.vendorId,
      'label': instance.label,
      'updated_at': instance.updatedAt,
    };

_ReviewReply _$ReviewReplyFromJson(Map<String, dynamic> json) => _ReviewReply(
  reviewId: json['review_id'] as String,
  vendorId: json['vendor_id'] as String,
  text: json['text'] as String,
  createdAt: json['created_at'] as String,
);

Map<String, dynamic> _$ReviewReplyToJson(_ReviewReply instance) =>
    <String, dynamic>{
      'review_id': instance.reviewId,
      'vendor_id': instance.vendorId,
      'text': instance.text,
      'created_at': instance.createdAt,
    };
