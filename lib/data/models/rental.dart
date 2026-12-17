// lib/data/models/rental.dart
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:hive_flutter/hive_flutter.dart';

part 'rental.freezed.dart';
part 'rental.g.dart';

@freezed
abstract class Rental with _$Rental {
  @HiveType(typeId: 3, adapterName: 'RentalAdapter')
  const factory Rental({
    @HiveField(0) required String id,
    @HiveField(1) required String bookingId,
    @HiveField(2) required String userId,
    @HiveField(3) required String vendorId,
    @HiveField(4) required String productId,
    @HiveField(5) required int qty,
    @HiveField(6) required String startDate,      // ISO8601
    @HiveField(7) required String endDate,        // ISO8601
    @HiveField(8) String? actualStartDate,        // ISO8601 (when handover happened)
    @HiveField(9) String? actualEndDate,          // ISO8601 (when returned)
    @HiveField(10) required String status,         // 'aktif' | 'selesai' | 'dibatalkan' | 'sengketa'
    @HiveField(11) required String pickupOption,   // 'ambil_di_toko' | 'diantar'
    @HiveField(12) String? deliveryAddress,
    @HiveField(13) required int deliveryFee,
    @HiveField(14) required int subtotal,
    @HiveField(15) required int depositAmount,
    @HiveField(16) required int totalPaid,
    @HiveField(17) @Default(0) int lateFee,
    @HiveField(18) @Default(0) int damageFee,
    @HiveField(19) String? notes,
    @HiveField(20) String? handoverPhotoUrl,
    @HiveField(21) String? returnPhotoUrl,
    @HiveField(22) required String createdAt,
    @HiveField(23) required String updatedAt,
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