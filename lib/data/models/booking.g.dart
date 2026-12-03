// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'booking.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Booking _$BookingFromJson(Map<String, dynamic> json) => _Booking(
  id: json['id'] as String,
  userId: json['user_id'] as String,
  vendorId: json['vendor_id'] as String,
  productId: json['product_id'] as String,
  qty: (json['qty'] as num).toInt(),
  startDate: json['start_date'] as String,
  endDate: json['end_date'] as String,
  status: json['status'] as String,
  pickupOption: json['pickup_option'] as String,
  deliveryAddress: json['delivery_address'] as String?,
  deliveryFee: (json['delivery_fee'] as num).toInt(),
  subtotal: (json['subtotal'] as num).toInt(),
  depositPercent: (json['deposit_percent'] as num).toInt(),
  depositAmount: (json['deposit_amount'] as num).toInt(),
  totalPaid: (json['total_paid'] as num).toInt(),
  notes: json['notes'] as String?,
  createdAt: json['created_at'] as String,
  updatedAt: json['updated_at'] as String,
);

Map<String, dynamic> _$BookingToJson(_Booking instance) => <String, dynamic>{
  'id': instance.id,
  'user_id': instance.userId,
  'vendor_id': instance.vendorId,
  'product_id': instance.productId,
  'qty': instance.qty,
  'start_date': instance.startDate,
  'end_date': instance.endDate,
  'status': instance.status,
  'pickup_option': instance.pickupOption,
  'delivery_address': instance.deliveryAddress,
  'delivery_fee': instance.deliveryFee,
  'subtotal': instance.subtotal,
  'deposit_percent': instance.depositPercent,
  'deposit_amount': instance.depositAmount,
  'total_paid': instance.totalPaid,
  'notes': instance.notes,
  'created_at': instance.createdAt,
  'updated_at': instance.updatedAt,
};
