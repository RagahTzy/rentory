// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'review.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Review _$ReviewFromJson(Map<String, dynamic> json) => _Review(
  id: json['id'] as String,
  rentalId: json['rental_id'] as String,
  bookingId: json['booking_id'] as String,
  userId: json['user_id'] as String,
  vendorId: json['vendor_id'] as String,
  productId: json['product_id'] as String,
  rating: (json['rating'] as num).toInt(),
  comment: json['comment'] as String?,
  createdAt: json['created_at'] as String,
);

Map<String, dynamic> _$ReviewToJson(_Review instance) => <String, dynamic>{
  'id': instance.id,
  'rental_id': instance.rentalId,
  'booking_id': instance.bookingId,
  'user_id': instance.userId,
  'vendor_id': instance.vendorId,
  'product_id': instance.productId,
  'rating': instance.rating,
  'comment': instance.comment,
  'created_at': instance.createdAt,
};
