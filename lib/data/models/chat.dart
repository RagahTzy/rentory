// lib/data/models/chat.dart
import 'package:freezed_annotation/freezed_annotation.dart';

part 'chat.freezed.dart';
part 'chat.g.dart';

@freezed
abstract class ChatMessage with _$ChatMessage {
  const factory ChatMessage({
    required String id,
    required String chatKey, // e.g., "rental_rtl_001" or "booking_bkg_001"
    required String senderId,
    required String senderName,
    required String senderRole, // 'penyewa' | 'pengusaha' | 'admin'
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
    required String key, // e.g., "rental_rtl_001"
    required String type, // 'rental' | 'booking'
    required String referenceId, // rentalId or bookingId
    required String participant1Id, // penyewa
    required String participant2Id, // pengusaha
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