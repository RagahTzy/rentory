// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'chat.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ChatMessage _$ChatMessageFromJson(Map<String, dynamic> json) => _ChatMessage(
  id: json['id'] as String,
  chatKey: json['chat_key'] as String,
  senderId: json['sender_id'] as String,
  senderName: json['sender_name'] as String,
  senderRole: json['sender_role'] as String,
  text: json['text'] as String,
  imageUrl: json['image_url'] as String?,
  createdAt: json['created_at'] as String,
  isRead: json['is_read'] as bool? ?? false,
);

Map<String, dynamic> _$ChatMessageToJson(_ChatMessage instance) =>
    <String, dynamic>{
      'id': instance.id,
      'chat_key': instance.chatKey,
      'sender_id': instance.senderId,
      'sender_name': instance.senderName,
      'sender_role': instance.senderRole,
      'text': instance.text,
      'image_url': instance.imageUrl,
      'created_at': instance.createdAt,
      'is_read': instance.isRead,
    };

_ChatRoom _$ChatRoomFromJson(Map<String, dynamic> json) => _ChatRoom(
  key: json['key'] as String,
  type: json['type'] as String,
  referenceId: json['reference_id'] as String,
  participant1Id: json['participant1_id'] as String,
  participant2Id: json['participant2_id'] as String,
  participant1Name: json['participant1_name'] as String,
  participant2Name: json['participant2_name'] as String,
  lastMessage: json['last_message'] as String?,
  lastMessageAt: json['last_message_at'] as String?,
  unreadCount1: (json['unread_count1'] as num?)?.toInt() ?? 0,
  unreadCount2: (json['unread_count2'] as num?)?.toInt() ?? 0,
  createdAt: json['created_at'] as String,
);

Map<String, dynamic> _$ChatRoomToJson(_ChatRoom instance) => <String, dynamic>{
  'key': instance.key,
  'type': instance.type,
  'reference_id': instance.referenceId,
  'participant1_id': instance.participant1Id,
  'participant2_id': instance.participant2Id,
  'participant1_name': instance.participant1Name,
  'participant2_name': instance.participant2Name,
  'last_message': instance.lastMessage,
  'last_message_at': instance.lastMessageAt,
  'unread_count1': instance.unreadCount1,
  'unread_count2': instance.unreadCount2,
  'created_at': instance.createdAt,
};
