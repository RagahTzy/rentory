// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'rental.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Rental {

 String get id; String get bookingId; String get userId; String get vendorId; String get productId; int get qty; String get startDate; String get endDate; String? get actualStartDate; String? get actualEndDate; String get status; String get pickupOption; String? get deliveryAddress; int get deliveryFee; int get subtotal; int get depositAmount; int get totalPaid; int get lateFee; int get damageFee; String? get notes; String? get handoverPhotoUrl; String? get returnPhotoUrl; String get createdAt; String get updatedAt;
/// Create a copy of Rental
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RentalCopyWith<Rental> get copyWith => _$RentalCopyWithImpl<Rental>(this as Rental, _$identity);

  /// Serializes this Rental to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Rental;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Rental&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.bookingId, _this.bookingId) || other.bookingId == _this.bookingId)&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.vendorId, _this.vendorId) || other.vendorId == _this.vendorId)&&(identical(other.productId, _this.productId) || other.productId == _this.productId)&&(identical(other.qty, _this.qty) || other.qty == _this.qty)&&(identical(other.startDate, _this.startDate) || other.startDate == _this.startDate)&&(identical(other.endDate, _this.endDate) || other.endDate == _this.endDate)&&(identical(other.actualStartDate, _this.actualStartDate) || other.actualStartDate == _this.actualStartDate)&&(identical(other.actualEndDate, _this.actualEndDate) || other.actualEndDate == _this.actualEndDate)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.pickupOption, _this.pickupOption) || other.pickupOption == _this.pickupOption)&&(identical(other.deliveryAddress, _this.deliveryAddress) || other.deliveryAddress == _this.deliveryAddress)&&(identical(other.deliveryFee, _this.deliveryFee) || other.deliveryFee == _this.deliveryFee)&&(identical(other.subtotal, _this.subtotal) || other.subtotal == _this.subtotal)&&(identical(other.depositAmount, _this.depositAmount) || other.depositAmount == _this.depositAmount)&&(identical(other.totalPaid, _this.totalPaid) || other.totalPaid == _this.totalPaid)&&(identical(other.lateFee, _this.lateFee) || other.lateFee == _this.lateFee)&&(identical(other.damageFee, _this.damageFee) || other.damageFee == _this.damageFee)&&(identical(other.notes, _this.notes) || other.notes == _this.notes)&&(identical(other.handoverPhotoUrl, _this.handoverPhotoUrl) || other.handoverPhotoUrl == _this.handoverPhotoUrl)&&(identical(other.returnPhotoUrl, _this.returnPhotoUrl) || other.returnPhotoUrl == _this.returnPhotoUrl)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Rental;
  return Object.hashAll([runtimeType,_this.id,_this.bookingId,_this.userId,_this.vendorId,_this.productId,_this.qty,_this.startDate,_this.endDate,_this.actualStartDate,_this.actualEndDate,_this.status,_this.pickupOption,_this.deliveryAddress,_this.deliveryFee,_this.subtotal,_this.depositAmount,_this.totalPaid,_this.lateFee,_this.damageFee,_this.notes,_this.handoverPhotoUrl,_this.returnPhotoUrl,_this.createdAt,_this.updatedAt]);
}

@override
String toString() {
  final _this = this as Rental;
  return 'Rental(id: ${_this.id}, bookingId: ${_this.bookingId}, userId: ${_this.userId}, vendorId: ${_this.vendorId}, productId: ${_this.productId}, qty: ${_this.qty}, startDate: ${_this.startDate}, endDate: ${_this.endDate}, actualStartDate: ${_this.actualStartDate}, actualEndDate: ${_this.actualEndDate}, status: ${_this.status}, pickupOption: ${_this.pickupOption}, deliveryAddress: ${_this.deliveryAddress}, deliveryFee: ${_this.deliveryFee}, subtotal: ${_this.subtotal}, depositAmount: ${_this.depositAmount}, totalPaid: ${_this.totalPaid}, lateFee: ${_this.lateFee}, damageFee: ${_this.damageFee}, notes: ${_this.notes}, handoverPhotoUrl: ${_this.handoverPhotoUrl}, returnPhotoUrl: ${_this.returnPhotoUrl}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt})';
}


}

/// @nodoc
abstract mixin class $RentalCopyWith<$Res>  {
  factory $RentalCopyWith(Rental value, $Res Function(Rental) _then) = _$RentalCopyWithImpl;
@useResult
$Res call({
 String id, String bookingId, String userId, String vendorId, String productId, int qty, String startDate, String endDate, String? actualStartDate, String? actualEndDate, String status, String pickupOption, String? deliveryAddress, int deliveryFee, int subtotal, int depositAmount, int totalPaid, int lateFee, int damageFee, String? notes, String? handoverPhotoUrl, String? returnPhotoUrl, String createdAt, String updatedAt
});




}
/// @nodoc
class _$RentalCopyWithImpl<$Res>
    implements $RentalCopyWith<$Res> {
  _$RentalCopyWithImpl(this._self, this._then);

  final Rental _self;
  final $Res Function(Rental) _then;

/// Create a copy of Rental
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? bookingId = null,Object? userId = null,Object? vendorId = null,Object? productId = null,Object? qty = null,Object? startDate = null,Object? endDate = null,Object? actualStartDate = freezed,Object? actualEndDate = freezed,Object? status = null,Object? pickupOption = null,Object? deliveryAddress = freezed,Object? deliveryFee = null,Object? subtotal = null,Object? depositAmount = null,Object? totalPaid = null,Object? lateFee = null,Object? damageFee = null,Object? notes = freezed,Object? handoverPhotoUrl = freezed,Object? returnPhotoUrl = freezed,Object? createdAt = null,Object? updatedAt = null,}) {
  return _then(Rental(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,bookingId: null == bookingId ? _self.bookingId : bookingId // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,vendorId: null == vendorId ? _self.vendorId : vendorId // ignore: cast_nullable_to_non_nullable
as String,productId: null == productId ? _self.productId : productId // ignore: cast_nullable_to_non_nullable
as String,qty: null == qty ? _self.qty : qty // ignore: cast_nullable_to_non_nullable
as int,startDate: null == startDate ? _self.startDate : startDate // ignore: cast_nullable_to_non_nullable
as String,endDate: null == endDate ? _self.endDate : endDate // ignore: cast_nullable_to_non_nullable
as String,actualStartDate: freezed == actualStartDate ? _self.actualStartDate : actualStartDate // ignore: cast_nullable_to_non_nullable
as String?,actualEndDate: freezed == actualEndDate ? _self.actualEndDate : actualEndDate // ignore: cast_nullable_to_non_nullable
as String?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,pickupOption: null == pickupOption ? _self.pickupOption : pickupOption // ignore: cast_nullable_to_non_nullable
as String,deliveryAddress: freezed == deliveryAddress ? _self.deliveryAddress : deliveryAddress // ignore: cast_nullable_to_non_nullable
as String?,deliveryFee: null == deliveryFee ? _self.deliveryFee : deliveryFee // ignore: cast_nullable_to_non_nullable
as int,subtotal: null == subtotal ? _self.subtotal : subtotal // ignore: cast_nullable_to_non_nullable
as int,depositAmount: null == depositAmount ? _self.depositAmount : depositAmount // ignore: cast_nullable_to_non_nullable
as int,totalPaid: null == totalPaid ? _self.totalPaid : totalPaid // ignore: cast_nullable_to_non_nullable
as int,lateFee: null == lateFee ? _self.lateFee : lateFee // ignore: cast_nullable_to_non_nullable
as int,damageFee: null == damageFee ? _self.damageFee : damageFee // ignore: cast_nullable_to_non_nullable
as int,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,handoverPhotoUrl: freezed == handoverPhotoUrl ? _self.handoverPhotoUrl : handoverPhotoUrl // ignore: cast_nullable_to_non_nullable
as String?,returnPhotoUrl: freezed == returnPhotoUrl ? _self.returnPhotoUrl : returnPhotoUrl // ignore: cast_nullable_to_non_nullable
as String?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [Rental].
extension RentalPatterns on Rental {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Rental value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Rental() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Rental value)  $default,){
final _that = this;
switch (_that) {
case _Rental():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Rental value)?  $default,){
final _that = this;
switch (_that) {
case _Rental() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String bookingId,  String userId,  String vendorId,  String productId,  int qty,  String startDate,  String endDate,  String? actualStartDate,  String? actualEndDate,  String status,  String pickupOption,  String? deliveryAddress,  int deliveryFee,  int subtotal,  int depositAmount,  int totalPaid,  int lateFee,  int damageFee,  String? notes,  String? handoverPhotoUrl,  String? returnPhotoUrl,  String createdAt,  String updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Rental() when $default != null:
return $default(_that.id,_that.bookingId,_that.userId,_that.vendorId,_that.productId,_that.qty,_that.startDate,_that.endDate,_that.actualStartDate,_that.actualEndDate,_that.status,_that.pickupOption,_that.deliveryAddress,_that.deliveryFee,_that.subtotal,_that.depositAmount,_that.totalPaid,_that.lateFee,_that.damageFee,_that.notes,_that.handoverPhotoUrl,_that.returnPhotoUrl,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String bookingId,  String userId,  String vendorId,  String productId,  int qty,  String startDate,  String endDate,  String? actualStartDate,  String? actualEndDate,  String status,  String pickupOption,  String? deliveryAddress,  int deliveryFee,  int subtotal,  int depositAmount,  int totalPaid,  int lateFee,  int damageFee,  String? notes,  String? handoverPhotoUrl,  String? returnPhotoUrl,  String createdAt,  String updatedAt)  $default,) {final _that = this;
switch (_that) {
case _Rental():
return $default(_that.id,_that.bookingId,_that.userId,_that.vendorId,_that.productId,_that.qty,_that.startDate,_that.endDate,_that.actualStartDate,_that.actualEndDate,_that.status,_that.pickupOption,_that.deliveryAddress,_that.deliveryFee,_that.subtotal,_that.depositAmount,_that.totalPaid,_that.lateFee,_that.damageFee,_that.notes,_that.handoverPhotoUrl,_that.returnPhotoUrl,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String bookingId,  String userId,  String vendorId,  String productId,  int qty,  String startDate,  String endDate,  String? actualStartDate,  String? actualEndDate,  String status,  String pickupOption,  String? deliveryAddress,  int deliveryFee,  int subtotal,  int depositAmount,  int totalPaid,  int lateFee,  int damageFee,  String? notes,  String? handoverPhotoUrl,  String? returnPhotoUrl,  String createdAt,  String updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _Rental() when $default != null:
return $default(_that.id,_that.bookingId,_that.userId,_that.vendorId,_that.productId,_that.qty,_that.startDate,_that.endDate,_that.actualStartDate,_that.actualEndDate,_that.status,_that.pickupOption,_that.deliveryAddress,_that.deliveryFee,_that.subtotal,_that.depositAmount,_that.totalPaid,_that.lateFee,_that.damageFee,_that.notes,_that.handoverPhotoUrl,_that.returnPhotoUrl,_that.createdAt,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Rental implements Rental {
  const _Rental({required this.id, required this.bookingId, required this.userId, required this.vendorId, required this.productId, required this.qty, required this.startDate, required this.endDate, this.actualStartDate, this.actualEndDate, required this.status, required this.pickupOption, this.deliveryAddress, required this.deliveryFee, required this.subtotal, required this.depositAmount, required this.totalPaid, this.lateFee = 0, this.damageFee = 0, this.notes, this.handoverPhotoUrl, this.returnPhotoUrl, required this.createdAt, required this.updatedAt});
  factory _Rental.fromJson(Map<String, dynamic> json) => _$RentalFromJson(json);

@override final  String id;
@override final  String bookingId;
@override final  String userId;
@override final  String vendorId;
@override final  String productId;
@override final  int qty;
@override final  String startDate;
@override final  String endDate;
@override final  String? actualStartDate;
@override final  String? actualEndDate;
@override final  String status;
@override final  String pickupOption;
@override final  String? deliveryAddress;
@override final  int deliveryFee;
@override final  int subtotal;
@override final  int depositAmount;
@override final  int totalPaid;
@override@JsonKey() final  int lateFee;
@override@JsonKey() final  int damageFee;
@override final  String? notes;
@override final  String? handoverPhotoUrl;
@override final  String? returnPhotoUrl;
@override final  String createdAt;
@override final  String updatedAt;

/// Create a copy of Rental
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RentalCopyWith<_Rental> get copyWith => __$RentalCopyWithImpl<_Rental>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RentalToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Rental&&(identical(other.id, id) || other.id == id)&&(identical(other.bookingId, bookingId) || other.bookingId == bookingId)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.vendorId, vendorId) || other.vendorId == vendorId)&&(identical(other.productId, productId) || other.productId == productId)&&(identical(other.qty, qty) || other.qty == qty)&&(identical(other.startDate, startDate) || other.startDate == startDate)&&(identical(other.endDate, endDate) || other.endDate == endDate)&&(identical(other.actualStartDate, actualStartDate) || other.actualStartDate == actualStartDate)&&(identical(other.actualEndDate, actualEndDate) || other.actualEndDate == actualEndDate)&&(identical(other.status, status) || other.status == status)&&(identical(other.pickupOption, pickupOption) || other.pickupOption == pickupOption)&&(identical(other.deliveryAddress, deliveryAddress) || other.deliveryAddress == deliveryAddress)&&(identical(other.deliveryFee, deliveryFee) || other.deliveryFee == deliveryFee)&&(identical(other.subtotal, subtotal) || other.subtotal == subtotal)&&(identical(other.depositAmount, depositAmount) || other.depositAmount == depositAmount)&&(identical(other.totalPaid, totalPaid) || other.totalPaid == totalPaid)&&(identical(other.lateFee, lateFee) || other.lateFee == lateFee)&&(identical(other.damageFee, damageFee) || other.damageFee == damageFee)&&(identical(other.notes, notes) || other.notes == notes)&&(identical(other.handoverPhotoUrl, handoverPhotoUrl) || other.handoverPhotoUrl == handoverPhotoUrl)&&(identical(other.returnPhotoUrl, returnPhotoUrl) || other.returnPhotoUrl == returnPhotoUrl)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,id,bookingId,userId,vendorId,productId,qty,startDate,endDate,actualStartDate,actualEndDate,status,pickupOption,deliveryAddress,deliveryFee,subtotal,depositAmount,totalPaid,lateFee,damageFee,notes,handoverPhotoUrl,returnPhotoUrl,createdAt,updatedAt]);
}

@override
String toString() {
    return 'Rental(id: $id, bookingId: $bookingId, userId: $userId, vendorId: $vendorId, productId: $productId, qty: $qty, startDate: $startDate, endDate: $endDate, actualStartDate: $actualStartDate, actualEndDate: $actualEndDate, status: $status, pickupOption: $pickupOption, deliveryAddress: $deliveryAddress, deliveryFee: $deliveryFee, subtotal: $subtotal, depositAmount: $depositAmount, totalPaid: $totalPaid, lateFee: $lateFee, damageFee: $damageFee, notes: $notes, handoverPhotoUrl: $handoverPhotoUrl, returnPhotoUrl: $returnPhotoUrl, createdAt: $createdAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$RentalCopyWith<$Res> implements $RentalCopyWith<$Res> {
  factory _$RentalCopyWith(_Rental value, $Res Function(_Rental) _then) = __$RentalCopyWithImpl;
@override @useResult
$Res call({
 String id, String bookingId, String userId, String vendorId, String productId, int qty, String startDate, String endDate, String? actualStartDate, String? actualEndDate, String status, String pickupOption, String? deliveryAddress, int deliveryFee, int subtotal, int depositAmount, int totalPaid, int lateFee, int damageFee, String? notes, String? handoverPhotoUrl, String? returnPhotoUrl, String createdAt, String updatedAt
});




}
/// @nodoc
class __$RentalCopyWithImpl<$Res>
    implements _$RentalCopyWith<$Res> {
  __$RentalCopyWithImpl(this._self, this._then);

  final _Rental _self;
  final $Res Function(_Rental) _then;

/// Create a copy of Rental
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? bookingId = null,Object? userId = null,Object? vendorId = null,Object? productId = null,Object? qty = null,Object? startDate = null,Object? endDate = null,Object? actualStartDate = freezed,Object? actualEndDate = freezed,Object? status = null,Object? pickupOption = null,Object? deliveryAddress = freezed,Object? deliveryFee = null,Object? subtotal = null,Object? depositAmount = null,Object? totalPaid = null,Object? lateFee = null,Object? damageFee = null,Object? notes = freezed,Object? handoverPhotoUrl = freezed,Object? returnPhotoUrl = freezed,Object? createdAt = null,Object? updatedAt = null,}) {
  return _then(_Rental(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,bookingId: null == bookingId ? _self.bookingId : bookingId // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,vendorId: null == vendorId ? _self.vendorId : vendorId // ignore: cast_nullable_to_non_nullable
as String,productId: null == productId ? _self.productId : productId // ignore: cast_nullable_to_non_nullable
as String,qty: null == qty ? _self.qty : qty // ignore: cast_nullable_to_non_nullable
as int,startDate: null == startDate ? _self.startDate : startDate // ignore: cast_nullable_to_non_nullable
as String,endDate: null == endDate ? _self.endDate : endDate // ignore: cast_nullable_to_non_nullable
as String,actualStartDate: freezed == actualStartDate ? _self.actualStartDate : actualStartDate // ignore: cast_nullable_to_non_nullable
as String?,actualEndDate: freezed == actualEndDate ? _self.actualEndDate : actualEndDate // ignore: cast_nullable_to_non_nullable
as String?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,pickupOption: null == pickupOption ? _self.pickupOption : pickupOption // ignore: cast_nullable_to_non_nullable
as String,deliveryAddress: freezed == deliveryAddress ? _self.deliveryAddress : deliveryAddress // ignore: cast_nullable_to_non_nullable
as String?,deliveryFee: null == deliveryFee ? _self.deliveryFee : deliveryFee // ignore: cast_nullable_to_non_nullable
as int,subtotal: null == subtotal ? _self.subtotal : subtotal // ignore: cast_nullable_to_non_nullable
as int,depositAmount: null == depositAmount ? _self.depositAmount : depositAmount // ignore: cast_nullable_to_non_nullable
as int,totalPaid: null == totalPaid ? _self.totalPaid : totalPaid // ignore: cast_nullable_to_non_nullable
as int,lateFee: null == lateFee ? _self.lateFee : lateFee // ignore: cast_nullable_to_non_nullable
as int,damageFee: null == damageFee ? _self.damageFee : damageFee // ignore: cast_nullable_to_non_nullable
as int,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,handoverPhotoUrl: freezed == handoverPhotoUrl ? _self.handoverPhotoUrl : handoverPhotoUrl // ignore: cast_nullable_to_non_nullable
as String?,returnPhotoUrl: freezed == returnPhotoUrl ? _self.returnPhotoUrl : returnPhotoUrl // ignore: cast_nullable_to_non_nullable
as String?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
