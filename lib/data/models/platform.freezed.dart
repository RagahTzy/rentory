// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'platform.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$UserContact {

 String get id; String get nama; String get email; String get noHp; String get role; String get updatedAt;
/// Create a copy of UserContact
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UserContactCopyWith<UserContact> get copyWith => _$UserContactCopyWithImpl<UserContact>(this as UserContact, _$identity);

  /// Serializes this UserContact to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as UserContact;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UserContact&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.nama, _this.nama) || other.nama == _this.nama)&&(identical(other.email, _this.email) || other.email == _this.email)&&(identical(other.noHp, _this.noHp) || other.noHp == _this.noHp)&&(identical(other.role, _this.role) || other.role == _this.role)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as UserContact;
  return Object.hash(runtimeType,_this.id,_this.nama,_this.email,_this.noHp,_this.role,_this.updatedAt);
}

@override
String toString() {
  final _this = this as UserContact;
  return 'UserContact(id: ${_this.id}, nama: ${_this.nama}, email: ${_this.email}, noHp: ${_this.noHp}, role: ${_this.role}, updatedAt: ${_this.updatedAt})';
}


}

/// @nodoc
abstract mixin class $UserContactCopyWith<$Res>  {
  factory $UserContactCopyWith(UserContact value, $Res Function(UserContact) _then) = _$UserContactCopyWithImpl;
@useResult
$Res call({
 String id, String nama, String email, String noHp, String role, String updatedAt
});




}
/// @nodoc
class _$UserContactCopyWithImpl<$Res>
    implements $UserContactCopyWith<$Res> {
  _$UserContactCopyWithImpl(this._self, this._then);

  final UserContact _self;
  final $Res Function(UserContact) _then;

/// Create a copy of UserContact
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? nama = null,Object? email = null,Object? noHp = null,Object? role = null,Object? updatedAt = null,}) {
  return _then(UserContact(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,nama: null == nama ? _self.nama : nama // ignore: cast_nullable_to_non_nullable
as String,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,noHp: null == noHp ? _self.noHp : noHp // ignore: cast_nullable_to_non_nullable
as String,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as String,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [UserContact].
extension UserContactPatterns on UserContact {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UserContact value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UserContact() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UserContact value)  $default,){
final _that = this;
switch (_that) {
case _UserContact():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UserContact value)?  $default,){
final _that = this;
switch (_that) {
case _UserContact() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String nama,  String email,  String noHp,  String role,  String updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UserContact() when $default != null:
return $default(_that.id,_that.nama,_that.email,_that.noHp,_that.role,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String nama,  String email,  String noHp,  String role,  String updatedAt)  $default,) {final _that = this;
switch (_that) {
case _UserContact():
return $default(_that.id,_that.nama,_that.email,_that.noHp,_that.role,_that.updatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String nama,  String email,  String noHp,  String role,  String updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _UserContact() when $default != null:
return $default(_that.id,_that.nama,_that.email,_that.noHp,_that.role,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _UserContact implements UserContact {
  const _UserContact({required this.id, required this.nama, required this.email, this.noHp = '', required this.role, required this.updatedAt});
  factory _UserContact.fromJson(Map<String, dynamic> json) => _$UserContactFromJson(json);

@override final  String id;
@override final  String nama;
@override final  String email;
@override@JsonKey() final  String noHp;
@override final  String role;
@override final  String updatedAt;

/// Create a copy of UserContact
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UserContactCopyWith<_UserContact> get copyWith => __$UserContactCopyWithImpl<_UserContact>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UserContactToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _UserContact&&(identical(other.id, id) || other.id == id)&&(identical(other.nama, nama) || other.nama == nama)&&(identical(other.email, email) || other.email == email)&&(identical(other.noHp, noHp) || other.noHp == noHp)&&(identical(other.role, role) || other.role == role)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,nama,email,noHp,role,updatedAt);
}

@override
String toString() {
    return 'UserContact(id: $id, nama: $nama, email: $email, noHp: $noHp, role: $role, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$UserContactCopyWith<$Res> implements $UserContactCopyWith<$Res> {
  factory _$UserContactCopyWith(_UserContact value, $Res Function(_UserContact) _then) = __$UserContactCopyWithImpl;
@override @useResult
$Res call({
 String id, String nama, String email, String noHp, String role, String updatedAt
});




}
/// @nodoc
class __$UserContactCopyWithImpl<$Res>
    implements _$UserContactCopyWith<$Res> {
  __$UserContactCopyWithImpl(this._self, this._then);

  final _UserContact _self;
  final $Res Function(_UserContact) _then;

/// Create a copy of UserContact
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? nama = null,Object? email = null,Object? noHp = null,Object? role = null,Object? updatedAt = null,}) {
  return _then(_UserContact(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,nama: null == nama ? _self.nama : nama // ignore: cast_nullable_to_non_nullable
as String,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,noHp: null == noHp ? _self.noHp : noHp // ignore: cast_nullable_to_non_nullable
as String,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as String,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$MaintenanceRecord {

 String get id; String get vendorId; String get productId; String get description; int get cost; String get startDate; String? get endDate; String get status; String get createdAt;
/// Create a copy of MaintenanceRecord
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MaintenanceRecordCopyWith<MaintenanceRecord> get copyWith => _$MaintenanceRecordCopyWithImpl<MaintenanceRecord>(this as MaintenanceRecord, _$identity);

  /// Serializes this MaintenanceRecord to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MaintenanceRecord;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MaintenanceRecord&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.vendorId, _this.vendorId) || other.vendorId == _this.vendorId)&&(identical(other.productId, _this.productId) || other.productId == _this.productId)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.cost, _this.cost) || other.cost == _this.cost)&&(identical(other.startDate, _this.startDate) || other.startDate == _this.startDate)&&(identical(other.endDate, _this.endDate) || other.endDate == _this.endDate)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MaintenanceRecord;
  return Object.hash(runtimeType,_this.id,_this.vendorId,_this.productId,_this.description,_this.cost,_this.startDate,_this.endDate,_this.status,_this.createdAt);
}

@override
String toString() {
  final _this = this as MaintenanceRecord;
  return 'MaintenanceRecord(id: ${_this.id}, vendorId: ${_this.vendorId}, productId: ${_this.productId}, description: ${_this.description}, cost: ${_this.cost}, startDate: ${_this.startDate}, endDate: ${_this.endDate}, status: ${_this.status}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $MaintenanceRecordCopyWith<$Res>  {
  factory $MaintenanceRecordCopyWith(MaintenanceRecord value, $Res Function(MaintenanceRecord) _then) = _$MaintenanceRecordCopyWithImpl;
@useResult
$Res call({
 String id, String vendorId, String productId, String description, int cost, String startDate, String? endDate, String status, String createdAt
});




}
/// @nodoc
class _$MaintenanceRecordCopyWithImpl<$Res>
    implements $MaintenanceRecordCopyWith<$Res> {
  _$MaintenanceRecordCopyWithImpl(this._self, this._then);

  final MaintenanceRecord _self;
  final $Res Function(MaintenanceRecord) _then;

/// Create a copy of MaintenanceRecord
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? vendorId = null,Object? productId = null,Object? description = null,Object? cost = null,Object? startDate = null,Object? endDate = freezed,Object? status = null,Object? createdAt = null,}) {
  return _then(MaintenanceRecord(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,vendorId: null == vendorId ? _self.vendorId : vendorId // ignore: cast_nullable_to_non_nullable
as String,productId: null == productId ? _self.productId : productId // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,cost: null == cost ? _self.cost : cost // ignore: cast_nullable_to_non_nullable
as int,startDate: null == startDate ? _self.startDate : startDate // ignore: cast_nullable_to_non_nullable
as String,endDate: freezed == endDate ? _self.endDate : endDate // ignore: cast_nullable_to_non_nullable
as String?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [MaintenanceRecord].
extension MaintenanceRecordPatterns on MaintenanceRecord {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MaintenanceRecord value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MaintenanceRecord() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MaintenanceRecord value)  $default,){
final _that = this;
switch (_that) {
case _MaintenanceRecord():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MaintenanceRecord value)?  $default,){
final _that = this;
switch (_that) {
case _MaintenanceRecord() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String vendorId,  String productId,  String description,  int cost,  String startDate,  String? endDate,  String status,  String createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MaintenanceRecord() when $default != null:
return $default(_that.id,_that.vendorId,_that.productId,_that.description,_that.cost,_that.startDate,_that.endDate,_that.status,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String vendorId,  String productId,  String description,  int cost,  String startDate,  String? endDate,  String status,  String createdAt)  $default,) {final _that = this;
switch (_that) {
case _MaintenanceRecord():
return $default(_that.id,_that.vendorId,_that.productId,_that.description,_that.cost,_that.startDate,_that.endDate,_that.status,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String vendorId,  String productId,  String description,  int cost,  String startDate,  String? endDate,  String status,  String createdAt)?  $default,) {final _that = this;
switch (_that) {
case _MaintenanceRecord() when $default != null:
return $default(_that.id,_that.vendorId,_that.productId,_that.description,_that.cost,_that.startDate,_that.endDate,_that.status,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MaintenanceRecord implements MaintenanceRecord {
  const _MaintenanceRecord({required this.id, required this.vendorId, required this.productId, required this.description, this.cost = 0, required this.startDate, this.endDate, this.status = 'berjalan', required this.createdAt});
  factory _MaintenanceRecord.fromJson(Map<String, dynamic> json) => _$MaintenanceRecordFromJson(json);

@override final  String id;
@override final  String vendorId;
@override final  String productId;
@override final  String description;
@override@JsonKey() final  int cost;
@override final  String startDate;
@override final  String? endDate;
@override@JsonKey() final  String status;
@override final  String createdAt;

/// Create a copy of MaintenanceRecord
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MaintenanceRecordCopyWith<_MaintenanceRecord> get copyWith => __$MaintenanceRecordCopyWithImpl<_MaintenanceRecord>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MaintenanceRecordToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MaintenanceRecord&&(identical(other.id, id) || other.id == id)&&(identical(other.vendorId, vendorId) || other.vendorId == vendorId)&&(identical(other.productId, productId) || other.productId == productId)&&(identical(other.description, description) || other.description == description)&&(identical(other.cost, cost) || other.cost == cost)&&(identical(other.startDate, startDate) || other.startDate == startDate)&&(identical(other.endDate, endDate) || other.endDate == endDate)&&(identical(other.status, status) || other.status == status)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,vendorId,productId,description,cost,startDate,endDate,status,createdAt);
}

@override
String toString() {
    return 'MaintenanceRecord(id: $id, vendorId: $vendorId, productId: $productId, description: $description, cost: $cost, startDate: $startDate, endDate: $endDate, status: $status, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$MaintenanceRecordCopyWith<$Res> implements $MaintenanceRecordCopyWith<$Res> {
  factory _$MaintenanceRecordCopyWith(_MaintenanceRecord value, $Res Function(_MaintenanceRecord) _then) = __$MaintenanceRecordCopyWithImpl;
@override @useResult
$Res call({
 String id, String vendorId, String productId, String description, int cost, String startDate, String? endDate, String status, String createdAt
});




}
/// @nodoc
class __$MaintenanceRecordCopyWithImpl<$Res>
    implements _$MaintenanceRecordCopyWith<$Res> {
  __$MaintenanceRecordCopyWithImpl(this._self, this._then);

  final _MaintenanceRecord _self;
  final $Res Function(_MaintenanceRecord) _then;

/// Create a copy of MaintenanceRecord
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? vendorId = null,Object? productId = null,Object? description = null,Object? cost = null,Object? startDate = null,Object? endDate = freezed,Object? status = null,Object? createdAt = null,}) {
  return _then(_MaintenanceRecord(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,vendorId: null == vendorId ? _self.vendorId : vendorId // ignore: cast_nullable_to_non_nullable
as String,productId: null == productId ? _self.productId : productId // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,cost: null == cost ? _self.cost : cost // ignore: cast_nullable_to_non_nullable
as int,startDate: null == startDate ? _self.startDate : startDate // ignore: cast_nullable_to_non_nullable
as String,endDate: freezed == endDate ? _self.endDate : endDate // ignore: cast_nullable_to_non_nullable
as String?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$Dispute {

 String get id; String get rentalId; String get vendorId; String get renterId; String get reporterId; String get reporterName; String get reporterRole; String get category; String get description; String get status; String? get decision; String? get winner; int get compensation; String get createdAt; String? get resolvedAt;
/// Create a copy of Dispute
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DisputeCopyWith<Dispute> get copyWith => _$DisputeCopyWithImpl<Dispute>(this as Dispute, _$identity);

  /// Serializes this Dispute to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Dispute;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Dispute&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.rentalId, _this.rentalId) || other.rentalId == _this.rentalId)&&(identical(other.vendorId, _this.vendorId) || other.vendorId == _this.vendorId)&&(identical(other.renterId, _this.renterId) || other.renterId == _this.renterId)&&(identical(other.reporterId, _this.reporterId) || other.reporterId == _this.reporterId)&&(identical(other.reporterName, _this.reporterName) || other.reporterName == _this.reporterName)&&(identical(other.reporterRole, _this.reporterRole) || other.reporterRole == _this.reporterRole)&&(identical(other.category, _this.category) || other.category == _this.category)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.decision, _this.decision) || other.decision == _this.decision)&&(identical(other.winner, _this.winner) || other.winner == _this.winner)&&(identical(other.compensation, _this.compensation) || other.compensation == _this.compensation)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.resolvedAt, _this.resolvedAt) || other.resolvedAt == _this.resolvedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Dispute;
  return Object.hash(runtimeType,_this.id,_this.rentalId,_this.vendorId,_this.renterId,_this.reporterId,_this.reporterName,_this.reporterRole,_this.category,_this.description,_this.status,_this.decision,_this.winner,_this.compensation,_this.createdAt,_this.resolvedAt);
}

@override
String toString() {
  final _this = this as Dispute;
  return 'Dispute(id: ${_this.id}, rentalId: ${_this.rentalId}, vendorId: ${_this.vendorId}, renterId: ${_this.renterId}, reporterId: ${_this.reporterId}, reporterName: ${_this.reporterName}, reporterRole: ${_this.reporterRole}, category: ${_this.category}, description: ${_this.description}, status: ${_this.status}, decision: ${_this.decision}, winner: ${_this.winner}, compensation: ${_this.compensation}, createdAt: ${_this.createdAt}, resolvedAt: ${_this.resolvedAt})';
}


}

/// @nodoc
abstract mixin class $DisputeCopyWith<$Res>  {
  factory $DisputeCopyWith(Dispute value, $Res Function(Dispute) _then) = _$DisputeCopyWithImpl;
@useResult
$Res call({
 String id, String rentalId, String vendorId, String renterId, String reporterId, String reporterName, String reporterRole, String category, String description, String status, String? decision, String? winner, int compensation, String createdAt, String? resolvedAt
});




}
/// @nodoc
class _$DisputeCopyWithImpl<$Res>
    implements $DisputeCopyWith<$Res> {
  _$DisputeCopyWithImpl(this._self, this._then);

  final Dispute _self;
  final $Res Function(Dispute) _then;

/// Create a copy of Dispute
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? rentalId = null,Object? vendorId = null,Object? renterId = null,Object? reporterId = null,Object? reporterName = null,Object? reporterRole = null,Object? category = null,Object? description = null,Object? status = null,Object? decision = freezed,Object? winner = freezed,Object? compensation = null,Object? createdAt = null,Object? resolvedAt = freezed,}) {
  return _then(Dispute(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,rentalId: null == rentalId ? _self.rentalId : rentalId // ignore: cast_nullable_to_non_nullable
as String,vendorId: null == vendorId ? _self.vendorId : vendorId // ignore: cast_nullable_to_non_nullable
as String,renterId: null == renterId ? _self.renterId : renterId // ignore: cast_nullable_to_non_nullable
as String,reporterId: null == reporterId ? _self.reporterId : reporterId // ignore: cast_nullable_to_non_nullable
as String,reporterName: null == reporterName ? _self.reporterName : reporterName // ignore: cast_nullable_to_non_nullable
as String,reporterRole: null == reporterRole ? _self.reporterRole : reporterRole // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,decision: freezed == decision ? _self.decision : decision // ignore: cast_nullable_to_non_nullable
as String?,winner: freezed == winner ? _self.winner : winner // ignore: cast_nullable_to_non_nullable
as String?,compensation: null == compensation ? _self.compensation : compensation // ignore: cast_nullable_to_non_nullable
as int,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String,resolvedAt: freezed == resolvedAt ? _self.resolvedAt : resolvedAt // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [Dispute].
extension DisputePatterns on Dispute {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Dispute value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Dispute() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Dispute value)  $default,){
final _that = this;
switch (_that) {
case _Dispute():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Dispute value)?  $default,){
final _that = this;
switch (_that) {
case _Dispute() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String rentalId,  String vendorId,  String renterId,  String reporterId,  String reporterName,  String reporterRole,  String category,  String description,  String status,  String? decision,  String? winner,  int compensation,  String createdAt,  String? resolvedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Dispute() when $default != null:
return $default(_that.id,_that.rentalId,_that.vendorId,_that.renterId,_that.reporterId,_that.reporterName,_that.reporterRole,_that.category,_that.description,_that.status,_that.decision,_that.winner,_that.compensation,_that.createdAt,_that.resolvedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String rentalId,  String vendorId,  String renterId,  String reporterId,  String reporterName,  String reporterRole,  String category,  String description,  String status,  String? decision,  String? winner,  int compensation,  String createdAt,  String? resolvedAt)  $default,) {final _that = this;
switch (_that) {
case _Dispute():
return $default(_that.id,_that.rentalId,_that.vendorId,_that.renterId,_that.reporterId,_that.reporterName,_that.reporterRole,_that.category,_that.description,_that.status,_that.decision,_that.winner,_that.compensation,_that.createdAt,_that.resolvedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String rentalId,  String vendorId,  String renterId,  String reporterId,  String reporterName,  String reporterRole,  String category,  String description,  String status,  String? decision,  String? winner,  int compensation,  String createdAt,  String? resolvedAt)?  $default,) {final _that = this;
switch (_that) {
case _Dispute() when $default != null:
return $default(_that.id,_that.rentalId,_that.vendorId,_that.renterId,_that.reporterId,_that.reporterName,_that.reporterRole,_that.category,_that.description,_that.status,_that.decision,_that.winner,_that.compensation,_that.createdAt,_that.resolvedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Dispute implements Dispute {
  const _Dispute({required this.id, required this.rentalId, required this.vendorId, required this.renterId, required this.reporterId, required this.reporterName, required this.reporterRole, required this.category, required this.description, this.status = 'terbuka', this.decision, this.winner, this.compensation = 0, required this.createdAt, this.resolvedAt});
  factory _Dispute.fromJson(Map<String, dynamic> json) => _$DisputeFromJson(json);

@override final  String id;
@override final  String rentalId;
@override final  String vendorId;
@override final  String renterId;
@override final  String reporterId;
@override final  String reporterName;
@override final  String reporterRole;
@override final  String category;
@override final  String description;
@override@JsonKey() final  String status;
@override final  String? decision;
@override final  String? winner;
@override@JsonKey() final  int compensation;
@override final  String createdAt;
@override final  String? resolvedAt;

/// Create a copy of Dispute
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DisputeCopyWith<_Dispute> get copyWith => __$DisputeCopyWithImpl<_Dispute>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DisputeToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Dispute&&(identical(other.id, id) || other.id == id)&&(identical(other.rentalId, rentalId) || other.rentalId == rentalId)&&(identical(other.vendorId, vendorId) || other.vendorId == vendorId)&&(identical(other.renterId, renterId) || other.renterId == renterId)&&(identical(other.reporterId, reporterId) || other.reporterId == reporterId)&&(identical(other.reporterName, reporterName) || other.reporterName == reporterName)&&(identical(other.reporterRole, reporterRole) || other.reporterRole == reporterRole)&&(identical(other.category, category) || other.category == category)&&(identical(other.description, description) || other.description == description)&&(identical(other.status, status) || other.status == status)&&(identical(other.decision, decision) || other.decision == decision)&&(identical(other.winner, winner) || other.winner == winner)&&(identical(other.compensation, compensation) || other.compensation == compensation)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.resolvedAt, resolvedAt) || other.resolvedAt == resolvedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,rentalId,vendorId,renterId,reporterId,reporterName,reporterRole,category,description,status,decision,winner,compensation,createdAt,resolvedAt);
}

@override
String toString() {
    return 'Dispute(id: $id, rentalId: $rentalId, vendorId: $vendorId, renterId: $renterId, reporterId: $reporterId, reporterName: $reporterName, reporterRole: $reporterRole, category: $category, description: $description, status: $status, decision: $decision, winner: $winner, compensation: $compensation, createdAt: $createdAt, resolvedAt: $resolvedAt)';
}


}

/// @nodoc
abstract mixin class _$DisputeCopyWith<$Res> implements $DisputeCopyWith<$Res> {
  factory _$DisputeCopyWith(_Dispute value, $Res Function(_Dispute) _then) = __$DisputeCopyWithImpl;
@override @useResult
$Res call({
 String id, String rentalId, String vendorId, String renterId, String reporterId, String reporterName, String reporterRole, String category, String description, String status, String? decision, String? winner, int compensation, String createdAt, String? resolvedAt
});




}
/// @nodoc
class __$DisputeCopyWithImpl<$Res>
    implements _$DisputeCopyWith<$Res> {
  __$DisputeCopyWithImpl(this._self, this._then);

  final _Dispute _self;
  final $Res Function(_Dispute) _then;

/// Create a copy of Dispute
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? rentalId = null,Object? vendorId = null,Object? renterId = null,Object? reporterId = null,Object? reporterName = null,Object? reporterRole = null,Object? category = null,Object? description = null,Object? status = null,Object? decision = freezed,Object? winner = freezed,Object? compensation = null,Object? createdAt = null,Object? resolvedAt = freezed,}) {
  return _then(_Dispute(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,rentalId: null == rentalId ? _self.rentalId : rentalId // ignore: cast_nullable_to_non_nullable
as String,vendorId: null == vendorId ? _self.vendorId : vendorId // ignore: cast_nullable_to_non_nullable
as String,renterId: null == renterId ? _self.renterId : renterId // ignore: cast_nullable_to_non_nullable
as String,reporterId: null == reporterId ? _self.reporterId : reporterId // ignore: cast_nullable_to_non_nullable
as String,reporterName: null == reporterName ? _self.reporterName : reporterName // ignore: cast_nullable_to_non_nullable
as String,reporterRole: null == reporterRole ? _self.reporterRole : reporterRole // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,decision: freezed == decision ? _self.decision : decision // ignore: cast_nullable_to_non_nullable
as String?,winner: freezed == winner ? _self.winner : winner // ignore: cast_nullable_to_non_nullable
as String?,compensation: null == compensation ? _self.compensation : compensation // ignore: cast_nullable_to_non_nullable
as int,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String,resolvedAt: freezed == resolvedAt ? _self.resolvedAt : resolvedAt // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$CustomerNote {

 String get vendorId; String get userId; String get note; bool get blacklisted; String get updatedAt;
/// Create a copy of CustomerNote
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CustomerNoteCopyWith<CustomerNote> get copyWith => _$CustomerNoteCopyWithImpl<CustomerNote>(this as CustomerNote, _$identity);

  /// Serializes this CustomerNote to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CustomerNote;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CustomerNote&&(identical(other.vendorId, _this.vendorId) || other.vendorId == _this.vendorId)&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.note, _this.note) || other.note == _this.note)&&(identical(other.blacklisted, _this.blacklisted) || other.blacklisted == _this.blacklisted)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CustomerNote;
  return Object.hash(runtimeType,_this.vendorId,_this.userId,_this.note,_this.blacklisted,_this.updatedAt);
}

@override
String toString() {
  final _this = this as CustomerNote;
  return 'CustomerNote(vendorId: ${_this.vendorId}, userId: ${_this.userId}, note: ${_this.note}, blacklisted: ${_this.blacklisted}, updatedAt: ${_this.updatedAt})';
}


}

/// @nodoc
abstract mixin class $CustomerNoteCopyWith<$Res>  {
  factory $CustomerNoteCopyWith(CustomerNote value, $Res Function(CustomerNote) _then) = _$CustomerNoteCopyWithImpl;
@useResult
$Res call({
 String vendorId, String userId, String note, bool blacklisted, String updatedAt
});




}
/// @nodoc
class _$CustomerNoteCopyWithImpl<$Res>
    implements $CustomerNoteCopyWith<$Res> {
  _$CustomerNoteCopyWithImpl(this._self, this._then);

  final CustomerNote _self;
  final $Res Function(CustomerNote) _then;

/// Create a copy of CustomerNote
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? vendorId = null,Object? userId = null,Object? note = null,Object? blacklisted = null,Object? updatedAt = null,}) {
  return _then(CustomerNote(
vendorId: null == vendorId ? _self.vendorId : vendorId // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,blacklisted: null == blacklisted ? _self.blacklisted : blacklisted // ignore: cast_nullable_to_non_nullable
as bool,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [CustomerNote].
extension CustomerNotePatterns on CustomerNote {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CustomerNote value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CustomerNote() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CustomerNote value)  $default,){
final _that = this;
switch (_that) {
case _CustomerNote():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CustomerNote value)?  $default,){
final _that = this;
switch (_that) {
case _CustomerNote() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String vendorId,  String userId,  String note,  bool blacklisted,  String updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CustomerNote() when $default != null:
return $default(_that.vendorId,_that.userId,_that.note,_that.blacklisted,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String vendorId,  String userId,  String note,  bool blacklisted,  String updatedAt)  $default,) {final _that = this;
switch (_that) {
case _CustomerNote():
return $default(_that.vendorId,_that.userId,_that.note,_that.blacklisted,_that.updatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String vendorId,  String userId,  String note,  bool blacklisted,  String updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _CustomerNote() when $default != null:
return $default(_that.vendorId,_that.userId,_that.note,_that.blacklisted,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CustomerNote implements CustomerNote {
  const _CustomerNote({required this.vendorId, required this.userId, this.note = '', this.blacklisted = false, required this.updatedAt});
  factory _CustomerNote.fromJson(Map<String, dynamic> json) => _$CustomerNoteFromJson(json);

@override final  String vendorId;
@override final  String userId;
@override@JsonKey() final  String note;
@override@JsonKey() final  bool blacklisted;
@override final  String updatedAt;

/// Create a copy of CustomerNote
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CustomerNoteCopyWith<_CustomerNote> get copyWith => __$CustomerNoteCopyWithImpl<_CustomerNote>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CustomerNoteToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CustomerNote&&(identical(other.vendorId, vendorId) || other.vendorId == vendorId)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.note, note) || other.note == note)&&(identical(other.blacklisted, blacklisted) || other.blacklisted == blacklisted)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,vendorId,userId,note,blacklisted,updatedAt);
}

@override
String toString() {
    return 'CustomerNote(vendorId: $vendorId, userId: $userId, note: $note, blacklisted: $blacklisted, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$CustomerNoteCopyWith<$Res> implements $CustomerNoteCopyWith<$Res> {
  factory _$CustomerNoteCopyWith(_CustomerNote value, $Res Function(_CustomerNote) _then) = __$CustomerNoteCopyWithImpl;
@override @useResult
$Res call({
 String vendorId, String userId, String note, bool blacklisted, String updatedAt
});




}
/// @nodoc
class __$CustomerNoteCopyWithImpl<$Res>
    implements _$CustomerNoteCopyWith<$Res> {
  __$CustomerNoteCopyWithImpl(this._self, this._then);

  final _CustomerNote _self;
  final $Res Function(_CustomerNote) _then;

/// Create a copy of CustomerNote
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? vendorId = null,Object? userId = null,Object? note = null,Object? blacklisted = null,Object? updatedAt = null,}) {
  return _then(_CustomerNote(
vendorId: null == vendorId ? _self.vendorId : vendorId // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,blacklisted: null == blacklisted ? _self.blacklisted : blacklisted // ignore: cast_nullable_to_non_nullable
as bool,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$ModerationFlag {

 String get targetId; String get type; String get reason; String get createdAt;
/// Create a copy of ModerationFlag
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ModerationFlagCopyWith<ModerationFlag> get copyWith => _$ModerationFlagCopyWithImpl<ModerationFlag>(this as ModerationFlag, _$identity);

  /// Serializes this ModerationFlag to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ModerationFlag;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ModerationFlag&&(identical(other.targetId, _this.targetId) || other.targetId == _this.targetId)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.reason, _this.reason) || other.reason == _this.reason)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ModerationFlag;
  return Object.hash(runtimeType,_this.targetId,_this.type,_this.reason,_this.createdAt);
}

@override
String toString() {
  final _this = this as ModerationFlag;
  return 'ModerationFlag(targetId: ${_this.targetId}, type: ${_this.type}, reason: ${_this.reason}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $ModerationFlagCopyWith<$Res>  {
  factory $ModerationFlagCopyWith(ModerationFlag value, $Res Function(ModerationFlag) _then) = _$ModerationFlagCopyWithImpl;
@useResult
$Res call({
 String targetId, String type, String reason, String createdAt
});




}
/// @nodoc
class _$ModerationFlagCopyWithImpl<$Res>
    implements $ModerationFlagCopyWith<$Res> {
  _$ModerationFlagCopyWithImpl(this._self, this._then);

  final ModerationFlag _self;
  final $Res Function(ModerationFlag) _then;

/// Create a copy of ModerationFlag
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? targetId = null,Object? type = null,Object? reason = null,Object? createdAt = null,}) {
  return _then(ModerationFlag(
targetId: null == targetId ? _self.targetId : targetId // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [ModerationFlag].
extension ModerationFlagPatterns on ModerationFlag {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ModerationFlag value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ModerationFlag() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ModerationFlag value)  $default,){
final _that = this;
switch (_that) {
case _ModerationFlag():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ModerationFlag value)?  $default,){
final _that = this;
switch (_that) {
case _ModerationFlag() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String targetId,  String type,  String reason,  String createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ModerationFlag() when $default != null:
return $default(_that.targetId,_that.type,_that.reason,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String targetId,  String type,  String reason,  String createdAt)  $default,) {final _that = this;
switch (_that) {
case _ModerationFlag():
return $default(_that.targetId,_that.type,_that.reason,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String targetId,  String type,  String reason,  String createdAt)?  $default,) {final _that = this;
switch (_that) {
case _ModerationFlag() when $default != null:
return $default(_that.targetId,_that.type,_that.reason,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ModerationFlag implements ModerationFlag {
  const _ModerationFlag({required this.targetId, required this.type, required this.reason, required this.createdAt});
  factory _ModerationFlag.fromJson(Map<String, dynamic> json) => _$ModerationFlagFromJson(json);

@override final  String targetId;
@override final  String type;
@override final  String reason;
@override final  String createdAt;

/// Create a copy of ModerationFlag
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ModerationFlagCopyWith<_ModerationFlag> get copyWith => __$ModerationFlagCopyWithImpl<_ModerationFlag>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ModerationFlagToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ModerationFlag&&(identical(other.targetId, targetId) || other.targetId == targetId)&&(identical(other.type, type) || other.type == type)&&(identical(other.reason, reason) || other.reason == reason)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,targetId,type,reason,createdAt);
}

@override
String toString() {
    return 'ModerationFlag(targetId: $targetId, type: $type, reason: $reason, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$ModerationFlagCopyWith<$Res> implements $ModerationFlagCopyWith<$Res> {
  factory _$ModerationFlagCopyWith(_ModerationFlag value, $Res Function(_ModerationFlag) _then) = __$ModerationFlagCopyWithImpl;
@override @useResult
$Res call({
 String targetId, String type, String reason, String createdAt
});




}
/// @nodoc
class __$ModerationFlagCopyWithImpl<$Res>
    implements _$ModerationFlagCopyWith<$Res> {
  __$ModerationFlagCopyWithImpl(this._self, this._then);

  final _ModerationFlag _self;
  final $Res Function(_ModerationFlag) _then;

/// Create a copy of ModerationFlag
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? targetId = null,Object? type = null,Object? reason = null,Object? createdAt = null,}) {
  return _then(_ModerationFlag(
targetId: null == targetId ? _self.targetId : targetId // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$CategoryOverride {

 int get categoryId; bool get rentable; String? get vendorId; String? get label; String get updatedAt;
/// Create a copy of CategoryOverride
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CategoryOverrideCopyWith<CategoryOverride> get copyWith => _$CategoryOverrideCopyWithImpl<CategoryOverride>(this as CategoryOverride, _$identity);

  /// Serializes this CategoryOverride to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CategoryOverride;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CategoryOverride&&(identical(other.categoryId, _this.categoryId) || other.categoryId == _this.categoryId)&&(identical(other.rentable, _this.rentable) || other.rentable == _this.rentable)&&(identical(other.vendorId, _this.vendorId) || other.vendorId == _this.vendorId)&&(identical(other.label, _this.label) || other.label == _this.label)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CategoryOverride;
  return Object.hash(runtimeType,_this.categoryId,_this.rentable,_this.vendorId,_this.label,_this.updatedAt);
}

@override
String toString() {
  final _this = this as CategoryOverride;
  return 'CategoryOverride(categoryId: ${_this.categoryId}, rentable: ${_this.rentable}, vendorId: ${_this.vendorId}, label: ${_this.label}, updatedAt: ${_this.updatedAt})';
}


}

/// @nodoc
abstract mixin class $CategoryOverrideCopyWith<$Res>  {
  factory $CategoryOverrideCopyWith(CategoryOverride value, $Res Function(CategoryOverride) _then) = _$CategoryOverrideCopyWithImpl;
@useResult
$Res call({
 int categoryId, bool rentable, String? vendorId, String? label, String updatedAt
});




}
/// @nodoc
class _$CategoryOverrideCopyWithImpl<$Res>
    implements $CategoryOverrideCopyWith<$Res> {
  _$CategoryOverrideCopyWithImpl(this._self, this._then);

  final CategoryOverride _self;
  final $Res Function(CategoryOverride) _then;

/// Create a copy of CategoryOverride
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? categoryId = null,Object? rentable = null,Object? vendorId = freezed,Object? label = freezed,Object? updatedAt = null,}) {
  return _then(CategoryOverride(
categoryId: null == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as int,rentable: null == rentable ? _self.rentable : rentable // ignore: cast_nullable_to_non_nullable
as bool,vendorId: freezed == vendorId ? _self.vendorId : vendorId // ignore: cast_nullable_to_non_nullable
as String?,label: freezed == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String?,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [CategoryOverride].
extension CategoryOverridePatterns on CategoryOverride {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CategoryOverride value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CategoryOverride() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CategoryOverride value)  $default,){
final _that = this;
switch (_that) {
case _CategoryOverride():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CategoryOverride value)?  $default,){
final _that = this;
switch (_that) {
case _CategoryOverride() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int categoryId,  bool rentable,  String? vendorId,  String? label,  String updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CategoryOverride() when $default != null:
return $default(_that.categoryId,_that.rentable,_that.vendorId,_that.label,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int categoryId,  bool rentable,  String? vendorId,  String? label,  String updatedAt)  $default,) {final _that = this;
switch (_that) {
case _CategoryOverride():
return $default(_that.categoryId,_that.rentable,_that.vendorId,_that.label,_that.updatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int categoryId,  bool rentable,  String? vendorId,  String? label,  String updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _CategoryOverride() when $default != null:
return $default(_that.categoryId,_that.rentable,_that.vendorId,_that.label,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CategoryOverride implements CategoryOverride {
  const _CategoryOverride({required this.categoryId, required this.rentable, this.vendorId, this.label, required this.updatedAt});
  factory _CategoryOverride.fromJson(Map<String, dynamic> json) => _$CategoryOverrideFromJson(json);

@override final  int categoryId;
@override final  bool rentable;
@override final  String? vendorId;
@override final  String? label;
@override final  String updatedAt;

/// Create a copy of CategoryOverride
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CategoryOverrideCopyWith<_CategoryOverride> get copyWith => __$CategoryOverrideCopyWithImpl<_CategoryOverride>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CategoryOverrideToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CategoryOverride&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.rentable, rentable) || other.rentable == rentable)&&(identical(other.vendorId, vendorId) || other.vendorId == vendorId)&&(identical(other.label, label) || other.label == label)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,categoryId,rentable,vendorId,label,updatedAt);
}

@override
String toString() {
    return 'CategoryOverride(categoryId: $categoryId, rentable: $rentable, vendorId: $vendorId, label: $label, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$CategoryOverrideCopyWith<$Res> implements $CategoryOverrideCopyWith<$Res> {
  factory _$CategoryOverrideCopyWith(_CategoryOverride value, $Res Function(_CategoryOverride) _then) = __$CategoryOverrideCopyWithImpl;
@override @useResult
$Res call({
 int categoryId, bool rentable, String? vendorId, String? label, String updatedAt
});




}
/// @nodoc
class __$CategoryOverrideCopyWithImpl<$Res>
    implements _$CategoryOverrideCopyWith<$Res> {
  __$CategoryOverrideCopyWithImpl(this._self, this._then);

  final _CategoryOverride _self;
  final $Res Function(_CategoryOverride) _then;

/// Create a copy of CategoryOverride
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? categoryId = null,Object? rentable = null,Object? vendorId = freezed,Object? label = freezed,Object? updatedAt = null,}) {
  return _then(_CategoryOverride(
categoryId: null == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as int,rentable: null == rentable ? _self.rentable : rentable // ignore: cast_nullable_to_non_nullable
as bool,vendorId: freezed == vendorId ? _self.vendorId : vendorId // ignore: cast_nullable_to_non_nullable
as String?,label: freezed == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String?,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$ReviewReply {

 String get reviewId; String get vendorId; String get text; String get createdAt;
/// Create a copy of ReviewReply
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReviewReplyCopyWith<ReviewReply> get copyWith => _$ReviewReplyCopyWithImpl<ReviewReply>(this as ReviewReply, _$identity);

  /// Serializes this ReviewReply to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ReviewReply;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReviewReply&&(identical(other.reviewId, _this.reviewId) || other.reviewId == _this.reviewId)&&(identical(other.vendorId, _this.vendorId) || other.vendorId == _this.vendorId)&&(identical(other.text, _this.text) || other.text == _this.text)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ReviewReply;
  return Object.hash(runtimeType,_this.reviewId,_this.vendorId,_this.text,_this.createdAt);
}

@override
String toString() {
  final _this = this as ReviewReply;
  return 'ReviewReply(reviewId: ${_this.reviewId}, vendorId: ${_this.vendorId}, text: ${_this.text}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $ReviewReplyCopyWith<$Res>  {
  factory $ReviewReplyCopyWith(ReviewReply value, $Res Function(ReviewReply) _then) = _$ReviewReplyCopyWithImpl;
@useResult
$Res call({
 String reviewId, String vendorId, String text, String createdAt
});




}
/// @nodoc
class _$ReviewReplyCopyWithImpl<$Res>
    implements $ReviewReplyCopyWith<$Res> {
  _$ReviewReplyCopyWithImpl(this._self, this._then);

  final ReviewReply _self;
  final $Res Function(ReviewReply) _then;

/// Create a copy of ReviewReply
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? reviewId = null,Object? vendorId = null,Object? text = null,Object? createdAt = null,}) {
  return _then(ReviewReply(
reviewId: null == reviewId ? _self.reviewId : reviewId // ignore: cast_nullable_to_non_nullable
as String,vendorId: null == vendorId ? _self.vendorId : vendorId // ignore: cast_nullable_to_non_nullable
as String,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [ReviewReply].
extension ReviewReplyPatterns on ReviewReply {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ReviewReply value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ReviewReply() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ReviewReply value)  $default,){
final _that = this;
switch (_that) {
case _ReviewReply():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ReviewReply value)?  $default,){
final _that = this;
switch (_that) {
case _ReviewReply() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String reviewId,  String vendorId,  String text,  String createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ReviewReply() when $default != null:
return $default(_that.reviewId,_that.vendorId,_that.text,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String reviewId,  String vendorId,  String text,  String createdAt)  $default,) {final _that = this;
switch (_that) {
case _ReviewReply():
return $default(_that.reviewId,_that.vendorId,_that.text,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String reviewId,  String vendorId,  String text,  String createdAt)?  $default,) {final _that = this;
switch (_that) {
case _ReviewReply() when $default != null:
return $default(_that.reviewId,_that.vendorId,_that.text,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ReviewReply implements ReviewReply {
  const _ReviewReply({required this.reviewId, required this.vendorId, required this.text, required this.createdAt});
  factory _ReviewReply.fromJson(Map<String, dynamic> json) => _$ReviewReplyFromJson(json);

@override final  String reviewId;
@override final  String vendorId;
@override final  String text;
@override final  String createdAt;

/// Create a copy of ReviewReply
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReviewReplyCopyWith<_ReviewReply> get copyWith => __$ReviewReplyCopyWithImpl<_ReviewReply>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ReviewReplyToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReviewReply&&(identical(other.reviewId, reviewId) || other.reviewId == reviewId)&&(identical(other.vendorId, vendorId) || other.vendorId == vendorId)&&(identical(other.text, text) || other.text == text)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,reviewId,vendorId,text,createdAt);
}

@override
String toString() {
    return 'ReviewReply(reviewId: $reviewId, vendorId: $vendorId, text: $text, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$ReviewReplyCopyWith<$Res> implements $ReviewReplyCopyWith<$Res> {
  factory _$ReviewReplyCopyWith(_ReviewReply value, $Res Function(_ReviewReply) _then) = __$ReviewReplyCopyWithImpl;
@override @useResult
$Res call({
 String reviewId, String vendorId, String text, String createdAt
});




}
/// @nodoc
class __$ReviewReplyCopyWithImpl<$Res>
    implements _$ReviewReplyCopyWith<$Res> {
  __$ReviewReplyCopyWithImpl(this._self, this._then);

  final _ReviewReply _self;
  final $Res Function(_ReviewReply) _then;

/// Create a copy of ReviewReply
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? reviewId = null,Object? vendorId = null,Object? text = null,Object? createdAt = null,}) {
  return _then(_ReviewReply(
reviewId: null == reviewId ? _self.reviewId : reviewId // ignore: cast_nullable_to_non_nullable
as String,vendorId: null == vendorId ? _self.vendorId : vendorId // ignore: cast_nullable_to_non_nullable
as String,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
