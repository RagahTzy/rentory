// lib/data/models/payment.dart
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:hive_flutter/hive_flutter.dart';

part 'payment.freezed.dart';
part 'payment.g.dart';

@freezed
abstract class Payment with _$Payment {
  @HiveType(typeId: 4, adapterName: 'PaymentAdapter')
  const factory Payment({
    @HiveField(0) required String id,
    @HiveField(1) String? rentalId,
    @HiveField(2) String? bookingId,
    @HiveField(3) required String userId,
    @HiveField(4) required String vendorId,
    @HiveField(5) required String type,       // 'dp' | 'pelunasan' | 'denda' | 'deposit_kembali' | 'biaya_antar'
    @HiveField(6) required int amount,
    @HiveField(7) required String status,     // 'pending' | 'verified' | 'rejected'
    @HiveField(8) String? proofUrl,
    @HiveField(9) String? verifiedAt,
    @HiveField(10) String? verifiedBy,
    @HiveField(11) String? notes,
    @HiveField(12) required String createdAt,
  }) = _Payment;

  factory Payment.fromJson(Map<String, dynamic> json) => _$PaymentFromJson(json);
}

extension PaymentExtension on Payment {
  bool get isPending => status == 'pending';
  bool get isVerified => status == 'verified';
  bool get isRejected => status == 'rejected';
  bool get isDP => type == 'dp';
  bool get isPelunasan => type == 'pelunasan';
  bool get isDenda => type == 'denda';
  bool get isDepositReturn => type == 'deposit_kembali';
  bool get isDeliveryFee => type == 'biaya_antar';
}