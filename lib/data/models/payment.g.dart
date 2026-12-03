// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'payment.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Payment _$PaymentFromJson(Map<String, dynamic> json) => _Payment(
  id: json['id'] as String,
  rentalId: json['rental_id'] as String?,
  bookingId: json['booking_id'] as String?,
  userId: json['user_id'] as String,
  vendorId: json['vendor_id'] as String,
  type: json['type'] as String,
  amount: (json['amount'] as num).toInt(),
  status: json['status'] as String,
  proofUrl: json['proof_url'] as String?,
  verifiedAt: json['verified_at'] as String?,
  verifiedBy: json['verified_by'] as String?,
  notes: json['notes'] as String?,
  createdAt: json['created_at'] as String,
);

Map<String, dynamic> _$PaymentToJson(_Payment instance) => <String, dynamic>{
  'id': instance.id,
  'rental_id': instance.rentalId,
  'booking_id': instance.bookingId,
  'user_id': instance.userId,
  'vendor_id': instance.vendorId,
  'type': instance.type,
  'amount': instance.amount,
  'status': instance.status,
  'proof_url': instance.proofUrl,
  'verified_at': instance.verifiedAt,
  'verified_by': instance.verifiedBy,
  'notes': instance.notes,
  'created_at': instance.createdAt,
};
