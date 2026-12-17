import 'package:freezed_annotation/freezed_annotation.dart';

part 'notification.freezed.dart';
part 'notification.g.dart';

@freezed
abstract class Notification with _$Notification {
  const factory Notification({
    required String id,
    required String userId,
    required String title,
    required String body,
    required String type,
    String? referenceId,
    String? referenceType,
    @Default(false) bool isRead,
    required String createdAt,
  }) = _Notification;

  factory Notification.fromJson(Map<String, dynamic> json) => _$NotificationFromJson(json);
}

extension NotificationExtension on Notification {
  bool get isUnread => !isRead;
}
