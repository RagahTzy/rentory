// lib/data/models/booking.dart
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:hive_flutter/hive_flutter.dart';

part 'booking.freezed.dart';
part 'booking.g.dart';

@freezed
abstract class Booking with _$Booking {
  @HiveType(typeId: 2, adapterName: 'BookingAdapter')
  const factory Booking({
    @HiveField(0) required String id,
    @HiveField(1) required String userId,
    @HiveField(2) required String vendorId,
    @HiveField(3) required String productId,
    @HiveField(4) required int qty,
    @HiveField(5) required String startDate, // ISO8601
    @HiveField(6) required String endDate,   // ISO8601
    @HiveField(7) required String status,    // 'menunggu' | 'dikonfirmasi' | 'ditolak' | 'dibatalkan'
    @HiveField(8) required String pickupOption, // 'ambil_di_toko' | 'diantar'
    @HiveField(9) String? deliveryAddress,
    @HiveField(10) required int deliveryFee,
    @HiveField(11) required int subtotal,
    @HiveField(12) required int depositPercent,
    @HiveField(13) required int depositAmount,
    @HiveField(14) required int totalPaid,
    @HiveField(15) String? notes,
    @HiveField(16) required String createdAt,
    @HiveField(17) required String updatedAt,
  }) = _Booking;

  factory Booking.fromJson(Map<String, dynamic> json) => _$BookingFromJson(json);
}

extension BookingExtension on Booking {
  DateTime get start => DateTime.parse(startDate);
  DateTime get end => DateTime.parse(endDate);
  int get durationDays => end.difference(start).inDays + 1;
  bool get isPending => status == 'menunggu';
  bool get isConfirmed => status == 'dikonfirmasi';
  bool get isRejected => status == 'ditolak';
  bool get isCancelled => status == 'dibatalkan';
  bool get canCancel => status == 'menunggu' || status == 'dikonfirmasi';
  bool get canPayDP => status == 'dikonfirmasi' && totalPaid < depositAmount;
  bool get canPayFull => status == 'dikonfirmasi' && totalPaid >= depositAmount && totalPaid < subtotal + deliveryFee;
}