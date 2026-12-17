// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'payment.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Payment {

@HiveField(0) String get id;@HiveField(1) String? get rentalId;@HiveField(2) String? get bookingId;@HiveField(3) String get userId;@HiveField(4) String get vendorId;@HiveField(5) String get type;@HiveField(6) int get amount;@HiveField(7) String get status;@HiveField(8) String? get proofUrl;@HiveField(9) String? get verifiedAt;@HiveField(10) String? get verifiedBy;@HiveField(11) String? get notes;@HiveField(12) String get createdAt;
/// Create a copy of Payment
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PaymentCopyWith<Payment> get copyWith => _$PaymentCopyWithImpl<Payment>(this as Payment, _$identity);

  /// Serializes this Payment to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Payment;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Payment&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.rentalId, _this.rentalId) || other.rentalId == _this.rentalId)&&(identical(other.bookingId, _this.bookingId) || other.bookingId == _this.bookingId)&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.vendorId, _this.vendorId) || other.vendorId == _this.vendorId)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.amount, _this.amount) || other.amount == _this.amount)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.proofUrl, _this.proofUrl) || other.proofUrl == _this.proofUrl)&&(identical(other.verifiedAt, _this.verifiedAt) || other.verifiedAt == _this.verifiedAt)&&(identical(other.verifiedBy, _this.verifiedBy) || other.verifiedBy == _this.verifiedBy)&&(identical(other.notes, _this.notes) || other.notes == _this.notes)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Payment;
  return Object.hash(runtimeType,_this.id,_this.rentalId,_this.bookingId,_this.userId,_this.vendorId,_this.type,_this.amount,_this.status,_this.proofUrl,_this.verifiedAt,_this.verifiedBy,_this.notes,_this.createdAt);
}

@override
String toString() {
  final _this = this as Payment;
  return 'Payment(id: ${_this.id}, rentalId: ${_this.rentalId}, bookingId: ${_this.bookingId}, userId: ${_this.userId}, vendorId: ${_this.vendorId}, type: ${_this.type}, amount: ${_this.amount}, status: ${_this.status}, proofUrl: ${_this.proofUrl}, verifiedAt: ${_this.verifiedAt}, verifiedBy: ${_this.verifiedBy}, notes: ${_this.notes}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $PaymentCopyWith<$Res>  {
  factory $PaymentCopyWith(Payment value, $Res Function(Payment) _then) = _$PaymentCopyWithImpl;
@useResult
$Res call({
@HiveField(0) String id,@HiveField(1) String? rentalId,@HiveField(2) String? bookingId,@HiveField(3) String userId,@HiveField(4) String vendorId,@HiveField(5) String type,@HiveField(6) int amount,@HiveField(7) String status,@HiveField(8) String? proofUrl,@HiveField(9) String? verifiedAt,@HiveField(10) String? verifiedBy,@HiveField(11) String? notes,@HiveField(12) String createdAt
});




}
/// @nodoc
class _$PaymentCopyWithImpl<$Res>
    implements $PaymentCopyWith<$Res> {
  _$PaymentCopyWithImpl(this._self, this._then);

  final Payment _self;
  final $Res Function(Payment) _then;

/// Create a copy of Payment
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? rentalId = freezed,Object? bookingId = freezed,Object? userId = null,Object? vendorId = null,Object? type = null,Object? amount = null,Object? status = null,Object? proofUrl = freezed,Object? verifiedAt = freezed,Object? verifiedBy = freezed,Object? notes = freezed,Object? createdAt = null,}) {
  return _then(Payment(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,rentalId: freezed == rentalId ? _self.rentalId : rentalId // ignore: cast_nullable_to_non_nullable
as String?,bookingId: freezed == bookingId ? _self.bookingId : bookingId // ignore: cast_nullable_to_non_nullable
as String?,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,vendorId: null == vendorId ? _self.vendorId : vendorId // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,proofUrl: freezed == proofUrl ? _self.proofUrl : proofUrl // ignore: cast_nullable_to_non_nullable
as String?,verifiedAt: freezed == verifiedAt ? _self.verifiedAt : verifiedAt // ignore: cast_nullable_to_non_nullable
as String?,verifiedBy: freezed == verifiedBy ? _self.verifiedBy : verifiedBy // ignore: cast_nullable_to_non_nullable
as String?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [Payment].
extension PaymentPatterns on Payment {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Payment value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Payment() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Payment value)  $default,){
final _that = this;
switch (_that) {
case _Payment():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Payment value)?  $default,){
final _that = this;
switch (_that) {
case _Payment() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@HiveField(0)  String id, @HiveField(1)  String? rentalId, @HiveField(2)  String? bookingId, @HiveField(3)  String userId, @HiveField(4)  String vendorId, @HiveField(5)  String type, @HiveField(6)  int amount, @HiveField(7)  String status, @HiveField(8)  String? proofUrl, @HiveField(9)  String? verifiedAt, @HiveField(10)  String? verifiedBy, @HiveField(11)  String? notes, @HiveField(12)  String createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Payment() when $default != null:
return $default(_that.id,_that.rentalId,_that.bookingId,_that.userId,_that.vendorId,_that.type,_that.amount,_that.status,_that.proofUrl,_that.verifiedAt,_that.verifiedBy,_that.notes,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@HiveField(0)  String id, @HiveField(1)  String? rentalId, @HiveField(2)  String? bookingId, @HiveField(3)  String userId, @HiveField(4)  String vendorId, @HiveField(5)  String type, @HiveField(6)  int amount, @HiveField(7)  String status, @HiveField(8)  String? proofUrl, @HiveField(9)  String? verifiedAt, @HiveField(10)  String? verifiedBy, @HiveField(11)  String? notes, @HiveField(12)  String createdAt)  $default,) {final _that = this;
switch (_that) {
case _Payment():
return $default(_that.id,_that.rentalId,_that.bookingId,_that.userId,_that.vendorId,_that.type,_that.amount,_that.status,_that.proofUrl,_that.verifiedAt,_that.verifiedBy,_that.notes,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@HiveField(0)  String id, @HiveField(1)  String? rentalId, @HiveField(2)  String? bookingId, @HiveField(3)  String userId, @HiveField(4)  String vendorId, @HiveField(5)  String type, @HiveField(6)  int amount, @HiveField(7)  String status, @HiveField(8)  String? proofUrl, @HiveField(9)  String? verifiedAt, @HiveField(10)  String? verifiedBy, @HiveField(11)  String? notes, @HiveField(12)  String createdAt)?  $default,) {final _that = this;
switch (_that) {
case _Payment() when $default != null:
return $default(_that.id,_that.rentalId,_that.bookingId,_that.userId,_that.vendorId,_that.type,_that.amount,_that.status,_that.proofUrl,_that.verifiedAt,_that.verifiedBy,_that.notes,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()
@HiveType(typeId: 4, adapterName: 'PaymentAdapter')
class _Payment implements Payment {
  const _Payment({@HiveField(0) required this.id, @HiveField(1) this.rentalId, @HiveField(2) this.bookingId, @HiveField(3) required this.userId, @HiveField(4) required this.vendorId, @HiveField(5) required this.type, @HiveField(6) required this.amount, @HiveField(7) required this.status, @HiveField(8) this.proofUrl, @HiveField(9) this.verifiedAt, @HiveField(10) this.verifiedBy, @HiveField(11) this.notes, @HiveField(12) required this.createdAt});
  factory _Payment.fromJson(Map<String, dynamic> json) => _$PaymentFromJson(json);

@override@HiveField(0) final  String id;
@override@HiveField(1) final  String? rentalId;
@override@HiveField(2) final  String? bookingId;
@override@HiveField(3) final  String userId;
@override@HiveField(4) final  String vendorId;
@override@HiveField(5) final  String type;
@override@HiveField(6) final  int amount;
@override@HiveField(7) final  String status;
@override@HiveField(8) final  String? proofUrl;
@override@HiveField(9) final  String? verifiedAt;
@override@HiveField(10) final  String? verifiedBy;
@override@HiveField(11) final  String? notes;
@override@HiveField(12) final  String createdAt;

/// Create a copy of Payment
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PaymentCopyWith<_Payment> get copyWith => __$PaymentCopyWithImpl<_Payment>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PaymentToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Payment&&(identical(other.id, id) || other.id == id)&&(identical(other.rentalId, rentalId) || other.rentalId == rentalId)&&(identical(other.bookingId, bookingId) || other.bookingId == bookingId)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.vendorId, vendorId) || other.vendorId == vendorId)&&(identical(other.type, type) || other.type == type)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.status, status) || other.status == status)&&(identical(other.proofUrl, proofUrl) || other.proofUrl == proofUrl)&&(identical(other.verifiedAt, verifiedAt) || other.verifiedAt == verifiedAt)&&(identical(other.verifiedBy, verifiedBy) || other.verifiedBy == verifiedBy)&&(identical(other.notes, notes) || other.notes == notes)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,rentalId,bookingId,userId,vendorId,type,amount,status,proofUrl,verifiedAt,verifiedBy,notes,createdAt);
}

@override
String toString() {
    return 'Payment(id: $id, rentalId: $rentalId, bookingId: $bookingId, userId: $userId, vendorId: $vendorId, type: $type, amount: $amount, status: $status, proofUrl: $proofUrl, verifiedAt: $verifiedAt, verifiedBy: $verifiedBy, notes: $notes, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$PaymentCopyWith<$Res> implements $PaymentCopyWith<$Res> {
  factory _$PaymentCopyWith(_Payment value, $Res Function(_Payment) _then) = __$PaymentCopyWithImpl;
@override @useResult
$Res call({
@HiveField(0) String id,@HiveField(1) String? rentalId,@HiveField(2) String? bookingId,@HiveField(3) String userId,@HiveField(4) String vendorId,@HiveField(5) String type,@HiveField(6) int amount,@HiveField(7) String status,@HiveField(8) String? proofUrl,@HiveField(9) String? verifiedAt,@HiveField(10) String? verifiedBy,@HiveField(11) String? notes,@HiveField(12) String createdAt
});




}
/// @nodoc
class __$PaymentCopyWithImpl<$Res>
    implements _$PaymentCopyWith<$Res> {
  __$PaymentCopyWithImpl(this._self, this._then);

  final _Payment _self;
  final $Res Function(_Payment) _then;

/// Create a copy of Payment
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? rentalId = freezed,Object? bookingId = freezed,Object? userId = null,Object? vendorId = null,Object? type = null,Object? amount = null,Object? status = null,Object? proofUrl = freezed,Object? verifiedAt = freezed,Object? verifiedBy = freezed,Object? notes = freezed,Object? createdAt = null,}) {
  return _then(_Payment(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,rentalId: freezed == rentalId ? _self.rentalId : rentalId // ignore: cast_nullable_to_non_nullable
as String?,bookingId: freezed == bookingId ? _self.bookingId : bookingId // ignore: cast_nullable_to_non_nullable
as String?,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,vendorId: null == vendorId ? _self.vendorId : vendorId // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,proofUrl: freezed == proofUrl ? _self.proofUrl : proofUrl // ignore: cast_nullable_to_non_nullable
as String?,verifiedAt: freezed == verifiedAt ? _self.verifiedAt : verifiedAt // ignore: cast_nullable_to_non_nullable
as String?,verifiedBy: freezed == verifiedBy ? _self.verifiedBy : verifiedBy // ignore: cast_nullable_to_non_nullable
as String?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
