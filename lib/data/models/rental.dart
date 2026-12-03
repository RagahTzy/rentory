// lib/data/models/rental.dart
import 'package:freezed_annotation/freezed_annotation.dart';

part 'rental.freezed.dart';
part 'rental.g.dart';

@freezed
abstract class Rental with _$Rental {
  const factory Rental({
    required String id,
    required String bookingId,
    required String userId,
    required String vendorId,
    required String productId,
    required int qty,
    required String startDate,      // ISO8601
    required String endDate,        // ISO8601
    String? actualStartDate,        // ISO8601 (when handover happened)
    String? actualEndDate,          // ISO8601 (when returned)
    required String status,         // 'aktif' | 'selesai' | 'dibatalkan' | 'sengketa'
    required String pickupOption,   // 'ambil_di_toko' | 'diantar'
    String? deliveryAddress,
    required int deliveryFee,
    required int subtotal,
    required int depositAmount,
    required int totalPaid,
    @Default(0) int lateFee,
    @Default(0) int damageFee,
    String? notes,
    String? handoverPhotoUrl,
    String? returnPhotoUrl,
    required String createdAt,
    required String updatedAt,
  }) = _Rental;

  factory Rental.fromJson(Map<String, dynamic> json) => _$RentalFromJson(json);
}

extension RentalExtension on Rental {
  DateTime get start => DateTime.parse(startDate);
  DateTime get end => DateTime.parse(endDate);
  int get durationDays => end.difference(start).inDays + 1;
  bool get isActive => status == 'aktif';
  bool get isCompleted => status == 'selesai';
  bool get isCancelled => status == 'dibatalkan';
  bool get isDisputed => status == 'sengketa';
  bool get isOverdue => isActive && DateTime.now().isAfter(end);
  int get daysOverdue => isOverdue ? DateTime.now().difference(end).inDays : 0;
  int get totalAmount => subtotal + deliveryFee;
  int get remainingAmount => totalAmount - totalPaid;
  bool get canHandover => isActive && actualStartDate == null;
  bool get canReturn => isActive && actualStartDate != null && actualEndDate == null;
  bool get canExtend => isActive && !isOverdue;
}