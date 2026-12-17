// lib/data/models/notification.dart
import 'package:freezed_annotation/freezed_annotation.dart';

part 'notification.freezed.dart';
part 'notification.g.dart';

@freezed
abstract class Notification with _$Notification {
  const factory Notification({
    required String id,
    required String userId, // Recipient user ID
    required String title,
    required String body,
    required String type, // 'booking_created', 'booking_confirmed', 'booking_rejected', 'payment_pending', 'payment_verified', 'payment_rejected', 'handover_ready', 'return_ready', 'extension_requested', 'new_message', 'review_received'
    String? referenceId, // bookingId, rentalId, paymentId, chatKey, reviewId
    String? referenceType, // 'booking', 'rental', 'payment', 'chat', 'review'
    @Default(false) bool isRead,
    required String createdAt,
  }) = _Notification;

  factory Notification.fromJson(Map<String, dynamic> json) => _$NotificationFromJson(json);
}

extension NotificationExtension on Notification {
  bool get isUnread => !isRead;
}