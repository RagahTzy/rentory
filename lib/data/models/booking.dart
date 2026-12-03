// lib/data/models/booking.dart
import 'package:freezed_annotation/freezed_annotation.dart';

part 'booking.freezed.dart';
part 'booking.g.dart';

@freezed
abstract class Booking with _$Booking {
  const factory Booking({
    required String id,
    required String userId,
    required String vendorId,
    required String productId,
    required int qty,
    required String startDate, // ISO8601
    required String endDate,   // ISO8601
    required String status,    // 'menunggu' | 'dikonfirmasi' | 'ditolak' | 'dibatalkan'
    required String pickupOption, // 'ambil_di_toko' | 'diantar'
    String? deliveryAddress,
    required int deliveryFee,
    required int subtotal,
    required int depositPercent,
    required int depositAmount,
    required int totalPaid,
    String? notes,
    required String createdAt,
    required String updatedAt,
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