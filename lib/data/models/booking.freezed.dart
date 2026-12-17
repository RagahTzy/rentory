// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'booking.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Booking {

@HiveField(0) String get id;@HiveField(1) String get userId;@HiveField(2) String get vendorId;@HiveField(3) String get productId;@HiveField(4) int get qty;@HiveField(5) String get startDate;@HiveField(6) String get endDate;@HiveField(7) String get status;@HiveField(8) String get pickupOption;@HiveField(9) String? get deliveryAddress;@HiveField(10) int get deliveryFee;@HiveField(11) int get subtotal;@HiveField(12) int get depositPercent;@HiveField(13) int get depositAmount;@HiveField(14) int get totalPaid;@HiveField(15) String? get notes;@HiveField(16) String get createdAt;@HiveField(17) String get updatedAt;
/// Create a copy of Booking
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BookingCopyWith<Booking> get copyWith => _$BookingCopyWithImpl<Booking>(this as Booking, _$identity);

  /// Serializes this Booking to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Booking;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Booking&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.vendorId, _this.vendorId) || other.vendorId == _this.vendorId)&&(identical(other.productId, _this.productId) || other.productId == _this.productId)&&(identical(other.qty, _this.qty) || other.qty == _this.qty)&&(identical(other.startDate, _this.startDate) || other.startDate == _this.startDate)&&(identical(other.endDate, _this.endDate) || other.endDate == _this.endDate)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.pickupOption, _this.pickupOption) || other.pickupOption == _this.pickupOption)&&(identical(other.deliveryAddress, _this.deliveryAddress) || other.deliveryAddress == _this.deliveryAddress)&&(identical(other.deliveryFee, _this.deliveryFee) || other.deliveryFee == _this.deliveryFee)&&(identical(other.subtotal, _this.subtotal) || other.subtotal == _this.subtotal)&&(identical(other.depositPercent, _this.depositPercent) || other.depositPercent == _this.depositPercent)&&(identical(other.depositAmount, _this.depositAmount) || other.depositAmount == _this.depositAmount)&&(identical(other.totalPaid, _this.totalPaid) || other.totalPaid == _this.totalPaid)&&(identical(other.notes, _this.notes) || other.notes == _this.notes)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Booking;
  return Object.hash(runtimeType,_this.id,_this.userId,_this.vendorId,_this.productId,_this.qty,_this.startDate,_this.endDate,_this.status,_this.pickupOption,_this.deliveryAddress,_this.deliveryFee,_this.subtotal,_this.depositPercent,_this.depositAmount,_this.totalPaid,_this.notes,_this.createdAt,_this.updatedAt);
}

@override
String toString() {
  final _this = this as Booking;
  return 'Booking(id: ${_this.id}, userId: ${_this.userId}, vendorId: ${_this.vendorId}, productId: ${_this.productId}, qty: ${_this.qty}, startDate: ${_this.startDate}, endDate: ${_this.endDate}, status: ${_this.status}, pickupOption: ${_this.pickupOption}, deliveryAddress: ${_this.deliveryAddress}, deliveryFee: ${_this.deliveryFee}, subtotal: ${_this.subtotal}, depositPercent: ${_this.depositPercent}, depositAmount: ${_this.depositAmount}, totalPaid: ${_this.totalPaid}, notes: ${_this.notes}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt})';
}


}

/// @nodoc
abstract mixin class $BookingCopyWith<$Res>  {
  factory $BookingCopyWith(Booking value, $Res Function(Booking) _then) = _$BookingCopyWithImpl;
@useResult
$Res call({
@HiveField(0) String id,@HiveField(1) String userId,@HiveField(2) String vendorId,@HiveField(3) String productId,@HiveField(4) int qty,@HiveField(5) String startDate,@HiveField(6) String endDate,@HiveField(7) String status,@HiveField(8) String pickupOption,@HiveField(9) String? deliveryAddress,@HiveField(10) int deliveryFee,@HiveField(11) int subtotal,@HiveField(12) int depositPercent,@HiveField(13) int depositAmount,@HiveField(14) int totalPaid,@HiveField(15) String? notes,@HiveField(16) String createdAt,@HiveField(17) String updatedAt
});




}
/// @nodoc
class _$BookingCopyWithImpl<$Res>
    implements $BookingCopyWith<$Res> {
  _$BookingCopyWithImpl(this._self, this._then);

  final Booking _self;
  final $Res Function(Booking) _then;

/// Create a copy of Booking
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? userId = null,Object? vendorId = null,Object? productId = null,Object? qty = null,Object? startDate = null,Object? endDate = null,Object? status = null,Object? pickupOption = null,Object? deliveryAddress = freezed,Object? deliveryFee = null,Object? subtotal = null,Object? depositPercent = null,Object? depositAmount = null,Object? totalPaid = null,Object? notes = freezed,Object? createdAt = null,Object? updatedAt = null,}) {
  return _then(Booking(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,vendorId: null == vendorId ? _self.vendorId : vendorId // ignore: cast_nullable_to_non_nullable
as String,productId: null == productId ? _self.productId : productId // ignore: cast_nullable_to_non_nullable
as String,qty: null == qty ? _self.qty : qty // ignore: cast_nullable_to_non_nullable
as int,startDate: null == startDate ? _self.startDate : startDate // ignore: cast_nullable_to_non_nullable
as String,endDate: null == endDate ? _self.endDate : endDate // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,pickupOption: null == pickupOption ? _self.pickupOption : pickupOption // ignore: cast_nullable_to_non_nullable
as String,deliveryAddress: freezed == deliveryAddress ? _self.deliveryAddress : deliveryAddress // ignore: cast_nullable_to_non_nullable
as String?,deliveryFee: null == deliveryFee ? _self.deliveryFee : deliveryFee // ignore: cast_nullable_to_non_nullable
as int,subtotal: null == subtotal ? _self.subtotal : subtotal // ignore: cast_nullable_to_non_nullable
as int,depositPercent: null == depositPercent ? _self.depositPercent : depositPercent // ignore: cast_nullable_to_non_nullable
as int,depositAmount: null == depositAmount ? _self.depositAmount : depositAmount // ignore: cast_nullable_to_non_nullable
as int,totalPaid: null == totalPaid ? _self.totalPaid : totalPaid // ignore: cast_nullable_to_non_nullable
as int,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [Booking].
extension BookingPatterns on Booking {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Booking value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Booking() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Booking value)  $default,){
final _that = this;
switch (_that) {
case _Booking():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Booking value)?  $default,){
final _that = this;
switch (_that) {
case _Booking() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@HiveField(0)  String id, @HiveField(1)  String userId, @HiveField(2)  String vendorId, @HiveField(3)  String productId, @HiveField(4)  int qty, @HiveField(5)  String startDate, @HiveField(6)  String endDate, @HiveField(7)  String status, @HiveField(8)  String pickupOption, @HiveField(9)  String? deliveryAddress, @HiveField(10)  int deliveryFee, @HiveField(11)  int subtotal, @HiveField(12)  int depositPercent, @HiveField(13)  int depositAmount, @HiveField(14)  int totalPaid, @HiveField(15)  String? notes, @HiveField(16)  String createdAt, @HiveField(17)  String updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Booking() when $default != null:
return $default(_that.id,_that.userId,_that.vendorId,_that.productId,_that.qty,_that.startDate,_that.endDate,_that.status,_that.pickupOption,_that.deliveryAddress,_that.deliveryFee,_that.subtotal,_that.depositPercent,_that.depositAmount,_that.totalPaid,_that.notes,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@HiveField(0)  String id, @HiveField(1)  String userId, @HiveField(2)  String vendorId, @HiveField(3)  String productId, @HiveField(4)  int qty, @HiveField(5)  String startDate, @HiveField(6)  String endDate, @HiveField(7)  String status, @HiveField(8)  String pickupOption, @HiveField(9)  String? deliveryAddress, @HiveField(10)  int deliveryFee, @HiveField(11)  int subtotal, @HiveField(12)  int depositPercent, @HiveField(13)  int depositAmount, @HiveField(14)  int totalPaid, @HiveField(15)  String? notes, @HiveField(16)  String createdAt, @HiveField(17)  String updatedAt)  $default,) {final _that = this;
switch (_that) {
case _Booking():
return $default(_that.id,_that.userId,_that.vendorId,_that.productId,_that.qty,_that.startDate,_that.endDate,_that.status,_that.pickupOption,_that.deliveryAddress,_that.deliveryFee,_that.subtotal,_that.depositPercent,_that.depositAmount,_that.totalPaid,_that.notes,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@HiveField(0)  String id, @HiveField(1)  String userId, @HiveField(2)  String vendorId, @HiveField(3)  String productId, @HiveField(4)  int qty, @HiveField(5)  String startDate, @HiveField(6)  String endDate, @HiveField(7)  String status, @HiveField(8)  String pickupOption, @HiveField(9)  String? deliveryAddress, @HiveField(10)  int deliveryFee, @HiveField(11)  int subtotal, @HiveField(12)  int depositPercent, @HiveField(13)  int depositAmount, @HiveField(14)  int totalPaid, @HiveField(15)  String? notes, @HiveField(16)  String createdAt, @HiveField(17)  String updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _Booking() when $default != null:
return $default(_that.id,_that.userId,_that.vendorId,_that.productId,_that.qty,_that.startDate,_that.endDate,_that.status,_that.pickupOption,_that.deliveryAddress,_that.deliveryFee,_that.subtotal,_that.depositPercent,_that.depositAmount,_that.totalPaid,_that.notes,_that.createdAt,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()
@HiveType(typeId: 2, adapterName: 'BookingAdapter')
class _Booking implements Booking {
  const _Booking({@HiveField(0) required this.id, @HiveField(1) required this.userId, @HiveField(2) required this.vendorId, @HiveField(3) required this.productId, @HiveField(4) required this.qty, @HiveField(5) required this.startDate, @HiveField(6) required this.endDate, @HiveField(7) required this.status, @HiveField(8) required this.pickupOption, @HiveField(9) this.deliveryAddress, @HiveField(10) required this.deliveryFee, @HiveField(11) required this.subtotal, @HiveField(12) required this.depositPercent, @HiveField(13) required this.depositAmount, @HiveField(14) required this.totalPaid, @HiveField(15) this.notes, @HiveField(16) required this.createdAt, @HiveField(17) required this.updatedAt});
  factory _Booking.fromJson(Map<String, dynamic> json) => _$BookingFromJson(json);

@override@HiveField(0) final  String id;
@override@HiveField(1) final  String userId;
@override@HiveField(2) final  String vendorId;
@override@HiveField(3) final  String productId;
@override@HiveField(4) final  int qty;
@override@HiveField(5) final  String startDate;
@override@HiveField(6) final  String endDate;
@override@HiveField(7) final  String status;
@override@HiveField(8) final  String pickupOption;
@override@HiveField(9) final  String? deliveryAddress;
@override@HiveField(10) final  int deliveryFee;
@override@HiveField(11) final  int subtotal;
@override@HiveField(12) final  int depositPercent;
@override@HiveField(13) final  int depositAmount;
@override@HiveField(14) final  int totalPaid;
@override@HiveField(15) final  String? notes;
@override@HiveField(16) final  String createdAt;
@override@HiveField(17) final  String updatedAt;

/// Create a copy of Booking
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BookingCopyWith<_Booking> get copyWith => __$BookingCopyWithImpl<_Booking>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BookingToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Booking&&(identical(other.id, id) || other.id == id)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.vendorId, vendorId) || other.vendorId == vendorId)&&(identical(other.productId, productId) || other.productId == productId)&&(identical(other.qty, qty) || other.qty == qty)&&(identical(other.startDate, startDate) || other.startDate == startDate)&&(identical(other.endDate, endDate) || other.endDate == endDate)&&(identical(other.status, status) || other.status == status)&&(identical(other.pickupOption, pickupOption) || other.pickupOption == pickupOption)&&(identical(other.deliveryAddress, deliveryAddress) || other.deliveryAddress == deliveryAddress)&&(identical(other.deliveryFee, deliveryFee) || other.deliveryFee == deliveryFee)&&(identical(other.subtotal, subtotal) || other.subtotal == subtotal)&&(identical(other.depositPercent, depositPercent) || other.depositPercent == depositPercent)&&(identical(other.depositAmount, depositAmount) || other.depositAmount == depositAmount)&&(identical(other.totalPaid, totalPaid) || other.totalPaid == totalPaid)&&(identical(other.notes, notes) || other.notes == notes)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,userId,vendorId,productId,qty,startDate,endDate,status,pickupOption,deliveryAddress,deliveryFee,subtotal,depositPercent,depositAmount,totalPaid,notes,createdAt,updatedAt);
}

@override
String toString() {
    return 'Booking(id: $id, userId: $userId, vendorId: $vendorId, productId: $productId, qty: $qty, startDate: $startDate, endDate: $endDate, status: $status, pickupOption: $pickupOption, deliveryAddress: $deliveryAddress, deliveryFee: $deliveryFee, subtotal: $subtotal, depositPercent: $depositPercent, depositAmount: $depositAmount, totalPaid: $totalPaid, notes: $notes, createdAt: $createdAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$BookingCopyWith<$Res> implements $BookingCopyWith<$Res> {
  factory _$BookingCopyWith(_Booking value, $Res Function(_Booking) _then) = __$BookingCopyWithImpl;
@override @useResult
$Res call({
@HiveField(0) String id,@HiveField(1) String userId,@HiveField(2) String vendorId,@HiveField(3) String productId,@HiveField(4) int qty,@HiveField(5) String startDate,@HiveField(6) String endDate,@HiveField(7) String status,@HiveField(8) String pickupOption,@HiveField(9) String? deliveryAddress,@HiveField(10) int deliveryFee,@HiveField(11) int subtotal,@HiveField(12) int depositPercent,@HiveField(13) int depositAmount,@HiveField(14) int totalPaid,@HiveField(15) String? notes,@HiveField(16) String createdAt,@HiveField(17) String updatedAt
});




}
/// @nodoc
class __$BookingCopyWithImpl<$Res>
    implements _$BookingCopyWith<$Res> {
  __$BookingCopyWithImpl(this._self, this._then);

  final _Booking _self;
  final $Res Function(_Booking) _then;

/// Create a copy of Booking
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? userId = null,Object? vendorId = null,Object? productId = null,Object? qty = null,Object? startDate = null,Object? endDate = null,Object? status = null,Object? pickupOption = null,Object? deliveryAddress = freezed,Object? deliveryFee = null,Object? subtotal = null,Object? depositPercent = null,Object? depositAmount = null,Object? totalPaid = null,Object? notes = freezed,Object? createdAt = null,Object? updatedAt = null,}) {
  return _then(_Booking(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,vendorId: null == vendorId ? _self.vendorId : vendorId // ignore: cast_nullable_to_non_nullable
as String,productId: null == productId ? _self.productId : productId // ignore: cast_nullable_to_non_nullable
as String,qty: null == qty ? _self.qty : qty // ignore: cast_nullable_to_non_nullable
as int,startDate: null == startDate ? _self.startDate : startDate // ignore: cast_nullable_to_non_nullable
as String,endDate: null == endDate ? _self.endDate : endDate // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,pickupOption: null == pickupOption ? _self.pickupOption : pickupOption // ignore: cast_nullable_to_non_nullable
as String,deliveryAddress: freezed == deliveryAddress ? _self.deliveryAddress : deliveryAddress // ignore: cast_nullable_to_non_nullable
as String?,deliveryFee: null == deliveryFee ? _self.deliveryFee : deliveryFee // ignore: cast_nullable_to_non_nullable
as int,subtotal: null == subtotal ? _self.subtotal : subtotal // ignore: cast_nullable_to_non_nullable
as int,depositPercent: null == depositPercent ? _self.depositPercent : depositPercent // ignore: cast_nullable_to_non_nullable
as int,depositAmount: null == depositAmount ? _self.depositAmount : depositAmount // ignore: cast_nullable_to_non_nullable
as int,totalPaid: null == totalPaid ? _self.totalPaid : totalPaid // ignore: cast_nullable_to_non_nullable
as int,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
