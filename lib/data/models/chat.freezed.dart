// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'chat.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ChatMessage {

 String get id; String get chatKey; String get senderId; String get senderName; String get senderRole; String get text; String? get imageUrl; String get createdAt; bool get isRead;
/// Create a copy of ChatMessage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChatMessageCopyWith<ChatMessage> get copyWith => _$ChatMessageCopyWithImpl<ChatMessage>(this as ChatMessage, _$identity);

  /// Serializes this ChatMessage to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ChatMessage;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChatMessage&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.chatKey, _this.chatKey) || other.chatKey == _this.chatKey)&&(identical(other.senderId, _this.senderId) || other.senderId == _this.senderId)&&(identical(other.senderName, _this.senderName) || other.senderName == _this.senderName)&&(identical(other.senderRole, _this.senderRole) || other.senderRole == _this.senderRole)&&(identical(other.text, _this.text) || other.text == _this.text)&&(identical(other.imageUrl, _this.imageUrl) || other.imageUrl == _this.imageUrl)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.isRead, _this.isRead) || other.isRead == _this.isRead));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ChatMessage;
  return Object.hash(runtimeType,_this.id,_this.chatKey,_this.senderId,_this.senderName,_this.senderRole,_this.text,_this.imageUrl,_this.createdAt,_this.isRead);
}

@override
String toString() {
  final _this = this as ChatMessage;
  return 'ChatMessage(id: ${_this.id}, chatKey: ${_this.chatKey}, senderId: ${_this.senderId}, senderName: ${_this.senderName}, senderRole: ${_this.senderRole}, text: ${_this.text}, imageUrl: ${_this.imageUrl}, createdAt: ${_this.createdAt}, isRead: ${_this.isRead})';
}


}

/// @nodoc
abstract mixin class $ChatMessageCopyWith<$Res>  {
  factory $ChatMessageCopyWith(ChatMessage value, $Res Function(ChatMessage) _then) = _$ChatMessageCopyWithImpl;
@useResult
$Res call({
 String id, String chatKey, String senderId, String senderName, String senderRole, String text, String? imageUrl, String createdAt, bool isRead
});




}
/// @nodoc
class _$ChatMessageCopyWithImpl<$Res>
    implements $ChatMessageCopyWith<$Res> {
  _$ChatMessageCopyWithImpl(this._self, this._then);

  final ChatMessage _self;
  final $Res Function(ChatMessage) _then;

/// Create a copy of ChatMessage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? chatKey = null,Object? senderId = null,Object? senderName = null,Object? senderRole = null,Object? text = null,Object? imageUrl = freezed,Object? createdAt = null,Object? isRead = null,}) {
  return _then(ChatMessage(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,chatKey: null == chatKey ? _self.chatKey : chatKey // ignore: cast_nullable_to_non_nullable
as String,senderId: null == senderId ? _self.senderId : senderId // ignore: cast_nullable_to_non_nullable
as String,senderName: null == senderName ? _self.senderName : senderName // ignore: cast_nullable_to_non_nullable
as String,senderRole: null == senderRole ? _self.senderRole : senderRole // ignore: cast_nullable_to_non_nullable
as String,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String,isRead: null == isRead ? _self.isRead : isRead // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [ChatMessage].
extension ChatMessagePatterns on ChatMessage {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ChatMessage value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ChatMessage() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ChatMessage value)  $default,){
final _that = this;
switch (_that) {
case _ChatMessage():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ChatMessage value)?  $default,){
final _that = this;
switch (_that) {
case _ChatMessage() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String chatKey,  String senderId,  String senderName,  String senderRole,  String text,  String? imageUrl,  String createdAt,  bool isRead)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ChatMessage() when $default != null:
return $default(_that.id,_that.chatKey,_that.senderId,_that.senderName,_that.senderRole,_that.text,_that.imageUrl,_that.createdAt,_that.isRead);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String chatKey,  String senderId,  String senderName,  String senderRole,  String text,  String? imageUrl,  String createdAt,  bool isRead)  $default,) {final _that = this;
switch (_that) {
case _ChatMessage():
return $default(_that.id,_that.chatKey,_that.senderId,_that.senderName,_that.senderRole,_that.text,_that.imageUrl,_that.createdAt,_that.isRead);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String chatKey,  String senderId,  String senderName,  String senderRole,  String text,  String? imageUrl,  String createdAt,  bool isRead)?  $default,) {final _that = this;
switch (_that) {
case _ChatMessage() when $default != null:
return $default(_that.id,_that.chatKey,_that.senderId,_that.senderName,_that.senderRole,_that.text,_that.imageUrl,_that.createdAt,_that.isRead);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ChatMessage implements ChatMessage {
  const _ChatMessage({required this.id, required this.chatKey, required this.senderId, required this.senderName, required this.senderRole, required this.text, this.imageUrl, required this.createdAt, this.isRead = false});
  factory _ChatMessage.fromJson(Map<String, dynamic> json) => _$ChatMessageFromJson(json);

@override final  String id;
@override final  String chatKey;
@override final  String senderId;
@override final  String senderName;
@override final  String senderRole;
@override final  String text;
@override final  String? imageUrl;
@override final  String createdAt;
@override@JsonKey() final  bool isRead;

/// Create a copy of ChatMessage
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ChatMessageCopyWith<_ChatMessage> get copyWith => __$ChatMessageCopyWithImpl<_ChatMessage>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ChatMessageToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ChatMessage&&(identical(other.id, id) || other.id == id)&&(identical(other.chatKey, chatKey) || other.chatKey == chatKey)&&(identical(other.senderId, senderId) || other.senderId == senderId)&&(identical(other.senderName, senderName) || other.senderName == senderName)&&(identical(other.senderRole, senderRole) || other.senderRole == senderRole)&&(identical(other.text, text) || other.text == text)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.isRead, isRead) || other.isRead == isRead));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,chatKey,senderId,senderName,senderRole,text,imageUrl,createdAt,isRead);
}

@override
String toString() {
    return 'ChatMessage(id: $id, chatKey: $chatKey, senderId: $senderId, senderName: $senderName, senderRole: $senderRole, text: $text, imageUrl: $imageUrl, createdAt: $createdAt, isRead: $isRead)';
}


}

/// @nodoc
abstract mixin class _$ChatMessageCopyWith<$Res> implements $ChatMessageCopyWith<$Res> {
  factory _$ChatMessageCopyWith(_ChatMessage value, $Res Function(_ChatMessage) _then) = __$ChatMessageCopyWithImpl;
@override @useResult
$Res call({
 String id, String chatKey, String senderId, String senderName, String senderRole, String text, String? imageUrl, String createdAt, bool isRead
});




}
/// @nodoc
class __$ChatMessageCopyWithImpl<$Res>
    implements _$ChatMessageCopyWith<$Res> {
  __$ChatMessageCopyWithImpl(this._self, this._then);

  final _ChatMessage _self;
  final $Res Function(_ChatMessage) _then;

/// Create a copy of ChatMessage
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? chatKey = null,Object? senderId = null,Object? senderName = null,Object? senderRole = null,Object? text = null,Object? imageUrl = freezed,Object? createdAt = null,Object? isRead = null,}) {
  return _then(_ChatMessage(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,chatKey: null == chatKey ? _self.chatKey : chatKey // ignore: cast_nullable_to_non_nullable
as String,senderId: null == senderId ? _self.senderId : senderId // ignore: cast_nullable_to_non_nullable
as String,senderName: null == senderName ? _self.senderName : senderName // ignore: cast_nullable_to_non_nullable
as String,senderRole: null == senderRole ? _self.senderRole : senderRole // ignore: cast_nullable_to_non_nullable
as String,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String,isRead: null == isRead ? _self.isRead : isRead // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$ChatRoom {

 String get key; String get type; String get referenceId; String get participant1Id; String get participant2Id; String get participant1Name; String get participant2Name; String? get lastMessage; String? get lastMessageAt; int get unreadCount1; int get unreadCount2; String get createdAt;
/// Create a copy of ChatRoom
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChatRoomCopyWith<ChatRoom> get copyWith => _$ChatRoomCopyWithImpl<ChatRoom>(this as ChatRoom, _$identity);

  /// Serializes this ChatRoom to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ChatRoom;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChatRoom&&(identical(other.key, _this.key) || other.key == _this.key)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.referenceId, _this.referenceId) || other.referenceId == _this.referenceId)&&(identical(other.participant1Id, _this.participant1Id) || other.participant1Id == _this.participant1Id)&&(identical(other.participant2Id, _this.participant2Id) || other.participant2Id == _this.participant2Id)&&(identical(other.participant1Name, _this.participant1Name) || other.participant1Name == _this.participant1Name)&&(identical(other.participant2Name, _this.participant2Name) || other.participant2Name == _this.participant2Name)&&(identical(other.lastMessage, _this.lastMessage) || other.lastMessage == _this.lastMessage)&&(identical(other.lastMessageAt, _this.lastMessageAt) || other.lastMessageAt == _this.lastMessageAt)&&(identical(other.unreadCount1, _this.unreadCount1) || other.unreadCount1 == _this.unreadCount1)&&(identical(other.unreadCount2, _this.unreadCount2) || other.unreadCount2 == _this.unreadCount2)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ChatRoom;
  return Object.hash(runtimeType,_this.key,_this.type,_this.referenceId,_this.participant1Id,_this.participant2Id,_this.participant1Name,_this.participant2Name,_this.lastMessage,_this.lastMessageAt,_this.unreadCount1,_this.unreadCount2,_this.createdAt);
}

@override
String toString() {
  final _this = this as ChatRoom;
  return 'ChatRoom(key: ${_this.key}, type: ${_this.type}, referenceId: ${_this.referenceId}, participant1Id: ${_this.participant1Id}, participant2Id: ${_this.participant2Id}, participant1Name: ${_this.participant1Name}, participant2Name: ${_this.participant2Name}, lastMessage: ${_this.lastMessage}, lastMessageAt: ${_this.lastMessageAt}, unreadCount1: ${_this.unreadCount1}, unreadCount2: ${_this.unreadCount2}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $ChatRoomCopyWith<$Res>  {
  factory $ChatRoomCopyWith(ChatRoom value, $Res Function(ChatRoom) _then) = _$ChatRoomCopyWithImpl;
@useResult
$Res call({
 String key, String type, String referenceId, String participant1Id, String participant2Id, String participant1Name, String participant2Name, String? lastMessage, String? lastMessageAt, int unreadCount1, int unreadCount2, String createdAt
});




}
/// @nodoc
class _$ChatRoomCopyWithImpl<$Res>
    implements $ChatRoomCopyWith<$Res> {
  _$ChatRoomCopyWithImpl(this._self, this._then);

  final ChatRoom _self;
  final $Res Function(ChatRoom) _then;

/// Create a copy of ChatRoom
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? key = null,Object? type = null,Object? referenceId = null,Object? participant1Id = null,Object? participant2Id = null,Object? participant1Name = null,Object? participant2Name = null,Object? lastMessage = freezed,Object? lastMessageAt = freezed,Object? unreadCount1 = null,Object? unreadCount2 = null,Object? createdAt = null,}) {
  return _then(ChatRoom(
key: null == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,referenceId: null == referenceId ? _self.referenceId : referenceId // ignore: cast_nullable_to_non_nullable
as String,participant1Id: null == participant1Id ? _self.participant1Id : participant1Id // ignore: cast_nullable_to_non_nullable
as String,participant2Id: null == participant2Id ? _self.participant2Id : participant2Id // ignore: cast_nullable_to_non_nullable
as String,participant1Name: null == participant1Name ? _self.participant1Name : participant1Name // ignore: cast_nullable_to_non_nullable
as String,participant2Name: null == participant2Name ? _self.participant2Name : participant2Name // ignore: cast_nullable_to_non_nullable
as String,lastMessage: freezed == lastMessage ? _self.lastMessage : lastMessage // ignore: cast_nullable_to_non_nullable
as String?,lastMessageAt: freezed == lastMessageAt ? _self.lastMessageAt : lastMessageAt // ignore: cast_nullable_to_non_nullable
as String?,unreadCount1: null == unreadCount1 ? _self.unreadCount1 : unreadCount1 // ignore: cast_nullable_to_non_nullable
as int,unreadCount2: null == unreadCount2 ? _self.unreadCount2 : unreadCount2 // ignore: cast_nullable_to_non_nullable
as int,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [ChatRoom].
extension ChatRoomPatterns on ChatRoom {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ChatRoom value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ChatRoom() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ChatRoom value)  $default,){
final _that = this;
switch (_that) {
case _ChatRoom():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ChatRoom value)?  $default,){
final _that = this;
switch (_that) {
case _ChatRoom() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String key,  String type,  String referenceId,  String participant1Id,  String participant2Id,  String participant1Name,  String participant2Name,  String? lastMessage,  String? lastMessageAt,  int unreadCount1,  int unreadCount2,  String createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ChatRoom() when $default != null:
return $default(_that.key,_that.type,_that.referenceId,_that.participant1Id,_that.participant2Id,_that.participant1Name,_that.participant2Name,_that.lastMessage,_that.lastMessageAt,_that.unreadCount1,_that.unreadCount2,_that.createdAt);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String key,  String type,  String referenceId,  String participant1Id,  String participant2Id,  String participant1Name,  String participant2Name,  String? lastMessage,  String? lastMessageAt,  int unreadCount1,  int unreadCount2,  String createdAt)  $default,) {final _that = this;
switch (_that) {
case _ChatRoom():
return $default(_that.key,_that.type,_that.referenceId,_that.participant1Id,_that.participant2Id,_that.participant1Name,_that.participant2Name,_that.lastMessage,_that.lastMessageAt,_that.unreadCount1,_that.unreadCount2,_that.createdAt);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String key,  String type,  String referenceId,  String participant1Id,  String participant2Id,  String participant1Name,  String participant2Name,  String? lastMessage,  String? lastMessageAt,  int unreadCount1,  int unreadCount2,  String createdAt)?  $default,) {final _that = this;
switch (_that) {
case _ChatRoom() when $default != null:
return $default(_that.key,_that.type,_that.referenceId,_that.participant1Id,_that.participant2Id,_that.participant1Name,_that.participant2Name,_that.lastMessage,_that.lastMessageAt,_that.unreadCount1,_that.unreadCount2,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ChatRoom implements ChatRoom {
  const _ChatRoom({required this.key, required this.type, required this.referenceId, required this.participant1Id, required this.participant2Id, required this.participant1Name, required this.participant2Name, this.lastMessage, this.lastMessageAt, this.unreadCount1 = 0, this.unreadCount2 = 0, required this.createdAt});
  factory _ChatRoom.fromJson(Map<String, dynamic> json) => _$ChatRoomFromJson(json);

@override final  String key;
@override final  String type;
@override final  String referenceId;
@override final  String participant1Id;
@override final  String participant2Id;
@override final  String participant1Name;
@override final  String participant2Name;
@override final  String? lastMessage;
@override final  String? lastMessageAt;
@override@JsonKey() final  int unreadCount1;
@override@JsonKey() final  int unreadCount2;
@override final  String createdAt;

/// Create a copy of ChatRoom
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ChatRoomCopyWith<_ChatRoom> get copyWith => __$ChatRoomCopyWithImpl<_ChatRoom>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ChatRoomToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ChatRoom&&(identical(other.key, key) || other.key == key)&&(identical(other.type, type) || other.type == type)&&(identical(other.referenceId, referenceId) || other.referenceId == referenceId)&&(identical(other.participant1Id, participant1Id) || other.participant1Id == participant1Id)&&(identical(other.participant2Id, participant2Id) || other.participant2Id == participant2Id)&&(identical(other.participant1Name, participant1Name) || other.participant1Name == participant1Name)&&(identical(other.participant2Name, participant2Name) || other.participant2Name == participant2Name)&&(identical(other.lastMessage, lastMessage) || other.lastMessage == lastMessage)&&(identical(other.lastMessageAt, lastMessageAt) || other.lastMessageAt == lastMessageAt)&&(identical(other.unreadCount1, unreadCount1) || other.unreadCount1 == unreadCount1)&&(identical(other.unreadCount2, unreadCount2) || other.unreadCount2 == unreadCount2)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,key,type,referenceId,participant1Id,participant2Id,participant1Name,participant2Name,lastMessage,lastMessageAt,unreadCount1,unreadCount2,createdAt);
}

@override
String toString() {
    return 'ChatRoom(key: $key, type: $type, referenceId: $referenceId, participant1Id: $participant1Id, participant2Id: $participant2Id, participant1Name: $participant1Name, participant2Name: $participant2Name, lastMessage: $lastMessage, lastMessageAt: $lastMessageAt, unreadCount1: $unreadCount1, unreadCount2: $unreadCount2, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$ChatRoomCopyWith<$Res> implements $ChatRoomCopyWith<$Res> {
  factory _$ChatRoomCopyWith(_ChatRoom value, $Res Function(_ChatRoom) _then) = __$ChatRoomCopyWithImpl;
@override @useResult
$Res call({
 String key, String type, String referenceId, String participant1Id, String participant2Id, String participant1Name, String participant2Name, String? lastMessage, String? lastMessageAt, int unreadCount1, int unreadCount2, String createdAt
});




}
/// @nodoc
class __$ChatRoomCopyWithImpl<$Res>
    implements _$ChatRoomCopyWith<$Res> {
  __$ChatRoomCopyWithImpl(this._self, this._then);

  final _ChatRoom _self;
  final $Res Function(_ChatRoom) _then;

/// Create a copy of ChatRoom
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? key = null,Object? type = null,Object? referenceId = null,Object? participant1Id = null,Object? participant2Id = null,Object? participant1Name = null,Object? participant2Name = null,Object? lastMessage = freezed,Object? lastMessageAt = freezed,Object? unreadCount1 = null,Object? unreadCount2 = null,Object? createdAt = null,}) {
  return _then(_ChatRoom(
key: null == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,referenceId: null == referenceId ? _self.referenceId : referenceId // ignore: cast_nullable_to_non_nullable
as String,participant1Id: null == participant1Id ? _self.participant1Id : participant1Id // ignore: cast_nullable_to_non_nullable
as String,participant2Id: null == participant2Id ? _self.participant2Id : participant2Id // ignore: cast_nullable_to_non_nullable
as String,participant1Name: null == participant1Name ? _self.participant1Name : participant1Name // ignore: cast_nullable_to_non_nullable
as String,participant2Name: null == participant2Name ? _self.participant2Name : participant2Name // ignore: cast_nullable_to_non_nullable
as String,lastMessage: freezed == lastMessage ? _self.lastMessage : lastMessage // ignore: cast_nullable_to_non_nullable
as String?,lastMessageAt: freezed == lastMessageAt ? _self.lastMessageAt : lastMessageAt // ignore: cast_nullable_to_non_nullable
as String?,unreadCount1: null == unreadCount1 ? _self.unreadCount1 : unreadCount1 // ignore: cast_nullable_to_non_nullable
as int,unreadCount2: null == unreadCount2 ? _self.unreadCount2 : unreadCount2 // ignore: cast_nullable_to_non_nullable
as int,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
