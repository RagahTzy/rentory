// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'rental.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Rental _$RentalFromJson(Map<String, dynamic> json) => _Rental(
  id: json['id'] as String,
  bookingId: json['booking_id'] as String,
  userId: json['user_id'] as String,
  vendorId: json['vendor_id'] as String,
  productId: json['product_id'] as String,
  qty: (json['qty'] as num).toInt(),
  startDate: json['start_date'] as String,
  endDate: json['end_date'] as String,
  actualStartDate: json['actual_start_date'] as String?,
  actualEndDate: json['actual_end_date'] as String?,
  status: json['status'] as String,
  pickupOption: json['pickup_option'] as String,
  deliveryAddress: json['delivery_address'] as String?,
  deliveryFee: (json['delivery_fee'] as num).toInt(),
  subtotal: (json['subtotal'] as num).toInt(),
  depositAmount: (json['deposit_amount'] as num).toInt(),
  totalPaid: (json['total_paid'] as num).toInt(),
  lateFee: (json['late_fee'] as num?)?.toInt() ?? 0,
  damageFee: (json['damage_fee'] as num?)?.toInt() ?? 0,
  notes: json['notes'] as String?,
  handoverPhotoUrl: json['handover_photo_url'] as String?,
  returnPhotoUrl: json['return_photo_url'] as String?,
  createdAt: json['created_at'] as String,
  updatedAt: json['updated_at'] as String,
);

Map<String, dynamic> _$RentalToJson(_Rental instance) => <String, dynamic>{
  'id': instance.id,
  'booking_id': instance.bookingId,
  'user_id': instance.userId,
  'vendor_id': instance.vendorId,
  'product_id': instance.productId,
  'qty': instance.qty,
  'start_date': instance.startDate,
  'end_date': instance.endDate,
  'actual_start_date': instance.actualStartDate,
  'actual_end_date': instance.actualEndDate,
  'status': instance.status,
  'pickup_option': instance.pickupOption,
  'delivery_address': instance.deliveryAddress,
  'delivery_fee': instance.deliveryFee,
  'subtotal': instance.subtotal,
  'deposit_amount': instance.depositAmount,
  'total_paid': instance.totalPaid,
  'late_fee': instance.lateFee,
  'damage_fee': instance.damageFee,
  'notes': instance.notes,
  'handover_photo_url': instance.handoverPhotoUrl,
  'return_photo_url': instance.returnPhotoUrl,
  'created_at': instance.createdAt,
  'updated_at': instance.updatedAt,
};
