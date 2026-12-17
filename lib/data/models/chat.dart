import 'package:freezed_annotation/freezed_annotation.dart';

part 'chat.freezed.dart';
part 'chat.g.dart';

@freezed
abstract class ChatMessage with _$ChatMessage {
  const factory ChatMessage({
    required String id,
    required String chatKey,
    required String senderId,
    required String senderName,
    required String senderRole,
    required String text,
    String? imageUrl,
    required String createdAt,
    @Default(false) bool isRead,
  }) = _ChatMessage;

  factory ChatMessage.fromJson(Map<String, dynamic> json) => _$ChatMessageFromJson(json);
}

@freezed
abstract class ChatRoom with _$ChatRoom {
  const factory ChatRoom({
    required String key,
    required String type,
    required String referenceId,
    required String participant1Id,
    required String participant2Id,
    required String participant1Name,
    required String participant2Name,
    String? lastMessage,
    String? lastMessageAt,
    @Default(0) int unreadCount1,
    @Default(0) int unreadCount2,
    required String createdAt,
  }) = _ChatRoom;

  factory ChatRoom.fromJson(Map<String, dynamic> json) => _$ChatRoomFromJson(json);
}
