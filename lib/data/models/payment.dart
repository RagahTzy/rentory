// lib/data/models/payment.dart
import 'package:freezed_annotation/freezed_annotation.dart';

part 'payment.freezed.dart';
part 'payment.g.dart';

@freezed
abstract class Payment with _$Payment {
  const factory Payment({
    required String id,
    String? rentalId,
    String? bookingId,
    required String userId,
    required String vendorId,
    required String type,       // 'dp' | 'pelunasan' | 'denda' | 'deposit_kembali' | 'biaya_antar'
    required int amount,
    required String status,     // 'pending' | 'verified' | 'rejected'
    String? proofUrl,
    String? verifiedAt,
    String? verifiedBy,
    String? notes,
    required String createdAt,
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