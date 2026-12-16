// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'api_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$LoginData {

 MolaUser get user; String get token; String get tokenType;
/// Create a copy of LoginData
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LoginDataCopyWith<LoginData> get copyWith => _$LoginDataCopyWithImpl<LoginData>(this as LoginData, _$identity);

  /// Serializes this LoginData to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as LoginData;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LoginData&&(identical(other.user, _this.user) || other.user == _this.user)&&(identical(other.token, _this.token) || other.token == _this.token)&&(identical(other.tokenType, _this.tokenType) || other.tokenType == _this.tokenType));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as LoginData;
  return Object.hash(runtimeType,_this.user,_this.token,_this.tokenType);
}

@override
String toString() {
  final _this = this as LoginData;
  return 'LoginData(user: ${_this.user}, token: ${_this.token}, tokenType: ${_this.tokenType})';
}


}

/// @nodoc
abstract mixin class $LoginDataCopyWith<$Res>  {
  factory $LoginDataCopyWith(LoginData value, $Res Function(LoginData) _then) = _$LoginDataCopyWithImpl;
@useResult
$Res call({
 MolaUser user, String token, String tokenType
});


$MolaUserCopyWith<$Res> get user;

}
/// @nodoc
class _$LoginDataCopyWithImpl<$Res>
    implements $LoginDataCopyWith<$Res> {
  _$LoginDataCopyWithImpl(this._self, this._then);

  final LoginData _self;
  final $Res Function(LoginData) _then;

/// Create a copy of LoginData
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? user = null,Object? token = null,Object? tokenType = null,}) {
  return _then(LoginData(
user: null == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as MolaUser,token: null == token ? _self.token : token // ignore: cast_nullable_to_non_nullable
as String,tokenType: null == tokenType ? _self.tokenType : tokenType // ignore: cast_nullable_to_non_nullable
as String,
  ));
}
/// Create a copy of LoginData
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MolaUserCopyWith<$Res> get user {
  
  return $MolaUserCopyWith<$Res>(_self.user, (value) {
    return _then(_self.copyWith(user: value));
  });
}
}


/// Adds pattern-matching-related methods to [LoginData].
extension LoginDataPatterns on LoginData {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LoginData value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LoginData() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LoginData value)  $default,){
final _that = this;
switch (_that) {
case _LoginData():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LoginData value)?  $default,){
final _that = this;
switch (_that) {
case _LoginData() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( MolaUser user,  String token,  String tokenType)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LoginData() when $default != null:
return $default(_that.user,_that.token,_that.tokenType);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( MolaUser user,  String token,  String tokenType)  $default,) {final _that = this;
switch (_that) {
case _LoginData():
return $default(_that.user,_that.token,_that.tokenType);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( MolaUser user,  String token,  String tokenType)?  $default,) {final _that = this;
switch (_that) {
case _LoginData() when $default != null:
return $default(_that.user,_that.token,_that.tokenType);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _LoginData implements LoginData {
  const _LoginData({required this.user, required this.token, this.tokenType = 'Bearer'});
  factory _LoginData.fromJson(Map<String, dynamic> json) => _$LoginDataFromJson(json);

@override final  MolaUser user;
@override final  String token;
@override@JsonKey() final  String tokenType;

/// Create a copy of LoginData
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LoginDataCopyWith<_LoginData> get copyWith => __$LoginDataCopyWithImpl<_LoginData>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$LoginDataToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LoginData&&(identical(other.user, user) || other.user == user)&&(identical(other.token, token) || other.token == token)&&(identical(other.tokenType, tokenType) || other.tokenType == tokenType));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,user,token,tokenType);
}

@override
String toString() {
    return 'LoginData(user: $user, token: $token, tokenType: $tokenType)';
}


}

/// @nodoc
abstract mixin class _$LoginDataCopyWith<$Res> implements $LoginDataCopyWith<$Res> {
  factory _$LoginDataCopyWith(_LoginData value, $Res Function(_LoginData) _then) = __$LoginDataCopyWithImpl;
@override @useResult
$Res call({
 MolaUser user, String token, String tokenType
});


@override $MolaUserCopyWith<$Res> get user;

}
/// @nodoc
class __$LoginDataCopyWithImpl<$Res>
    implements _$LoginDataCopyWith<$Res> {
  __$LoginDataCopyWithImpl(this._self, this._then);

  final _LoginData _self;
  final $Res Function(_LoginData) _then;

/// Create a copy of LoginData
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? user = null,Object? token = null,Object? tokenType = null,}) {
  return _then(_LoginData(
user: null == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as MolaUser,token: null == token ? _self.token : token // ignore: cast_nullable_to_non_nullable
as String,tokenType: null == tokenType ? _self.tokenType : tokenType // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

/// Create a copy of LoginData
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MolaUserCopyWith<$Res> get user {
  
  return $MolaUserCopyWith<$Res>(_self.user, (value) {
    return _then(_self.copyWith(user: value));
  });
}
}


/// @nodoc
mixin _$MolaUser {

 int get id; String get name; String get email; String? get phone; String get role;
/// Create a copy of MolaUser
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MolaUserCopyWith<MolaUser> get copyWith => _$MolaUserCopyWithImpl<MolaUser>(this as MolaUser, _$identity);

  /// Serializes this MolaUser to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MolaUser;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MolaUser&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.email, _this.email) || other.email == _this.email)&&(identical(other.phone, _this.phone) || other.phone == _this.phone)&&(identical(other.role, _this.role) || other.role == _this.role));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MolaUser;
  return Object.hash(runtimeType,_this.id,_this.name,_this.email,_this.phone,_this.role);
}

@override
String toString() {
  final _this = this as MolaUser;
  return 'MolaUser(id: ${_this.id}, name: ${_this.name}, email: ${_this.email}, phone: ${_this.phone}, role: ${_this.role})';
}


}

/// @nodoc
abstract mixin class $MolaUserCopyWith<$Res>  {
  factory $MolaUserCopyWith(MolaUser value, $Res Function(MolaUser) _then) = _$MolaUserCopyWithImpl;
@useResult
$Res call({
 int id, String name, String email, String? phone, String role
});




}
/// @nodoc
class _$MolaUserCopyWithImpl<$Res>
    implements $MolaUserCopyWith<$Res> {
  _$MolaUserCopyWithImpl(this._self, this._then);

  final MolaUser _self;
  final $Res Function(MolaUser) _then;

/// Create a copy of MolaUser
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? email = null,Object? phone = freezed,Object? role = null,}) {
  return _then(MolaUser(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [MolaUser].
extension MolaUserPatterns on MolaUser {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MolaUser value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MolaUser() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MolaUser value)  $default,){
final _that = this;
switch (_that) {
case _MolaUser():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MolaUser value)?  $default,){
final _that = this;
switch (_that) {
case _MolaUser() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String name,  String email,  String? phone,  String role)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MolaUser() when $default != null:
return $default(_that.id,_that.name,_that.email,_that.phone,_that.role);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String name,  String email,  String? phone,  String role)  $default,) {final _that = this;
switch (_that) {
case _MolaUser():
return $default(_that.id,_that.name,_that.email,_that.phone,_that.role);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String name,  String email,  String? phone,  String role)?  $default,) {final _that = this;
switch (_that) {
case _MolaUser() when $default != null:
return $default(_that.id,_that.name,_that.email,_that.phone,_that.role);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _MolaUser implements MolaUser {
  const _MolaUser({required this.id, required this.name, required this.email, this.phone, this.role = 'customer'});
  factory _MolaUser.fromJson(Map<String, dynamic> json) => _$MolaUserFromJson(json);

@override final  int id;
@override final  String name;
@override final  String email;
@override final  String? phone;
@override@JsonKey() final  String role;

/// Create a copy of MolaUser
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MolaUserCopyWith<_MolaUser> get copyWith => __$MolaUserCopyWithImpl<_MolaUser>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MolaUserToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MolaUser&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.email, email) || other.email == email)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.role, role) || other.role == role));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,email,phone,role);
}

@override
String toString() {
    return 'MolaUser(id: $id, name: $name, email: $email, phone: $phone, role: $role)';
}


}

/// @nodoc
abstract mixin class _$MolaUserCopyWith<$Res> implements $MolaUserCopyWith<$Res> {
  factory _$MolaUserCopyWith(_MolaUser value, $Res Function(_MolaUser) _then) = __$MolaUserCopyWithImpl;
@override @useResult
$Res call({
 int id, String name, String email, String? phone, String role
});




}
/// @nodoc
class __$MolaUserCopyWithImpl<$Res>
    implements _$MolaUserCopyWith<$Res> {
  __$MolaUserCopyWithImpl(this._self, this._then);

  final _MolaUser _self;
  final $Res Function(_MolaUser) _then;

/// Create a copy of MolaUser
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? email = null,Object? phone = freezed,Object? role = null,}) {
  return _then(_MolaUser(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$MolaProfile {

 String? get fullName; String? get gender; String? get birthDate; String? get avatar; String? get address; String? get city; String? get province; String? get postalCode;
/// Create a copy of MolaProfile
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MolaProfileCopyWith<MolaProfile> get copyWith => _$MolaProfileCopyWithImpl<MolaProfile>(this as MolaProfile, _$identity);

  /// Serializes this MolaProfile to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MolaProfile;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MolaProfile&&(identical(other.fullName, _this.fullName) || other.fullName == _this.fullName)&&(identical(other.gender, _this.gender) || other.gender == _this.gender)&&(identical(other.birthDate, _this.birthDate) || other.birthDate == _this.birthDate)&&(identical(other.avatar, _this.avatar) || other.avatar == _this.avatar)&&(identical(other.address, _this.address) || other.address == _this.address)&&(identical(other.city, _this.city) || other.city == _this.city)&&(identical(other.province, _this.province) || other.province == _this.province)&&(identical(other.postalCode, _this.postalCode) || other.postalCode == _this.postalCode));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MolaProfile;
  return Object.hash(runtimeType,_this.fullName,_this.gender,_this.birthDate,_this.avatar,_this.address,_this.city,_this.province,_this.postalCode);
}

@override
String toString() {
  final _this = this as MolaProfile;
  return 'MolaProfile(fullName: ${_this.fullName}, gender: ${_this.gender}, birthDate: ${_this.birthDate}, avatar: ${_this.avatar}, address: ${_this.address}, city: ${_this.city}, province: ${_this.province}, postalCode: ${_this.postalCode})';
}


}

/// @nodoc
abstract mixin class $MolaProfileCopyWith<$Res>  {
  factory $MolaProfileCopyWith(MolaProfile value, $Res Function(MolaProfile) _then) = _$MolaProfileCopyWithImpl;
@useResult
$Res call({
 String? fullName, String? gender, String? birthDate, String? avatar, String? address, String? city, String? province, String? postalCode
});




}
/// @nodoc
class _$MolaProfileCopyWithImpl<$Res>
    implements $MolaProfileCopyWith<$Res> {
  _$MolaProfileCopyWithImpl(this._self, this._then);

  final MolaProfile _self;
  final $Res Function(MolaProfile) _then;

/// Create a copy of MolaProfile
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? fullName = freezed,Object? gender = freezed,Object? birthDate = freezed,Object? avatar = freezed,Object? address = freezed,Object? city = freezed,Object? province = freezed,Object? postalCode = freezed,}) {
  return _then(MolaProfile(
fullName: freezed == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String?,gender: freezed == gender ? _self.gender : gender // ignore: cast_nullable_to_non_nullable
as String?,birthDate: freezed == birthDate ? _self.birthDate : birthDate // ignore: cast_nullable_to_non_nullable
as String?,avatar: freezed == avatar ? _self.avatar : avatar // ignore: cast_nullable_to_non_nullable
as String?,address: freezed == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String?,city: freezed == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String?,province: freezed == province ? _self.province : province // ignore: cast_nullable_to_non_nullable
as String?,postalCode: freezed == postalCode ? _self.postalCode : postalCode // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [MolaProfile].
extension MolaProfilePatterns on MolaProfile {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MolaProfile value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MolaProfile() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MolaProfile value)  $default,){
final _that = this;
switch (_that) {
case _MolaProfile():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MolaProfile value)?  $default,){
final _that = this;
switch (_that) {
case _MolaProfile() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? fullName,  String? gender,  String? birthDate,  String? avatar,  String? address,  String? city,  String? province,  String? postalCode)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MolaProfile() when $default != null:
return $default(_that.fullName,_that.gender,_that.birthDate,_that.avatar,_that.address,_that.city,_that.province,_that.postalCode);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? fullName,  String? gender,  String? birthDate,  String? avatar,  String? address,  String? city,  String? province,  String? postalCode)  $default,) {final _that = this;
switch (_that) {
case _MolaProfile():
return $default(_that.fullName,_that.gender,_that.birthDate,_that.avatar,_that.address,_that.city,_that.province,_that.postalCode);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? fullName,  String? gender,  String? birthDate,  String? avatar,  String? address,  String? city,  String? province,  String? postalCode)?  $default,) {final _that = this;
switch (_that) {
case _MolaProfile() when $default != null:
return $default(_that.fullName,_that.gender,_that.birthDate,_that.avatar,_that.address,_that.city,_that.province,_that.postalCode);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _MolaProfile implements MolaProfile {
  const _MolaProfile({this.fullName, this.gender, this.birthDate, this.avatar, this.address, this.city, this.province, this.postalCode});
  factory _MolaProfile.fromJson(Map<String, dynamic> json) => _$MolaProfileFromJson(json);

@override final  String? fullName;
@override final  String? gender;
@override final  String? birthDate;
@override final  String? avatar;
@override final  String? address;
@override final  String? city;
@override final  String? province;
@override final  String? postalCode;

/// Create a copy of MolaProfile
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MolaProfileCopyWith<_MolaProfile> get copyWith => __$MolaProfileCopyWithImpl<_MolaProfile>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MolaProfileToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MolaProfile&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.gender, gender) || other.gender == gender)&&(identical(other.birthDate, birthDate) || other.birthDate == birthDate)&&(identical(other.avatar, avatar) || other.avatar == avatar)&&(identical(other.address, address) || other.address == address)&&(identical(other.city, city) || other.city == city)&&(identical(other.province, province) || other.province == province)&&(identical(other.postalCode, postalCode) || other.postalCode == postalCode));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,fullName,gender,birthDate,avatar,address,city,province,postalCode);
}

@override
String toString() {
    return 'MolaProfile(fullName: $fullName, gender: $gender, birthDate: $birthDate, avatar: $avatar, address: $address, city: $city, province: $province, postalCode: $postalCode)';
}


}

/// @nodoc
abstract mixin class _$MolaProfileCopyWith<$Res> implements $MolaProfileCopyWith<$Res> {
  factory _$MolaProfileCopyWith(_MolaProfile value, $Res Function(_MolaProfile) _then) = __$MolaProfileCopyWithImpl;
@override @useResult
$Res call({
 String? fullName, String? gender, String? birthDate, String? avatar, String? address, String? city, String? province, String? postalCode
});




}
/// @nodoc
class __$MolaProfileCopyWithImpl<$Res>
    implements _$MolaProfileCopyWith<$Res> {
  __$MolaProfileCopyWithImpl(this._self, this._then);

  final _MolaProfile _self;
  final $Res Function(_MolaProfile) _then;

/// Create a copy of MolaProfile
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? fullName = freezed,Object? gender = freezed,Object? birthDate = freezed,Object? avatar = freezed,Object? address = freezed,Object? city = freezed,Object? province = freezed,Object? postalCode = freezed,}) {
  return _then(_MolaProfile(
fullName: freezed == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String?,gender: freezed == gender ? _self.gender : gender // ignore: cast_nullable_to_non_nullable
as String?,birthDate: freezed == birthDate ? _self.birthDate : birthDate // ignore: cast_nullable_to_non_nullable
as String?,avatar: freezed == avatar ? _self.avatar : avatar // ignore: cast_nullable_to_non_nullable
as String?,address: freezed == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String?,city: freezed == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String?,province: freezed == province ? _self.province : province // ignore: cast_nullable_to_non_nullable
as String?,postalCode: freezed == postalCode ? _self.postalCode : postalCode // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$ProfileData {

 MolaUser get user; MolaProfile? get profile;
/// Create a copy of ProfileData
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProfileDataCopyWith<ProfileData> get copyWith => _$ProfileDataCopyWithImpl<ProfileData>(this as ProfileData, _$identity);

  /// Serializes this ProfileData to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ProfileData;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProfileData&&(identical(other.user, _this.user) || other.user == _this.user)&&(identical(other.profile, _this.profile) || other.profile == _this.profile));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ProfileData;
  return Object.hash(runtimeType,_this.user,_this.profile);
}

@override
String toString() {
  final _this = this as ProfileData;
  return 'ProfileData(user: ${_this.user}, profile: ${_this.profile})';
}


}

/// @nodoc
abstract mixin class $ProfileDataCopyWith<$Res>  {
  factory $ProfileDataCopyWith(ProfileData value, $Res Function(ProfileData) _then) = _$ProfileDataCopyWithImpl;
@useResult
$Res call({
 MolaUser user, MolaProfile? profile
});


$MolaUserCopyWith<$Res> get user;$MolaProfileCopyWith<$Res>? get profile;

}
/// @nodoc
class _$ProfileDataCopyWithImpl<$Res>
    implements $ProfileDataCopyWith<$Res> {
  _$ProfileDataCopyWithImpl(this._self, this._then);

  final ProfileData _self;
  final $Res Function(ProfileData) _then;

/// Create a copy of ProfileData
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? user = null,Object? profile = freezed,}) {
  return _then(ProfileData(
user: null == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as MolaUser,profile: freezed == profile ? _self.profile : profile // ignore: cast_nullable_to_non_nullable
as MolaProfile?,
  ));
}
/// Create a copy of ProfileData
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MolaUserCopyWith<$Res> get user {
  
  return $MolaUserCopyWith<$Res>(_self.user, (value) {
    return _then(_self.copyWith(user: value));
  });
}/// Create a copy of ProfileData
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MolaProfileCopyWith<$Res>? get profile {
    if (_self.profile == null) {
    return null;
  }

  return $MolaProfileCopyWith<$Res>(_self.profile!, (value) {
    return _then(_self.copyWith(profile: value));
  });
}
}


/// Adds pattern-matching-related methods to [ProfileData].
extension ProfileDataPatterns on ProfileData {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProfileData value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProfileData() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProfileData value)  $default,){
final _that = this;
switch (_that) {
case _ProfileData():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProfileData value)?  $default,){
final _that = this;
switch (_that) {
case _ProfileData() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( MolaUser user,  MolaProfile? profile)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProfileData() when $default != null:
return $default(_that.user,_that.profile);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( MolaUser user,  MolaProfile? profile)  $default,) {final _that = this;
switch (_that) {
case _ProfileData():
return $default(_that.user,_that.profile);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( MolaUser user,  MolaProfile? profile)?  $default,) {final _that = this;
switch (_that) {
case _ProfileData() when $default != null:
return $default(_that.user,_that.profile);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _ProfileData implements ProfileData {
  const _ProfileData({required this.user, this.profile});
  factory _ProfileData.fromJson(Map<String, dynamic> json) => _$ProfileDataFromJson(json);

@override final  MolaUser user;
@override final  MolaProfile? profile;

/// Create a copy of ProfileData
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProfileDataCopyWith<_ProfileData> get copyWith => __$ProfileDataCopyWithImpl<_ProfileData>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ProfileDataToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProfileData&&(identical(other.user, user) || other.user == user)&&(identical(other.profile, profile) || other.profile == profile));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,user,profile);
}

@override
String toString() {
    return 'ProfileData(user: $user, profile: $profile)';
}


}

/// @nodoc
abstract mixin class _$ProfileDataCopyWith<$Res> implements $ProfileDataCopyWith<$Res> {
  factory _$ProfileDataCopyWith(_ProfileData value, $Res Function(_ProfileData) _then) = __$ProfileDataCopyWithImpl;
@override @useResult
$Res call({
 MolaUser user, MolaProfile? profile
});


@override $MolaUserCopyWith<$Res> get user;@override $MolaProfileCopyWith<$Res>? get profile;

}
/// @nodoc
class __$ProfileDataCopyWithImpl<$Res>
    implements _$ProfileDataCopyWith<$Res> {
  __$ProfileDataCopyWithImpl(this._self, this._then);

  final _ProfileData _self;
  final $Res Function(_ProfileData) _then;

/// Create a copy of ProfileData
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? user = null,Object? profile = freezed,}) {
  return _then(_ProfileData(
user: null == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as MolaUser,profile: freezed == profile ? _self.profile : profile // ignore: cast_nullable_to_non_nullable
as MolaProfile?,
  ));
}

/// Create a copy of ProfileData
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MolaUserCopyWith<$Res> get user {
  
  return $MolaUserCopyWith<$Res>(_self.user, (value) {
    return _then(_self.copyWith(user: value));
  });
}/// Create a copy of ProfileData
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MolaProfileCopyWith<$Res>? get profile {
    if (_self.profile == null) {
    return null;
  }

  return $MolaProfileCopyWith<$Res>(_self.profile!, (value) {
    return _then(_self.copyWith(profile: value));
  });
}
}


/// @nodoc
mixin _$UpdateProfileRequest {

 String? get name; String? get phone; String? get fullName; String? get gender; String? get birthDate; String? get address; String? get city; String? get province; String? get postalCode;
/// Create a copy of UpdateProfileRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UpdateProfileRequestCopyWith<UpdateProfileRequest> get copyWith => _$UpdateProfileRequestCopyWithImpl<UpdateProfileRequest>(this as UpdateProfileRequest, _$identity);

  /// Serializes this UpdateProfileRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as UpdateProfileRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UpdateProfileRequest&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.phone, _this.phone) || other.phone == _this.phone)&&(identical(other.fullName, _this.fullName) || other.fullName == _this.fullName)&&(identical(other.gender, _this.gender) || other.gender == _this.gender)&&(identical(other.birthDate, _this.birthDate) || other.birthDate == _this.birthDate)&&(identical(other.address, _this.address) || other.address == _this.address)&&(identical(other.city, _this.city) || other.city == _this.city)&&(identical(other.province, _this.province) || other.province == _this.province)&&(identical(other.postalCode, _this.postalCode) || other.postalCode == _this.postalCode));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as UpdateProfileRequest;
  return Object.hash(runtimeType,_this.name,_this.phone,_this.fullName,_this.gender,_this.birthDate,_this.address,_this.city,_this.province,_this.postalCode);
}

@override
String toString() {
  final _this = this as UpdateProfileRequest;
  return 'UpdateProfileRequest(name: ${_this.name}, phone: ${_this.phone}, fullName: ${_this.fullName}, gender: ${_this.gender}, birthDate: ${_this.birthDate}, address: ${_this.address}, city: ${_this.city}, province: ${_this.province}, postalCode: ${_this.postalCode})';
}


}

/// @nodoc
abstract mixin class $UpdateProfileRequestCopyWith<$Res>  {
  factory $UpdateProfileRequestCopyWith(UpdateProfileRequest value, $Res Function(UpdateProfileRequest) _then) = _$UpdateProfileRequestCopyWithImpl;
@useResult
$Res call({
 String? name, String? phone, String? fullName, String? gender, String? birthDate, String? address, String? city, String? province, String? postalCode
});




}
/// @nodoc
class _$UpdateProfileRequestCopyWithImpl<$Res>
    implements $UpdateProfileRequestCopyWith<$Res> {
  _$UpdateProfileRequestCopyWithImpl(this._self, this._then);

  final UpdateProfileRequest _self;
  final $Res Function(UpdateProfileRequest) _then;

/// Create a copy of UpdateProfileRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = freezed,Object? phone = freezed,Object? fullName = freezed,Object? gender = freezed,Object? birthDate = freezed,Object? address = freezed,Object? city = freezed,Object? province = freezed,Object? postalCode = freezed,}) {
  return _then(UpdateProfileRequest(
name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,fullName: freezed == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String?,gender: freezed == gender ? _self.gender : gender // ignore: cast_nullable_to_non_nullable
as String?,birthDate: freezed == birthDate ? _self.birthDate : birthDate // ignore: cast_nullable_to_non_nullable
as String?,address: freezed == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String?,city: freezed == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String?,province: freezed == province ? _self.province : province // ignore: cast_nullable_to_non_nullable
as String?,postalCode: freezed == postalCode ? _self.postalCode : postalCode // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [UpdateProfileRequest].
extension UpdateProfileRequestPatterns on UpdateProfileRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UpdateProfileRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UpdateProfileRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UpdateProfileRequest value)  $default,){
final _that = this;
switch (_that) {
case _UpdateProfileRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UpdateProfileRequest value)?  $default,){
final _that = this;
switch (_that) {
case _UpdateProfileRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? name,  String? phone,  String? fullName,  String? gender,  String? birthDate,  String? address,  String? city,  String? province,  String? postalCode)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UpdateProfileRequest() when $default != null:
return $default(_that.name,_that.phone,_that.fullName,_that.gender,_that.birthDate,_that.address,_that.city,_that.province,_that.postalCode);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? name,  String? phone,  String? fullName,  String? gender,  String? birthDate,  String? address,  String? city,  String? province,  String? postalCode)  $default,) {final _that = this;
switch (_that) {
case _UpdateProfileRequest():
return $default(_that.name,_that.phone,_that.fullName,_that.gender,_that.birthDate,_that.address,_that.city,_that.province,_that.postalCode);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? name,  String? phone,  String? fullName,  String? gender,  String? birthDate,  String? address,  String? city,  String? province,  String? postalCode)?  $default,) {final _that = this;
switch (_that) {
case _UpdateProfileRequest() when $default != null:
return $default(_that.name,_that.phone,_that.fullName,_that.gender,_that.birthDate,_that.address,_that.city,_that.province,_that.postalCode);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake, includeIfNull: false)
class _UpdateProfileRequest implements UpdateProfileRequest {
  const _UpdateProfileRequest({this.name, this.phone, this.fullName, this.gender, this.birthDate, this.address, this.city, this.province, this.postalCode});
  factory _UpdateProfileRequest.fromJson(Map<String, dynamic> json) => _$UpdateProfileRequestFromJson(json);

@override final  String? name;
@override final  String? phone;
@override final  String? fullName;
@override final  String? gender;
@override final  String? birthDate;
@override final  String? address;
@override final  String? city;
@override final  String? province;
@override final  String? postalCode;

/// Create a copy of UpdateProfileRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UpdateProfileRequestCopyWith<_UpdateProfileRequest> get copyWith => __$UpdateProfileRequestCopyWithImpl<_UpdateProfileRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UpdateProfileRequestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _UpdateProfileRequest&&(identical(other.name, name) || other.name == name)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.gender, gender) || other.gender == gender)&&(identical(other.birthDate, birthDate) || other.birthDate == birthDate)&&(identical(other.address, address) || other.address == address)&&(identical(other.city, city) || other.city == city)&&(identical(other.province, province) || other.province == province)&&(identical(other.postalCode, postalCode) || other.postalCode == postalCode));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,name,phone,fullName,gender,birthDate,address,city,province,postalCode);
}

@override
String toString() {
    return 'UpdateProfileRequest(name: $name, phone: $phone, fullName: $fullName, gender: $gender, birthDate: $birthDate, address: $address, city: $city, province: $province, postalCode: $postalCode)';
}


}

/// @nodoc
abstract mixin class _$UpdateProfileRequestCopyWith<$Res> implements $UpdateProfileRequestCopyWith<$Res> {
  factory _$UpdateProfileRequestCopyWith(_UpdateProfileRequest value, $Res Function(_UpdateProfileRequest) _then) = __$UpdateProfileRequestCopyWithImpl;
@override @useResult
$Res call({
 String? name, String? phone, String? fullName, String? gender, String? birthDate, String? address, String? city, String? province, String? postalCode
});




}
/// @nodoc
class __$UpdateProfileRequestCopyWithImpl<$Res>
    implements _$UpdateProfileRequestCopyWith<$Res> {
  __$UpdateProfileRequestCopyWithImpl(this._self, this._then);

  final _UpdateProfileRequest _self;
  final $Res Function(_UpdateProfileRequest) _then;

/// Create a copy of UpdateProfileRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = freezed,Object? phone = freezed,Object? fullName = freezed,Object? gender = freezed,Object? birthDate = freezed,Object? address = freezed,Object? city = freezed,Object? province = freezed,Object? postalCode = freezed,}) {
  return _then(_UpdateProfileRequest(
name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,fullName: freezed == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String?,gender: freezed == gender ? _self.gender : gender // ignore: cast_nullable_to_non_nullable
as String?,birthDate: freezed == birthDate ? _self.birthDate : birthDate // ignore: cast_nullable_to_non_nullable
as String?,address: freezed == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String?,city: freezed == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String?,province: freezed == province ? _self.province : province // ignore: cast_nullable_to_non_nullable
as String?,postalCode: freezed == postalCode ? _self.postalCode : postalCode // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$MolaCategory {

 int get id; String get name; String get slug; String? get description; String? get image; bool get isActive; int get productsCount; String? get createdAt; String? get updatedAt;
/// Create a copy of MolaCategory
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MolaCategoryCopyWith<MolaCategory> get copyWith => _$MolaCategoryCopyWithImpl<MolaCategory>(this as MolaCategory, _$identity);

  /// Serializes this MolaCategory to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MolaCategory;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MolaCategory&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.slug, _this.slug) || other.slug == _this.slug)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.image, _this.image) || other.image == _this.image)&&(identical(other.isActive, _this.isActive) || other.isActive == _this.isActive)&&(identical(other.productsCount, _this.productsCount) || other.productsCount == _this.productsCount)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MolaCategory;
  return Object.hash(runtimeType,_this.id,_this.name,_this.slug,_this.description,_this.image,_this.isActive,_this.productsCount,_this.createdAt,_this.updatedAt);
}

@override
String toString() {
  final _this = this as MolaCategory;
  return 'MolaCategory(id: ${_this.id}, name: ${_this.name}, slug: ${_this.slug}, description: ${_this.description}, image: ${_this.image}, isActive: ${_this.isActive}, productsCount: ${_this.productsCount}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt})';
}


}

/// @nodoc
abstract mixin class $MolaCategoryCopyWith<$Res>  {
  factory $MolaCategoryCopyWith(MolaCategory value, $Res Function(MolaCategory) _then) = _$MolaCategoryCopyWithImpl;
@useResult
$Res call({
 int id, String name, String slug, String? description, String? image, bool isActive, int productsCount, String? createdAt, String? updatedAt
});




}
/// @nodoc
class _$MolaCategoryCopyWithImpl<$Res>
    implements $MolaCategoryCopyWith<$Res> {
  _$MolaCategoryCopyWithImpl(this._self, this._then);

  final MolaCategory _self;
  final $Res Function(MolaCategory) _then;

/// Create a copy of MolaCategory
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? slug = null,Object? description = freezed,Object? image = freezed,Object? isActive = null,Object? productsCount = null,Object? createdAt = freezed,Object? updatedAt = freezed,}) {
  return _then(MolaCategory(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,image: freezed == image ? _self.image : image // ignore: cast_nullable_to_non_nullable
as String?,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,productsCount: null == productsCount ? _self.productsCount : productsCount // ignore: cast_nullable_to_non_nullable
as int,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [MolaCategory].
extension MolaCategoryPatterns on MolaCategory {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MolaCategory value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MolaCategory() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MolaCategory value)  $default,){
final _that = this;
switch (_that) {
case _MolaCategory():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MolaCategory value)?  $default,){
final _that = this;
switch (_that) {
case _MolaCategory() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String name,  String slug,  String? description,  String? image,  bool isActive,  int productsCount,  String? createdAt,  String? updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MolaCategory() when $default != null:
return $default(_that.id,_that.name,_that.slug,_that.description,_that.image,_that.isActive,_that.productsCount,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String name,  String slug,  String? description,  String? image,  bool isActive,  int productsCount,  String? createdAt,  String? updatedAt)  $default,) {final _that = this;
switch (_that) {
case _MolaCategory():
return $default(_that.id,_that.name,_that.slug,_that.description,_that.image,_that.isActive,_that.productsCount,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String name,  String slug,  String? description,  String? image,  bool isActive,  int productsCount,  String? createdAt,  String? updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _MolaCategory() when $default != null:
return $default(_that.id,_that.name,_that.slug,_that.description,_that.image,_that.isActive,_that.productsCount,_that.createdAt,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _MolaCategory implements MolaCategory {
  const _MolaCategory({required this.id, required this.name, required this.slug, this.description, this.image, this.isActive = true, this.productsCount = 0, this.createdAt, this.updatedAt});
  factory _MolaCategory.fromJson(Map<String, dynamic> json) => _$MolaCategoryFromJson(json);

@override final  int id;
@override final  String name;
@override final  String slug;
@override final  String? description;
@override final  String? image;
@override@JsonKey() final  bool isActive;
@override@JsonKey() final  int productsCount;
@override final  String? createdAt;
@override final  String? updatedAt;

/// Create a copy of MolaCategory
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MolaCategoryCopyWith<_MolaCategory> get copyWith => __$MolaCategoryCopyWithImpl<_MolaCategory>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MolaCategoryToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MolaCategory&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.description, description) || other.description == description)&&(identical(other.image, image) || other.image == image)&&(identical(other.isActive, isActive) || other.isActive == isActive)&&(identical(other.productsCount, productsCount) || other.productsCount == productsCount)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,slug,description,image,isActive,productsCount,createdAt,updatedAt);
}

@override
String toString() {
    return 'MolaCategory(id: $id, name: $name, slug: $slug, description: $description, image: $image, isActive: $isActive, productsCount: $productsCount, createdAt: $createdAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$MolaCategoryCopyWith<$Res> implements $MolaCategoryCopyWith<$Res> {
  factory _$MolaCategoryCopyWith(_MolaCategory value, $Res Function(_MolaCategory) _then) = __$MolaCategoryCopyWithImpl;
@override @useResult
$Res call({
 int id, String name, String slug, String? description, String? image, bool isActive, int productsCount, String? createdAt, String? updatedAt
});




}
/// @nodoc
class __$MolaCategoryCopyWithImpl<$Res>
    implements _$MolaCategoryCopyWith<$Res> {
  __$MolaCategoryCopyWithImpl(this._self, this._then);

  final _MolaCategory _self;
  final $Res Function(_MolaCategory) _then;

/// Create a copy of MolaCategory
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? slug = null,Object? description = freezed,Object? image = freezed,Object? isActive = null,Object? productsCount = null,Object? createdAt = freezed,Object? updatedAt = freezed,}) {
  return _then(_MolaCategory(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,image: freezed == image ? _self.image : image // ignore: cast_nullable_to_non_nullable
as String?,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,productsCount: null == productsCount ? _self.productsCount : productsCount // ignore: cast_nullable_to_non_nullable
as int,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$MolaProduct {

 int get id;@JsonKey(readValue: _readCategoryId, fromJson: _toInt) int get categoryId; String get name; String get slug; String get sku; String get description;@JsonKey(fromJson: _toInt) int get price;@JsonKey(fromJson: _toInt) int get stock;@JsonKey(fromJson: _toDouble) double get weight; bool get isActive;@JsonKey(readValue: _readImageUrl) String? get image; String? get createdAt; String? get updatedAt; MolaCategory? get category;
/// Create a copy of MolaProduct
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MolaProductCopyWith<MolaProduct> get copyWith => _$MolaProductCopyWithImpl<MolaProduct>(this as MolaProduct, _$identity);

  /// Serializes this MolaProduct to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MolaProduct;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MolaProduct&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.categoryId, _this.categoryId) || other.categoryId == _this.categoryId)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.slug, _this.slug) || other.slug == _this.slug)&&(identical(other.sku, _this.sku) || other.sku == _this.sku)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.price, _this.price) || other.price == _this.price)&&(identical(other.stock, _this.stock) || other.stock == _this.stock)&&(identical(other.weight, _this.weight) || other.weight == _this.weight)&&(identical(other.isActive, _this.isActive) || other.isActive == _this.isActive)&&(identical(other.image, _this.image) || other.image == _this.image)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.category, _this.category) || other.category == _this.category));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MolaProduct;
  return Object.hash(runtimeType,_this.id,_this.categoryId,_this.name,_this.slug,_this.sku,_this.description,_this.price,_this.stock,_this.weight,_this.isActive,_this.image,_this.createdAt,_this.updatedAt,_this.category);
}

@override
String toString() {
  final _this = this as MolaProduct;
  return 'MolaProduct(id: ${_this.id}, categoryId: ${_this.categoryId}, name: ${_this.name}, slug: ${_this.slug}, sku: ${_this.sku}, description: ${_this.description}, price: ${_this.price}, stock: ${_this.stock}, weight: ${_this.weight}, isActive: ${_this.isActive}, image: ${_this.image}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt}, category: ${_this.category})';
}


}

/// @nodoc
abstract mixin class $MolaProductCopyWith<$Res>  {
  factory $MolaProductCopyWith(MolaProduct value, $Res Function(MolaProduct) _then) = _$MolaProductCopyWithImpl;
@useResult
$Res call({
 int id,@JsonKey(readValue: _readCategoryId, fromJson: _toInt) int categoryId, String name, String slug, String sku, String description,@JsonKey(fromJson: _toInt) int price,@JsonKey(fromJson: _toInt) int stock,@JsonKey(fromJson: _toDouble) double weight, bool isActive,@JsonKey(readValue: _readImageUrl) String? image, String? createdAt, String? updatedAt, MolaCategory? category
});


$MolaCategoryCopyWith<$Res>? get category;

}
/// @nodoc
class _$MolaProductCopyWithImpl<$Res>
    implements $MolaProductCopyWith<$Res> {
  _$MolaProductCopyWithImpl(this._self, this._then);

  final MolaProduct _self;
  final $Res Function(MolaProduct) _then;

/// Create a copy of MolaProduct
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? categoryId = null,Object? name = null,Object? slug = null,Object? sku = null,Object? description = null,Object? price = null,Object? stock = null,Object? weight = null,Object? isActive = null,Object? image = freezed,Object? createdAt = freezed,Object? updatedAt = freezed,Object? category = freezed,}) {
  return _then(MolaProduct(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,categoryId: null == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,sku: null == sku ? _self.sku : sku // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as int,stock: null == stock ? _self.stock : stock // ignore: cast_nullable_to_non_nullable
as int,weight: null == weight ? _self.weight : weight // ignore: cast_nullable_to_non_nullable
as double,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,image: freezed == image ? _self.image : image // ignore: cast_nullable_to_non_nullable
as String?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as String?,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as MolaCategory?,
  ));
}
/// Create a copy of MolaProduct
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MolaCategoryCopyWith<$Res>? get category {
    if (_self.category == null) {
    return null;
  }

  return $MolaCategoryCopyWith<$Res>(_self.category!, (value) {
    return _then(_self.copyWith(category: value));
  });
}
}


/// Adds pattern-matching-related methods to [MolaProduct].
extension MolaProductPatterns on MolaProduct {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MolaProduct value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MolaProduct() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MolaProduct value)  $default,){
final _that = this;
switch (_that) {
case _MolaProduct():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MolaProduct value)?  $default,){
final _that = this;
switch (_that) {
case _MolaProduct() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id, @JsonKey(readValue: _readCategoryId, fromJson: _toInt)  int categoryId,  String name,  String slug,  String sku,  String description, @JsonKey(fromJson: _toInt)  int price, @JsonKey(fromJson: _toInt)  int stock, @JsonKey(fromJson: _toDouble)  double weight,  bool isActive, @JsonKey(readValue: _readImageUrl)  String? image,  String? createdAt,  String? updatedAt,  MolaCategory? category)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MolaProduct() when $default != null:
return $default(_that.id,_that.categoryId,_that.name,_that.slug,_that.sku,_that.description,_that.price,_that.stock,_that.weight,_that.isActive,_that.image,_that.createdAt,_that.updatedAt,_that.category);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id, @JsonKey(readValue: _readCategoryId, fromJson: _toInt)  int categoryId,  String name,  String slug,  String sku,  String description, @JsonKey(fromJson: _toInt)  int price, @JsonKey(fromJson: _toInt)  int stock, @JsonKey(fromJson: _toDouble)  double weight,  bool isActive, @JsonKey(readValue: _readImageUrl)  String? image,  String? createdAt,  String? updatedAt,  MolaCategory? category)  $default,) {final _that = this;
switch (_that) {
case _MolaProduct():
return $default(_that.id,_that.categoryId,_that.name,_that.slug,_that.sku,_that.description,_that.price,_that.stock,_that.weight,_that.isActive,_that.image,_that.createdAt,_that.updatedAt,_that.category);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id, @JsonKey(readValue: _readCategoryId, fromJson: _toInt)  int categoryId,  String name,  String slug,  String sku,  String description, @JsonKey(fromJson: _toInt)  int price, @JsonKey(fromJson: _toInt)  int stock, @JsonKey(fromJson: _toDouble)  double weight,  bool isActive, @JsonKey(readValue: _readImageUrl)  String? image,  String? createdAt,  String? updatedAt,  MolaCategory? category)?  $default,) {final _that = this;
switch (_that) {
case _MolaProduct() when $default != null:
return $default(_that.id,_that.categoryId,_that.name,_that.slug,_that.sku,_that.description,_that.price,_that.stock,_that.weight,_that.isActive,_that.image,_that.createdAt,_that.updatedAt,_that.category);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _MolaProduct implements MolaProduct {
  const _MolaProduct({required this.id, @JsonKey(readValue: _readCategoryId, fromJson: _toInt) required this.categoryId, required this.name, required this.slug, this.sku = '', this.description = '', @JsonKey(fromJson: _toInt) required this.price, @JsonKey(fromJson: _toInt) required this.stock, @JsonKey(fromJson: _toDouble) this.weight = 0, this.isActive = true, @JsonKey(readValue: _readImageUrl) this.image, this.createdAt, this.updatedAt, this.category});
  factory _MolaProduct.fromJson(Map<String, dynamic> json) => _$MolaProductFromJson(json);

@override final  int id;
@override@JsonKey(readValue: _readCategoryId, fromJson: _toInt) final  int categoryId;
@override final  String name;
@override final  String slug;
@override@JsonKey() final  String sku;
@override@JsonKey() final  String description;
@override@JsonKey(fromJson: _toInt) final  int price;
@override@JsonKey(fromJson: _toInt) final  int stock;
@override@JsonKey(fromJson: _toDouble) final  double weight;
@override@JsonKey() final  bool isActive;
@override@JsonKey(readValue: _readImageUrl) final  String? image;
@override final  String? createdAt;
@override final  String? updatedAt;
@override final  MolaCategory? category;

/// Create a copy of MolaProduct
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MolaProductCopyWith<_MolaProduct> get copyWith => __$MolaProductCopyWithImpl<_MolaProduct>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MolaProductToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MolaProduct&&(identical(other.id, id) || other.id == id)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.name, name) || other.name == name)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.sku, sku) || other.sku == sku)&&(identical(other.description, description) || other.description == description)&&(identical(other.price, price) || other.price == price)&&(identical(other.stock, stock) || other.stock == stock)&&(identical(other.weight, weight) || other.weight == weight)&&(identical(other.isActive, isActive) || other.isActive == isActive)&&(identical(other.image, image) || other.image == image)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.category, category) || other.category == category));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,categoryId,name,slug,sku,description,price,stock,weight,isActive,image,createdAt,updatedAt,category);
}

@override
String toString() {
    return 'MolaProduct(id: $id, categoryId: $categoryId, name: $name, slug: $slug, sku: $sku, description: $description, price: $price, stock: $stock, weight: $weight, isActive: $isActive, image: $image, createdAt: $createdAt, updatedAt: $updatedAt, category: $category)';
}


}

/// @nodoc
abstract mixin class _$MolaProductCopyWith<$Res> implements $MolaProductCopyWith<$Res> {
  factory _$MolaProductCopyWith(_MolaProduct value, $Res Function(_MolaProduct) _then) = __$MolaProductCopyWithImpl;
@override @useResult
$Res call({
 int id,@JsonKey(readValue: _readCategoryId, fromJson: _toInt) int categoryId, String name, String slug, String sku, String description,@JsonKey(fromJson: _toInt) int price,@JsonKey(fromJson: _toInt) int stock,@JsonKey(fromJson: _toDouble) double weight, bool isActive,@JsonKey(readValue: _readImageUrl) String? image, String? createdAt, String? updatedAt, MolaCategory? category
});


@override $MolaCategoryCopyWith<$Res>? get category;

}
/// @nodoc
class __$MolaProductCopyWithImpl<$Res>
    implements _$MolaProductCopyWith<$Res> {
  __$MolaProductCopyWithImpl(this._self, this._then);

  final _MolaProduct _self;
  final $Res Function(_MolaProduct) _then;

/// Create a copy of MolaProduct
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? categoryId = null,Object? name = null,Object? slug = null,Object? sku = null,Object? description = null,Object? price = null,Object? stock = null,Object? weight = null,Object? isActive = null,Object? image = freezed,Object? createdAt = freezed,Object? updatedAt = freezed,Object? category = freezed,}) {
  return _then(_MolaProduct(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,categoryId: null == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,sku: null == sku ? _self.sku : sku // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as int,stock: null == stock ? _self.stock : stock // ignore: cast_nullable_to_non_nullable
as int,weight: null == weight ? _self.weight : weight // ignore: cast_nullable_to_non_nullable
as double,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,image: freezed == image ? _self.image : image // ignore: cast_nullable_to_non_nullable
as String?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as String?,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as MolaCategory?,
  ));
}

/// Create a copy of MolaProduct
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MolaCategoryCopyWith<$Res>? get category {
    if (_self.category == null) {
    return null;
  }

  return $MolaCategoryCopyWith<$Res>(_self.category!, (value) {
    return _then(_self.copyWith(category: value));
  });
}
}


/// @nodoc
mixin _$ProductListData {

 List<MolaProduct> get products; Pagination get pagination;
/// Create a copy of ProductListData
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProductListDataCopyWith<ProductListData> get copyWith => _$ProductListDataCopyWithImpl<ProductListData>(this as ProductListData, _$identity);

  /// Serializes this ProductListData to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ProductListData;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProductListData&&const DeepCollectionEquality().equals(other.products, _this.products)&&(identical(other.pagination, _this.pagination) || other.pagination == _this.pagination));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ProductListData;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.products),_this.pagination);
}

@override
String toString() {
  final _this = this as ProductListData;
  return 'ProductListData(products: ${_this.products}, pagination: ${_this.pagination})';
}


}

/// @nodoc
abstract mixin class $ProductListDataCopyWith<$Res>  {
  factory $ProductListDataCopyWith(ProductListData value, $Res Function(ProductListData) _then) = _$ProductListDataCopyWithImpl;
@useResult
$Res call({
 List<MolaProduct> products, Pagination pagination
});


$PaginationCopyWith<$Res> get pagination;

}
/// @nodoc
class _$ProductListDataCopyWithImpl<$Res>
    implements $ProductListDataCopyWith<$Res> {
  _$ProductListDataCopyWithImpl(this._self, this._then);

  final ProductListData _self;
  final $Res Function(ProductListData) _then;

/// Create a copy of ProductListData
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? products = null,Object? pagination = null,}) {
  return _then(ProductListData(
products: null == products ? _self.products : products // ignore: cast_nullable_to_non_nullable
as List<MolaProduct>,pagination: null == pagination ? _self.pagination : pagination // ignore: cast_nullable_to_non_nullable
as Pagination,
  ));
}
/// Create a copy of ProductListData
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PaginationCopyWith<$Res> get pagination {
  
  return $PaginationCopyWith<$Res>(_self.pagination, (value) {
    return _then(_self.copyWith(pagination: value));
  });
}
}


/// Adds pattern-matching-related methods to [ProductListData].
extension ProductListDataPatterns on ProductListData {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProductListData value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProductListData() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProductListData value)  $default,){
final _that = this;
switch (_that) {
case _ProductListData():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProductListData value)?  $default,){
final _that = this;
switch (_that) {
case _ProductListData() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<MolaProduct> products,  Pagination pagination)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProductListData() when $default != null:
return $default(_that.products,_that.pagination);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<MolaProduct> products,  Pagination pagination)  $default,) {final _that = this;
switch (_that) {
case _ProductListData():
return $default(_that.products,_that.pagination);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<MolaProduct> products,  Pagination pagination)?  $default,) {final _that = this;
switch (_that) {
case _ProductListData() when $default != null:
return $default(_that.products,_that.pagination);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _ProductListData implements ProductListData {
  const _ProductListData({required  List<MolaProduct> products, required this.pagination}): _products = products;
  factory _ProductListData.fromJson(Map<String, dynamic> json) => _$ProductListDataFromJson(json);

 final  List<MolaProduct> _products;
@override List<MolaProduct> get products {
  if (_products is EqualUnmodifiableListView) return _products;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_products);
}

@override final  Pagination pagination;

/// Create a copy of ProductListData
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProductListDataCopyWith<_ProductListData> get copyWith => __$ProductListDataCopyWithImpl<_ProductListData>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ProductListDataToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProductListData&&const DeepCollectionEquality().equals(other.products, _products)&&(identical(other.pagination, pagination) || other.pagination == pagination));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_products),pagination);
}

@override
String toString() {
    return 'ProductListData(products: $products, pagination: $pagination)';
}


}

/// @nodoc
abstract mixin class _$ProductListDataCopyWith<$Res> implements $ProductListDataCopyWith<$Res> {
  factory _$ProductListDataCopyWith(_ProductListData value, $Res Function(_ProductListData) _then) = __$ProductListDataCopyWithImpl;
@override @useResult
$Res call({
 List<MolaProduct> products, Pagination pagination
});


@override $PaginationCopyWith<$Res> get pagination;

}
/// @nodoc
class __$ProductListDataCopyWithImpl<$Res>
    implements _$ProductListDataCopyWith<$Res> {
  __$ProductListDataCopyWithImpl(this._self, this._then);

  final _ProductListData _self;
  final $Res Function(_ProductListData) _then;

/// Create a copy of ProductListData
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? products = null,Object? pagination = null,}) {
  return _then(_ProductListData(
products: null == products ? _self._products : products // ignore: cast_nullable_to_non_nullable
as List<MolaProduct>,pagination: null == pagination ? _self.pagination : pagination // ignore: cast_nullable_to_non_nullable
as Pagination,
  ));
}

/// Create a copy of ProductListData
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PaginationCopyWith<$Res> get pagination {
  
  return $PaginationCopyWith<$Res>(_self.pagination, (value) {
    return _then(_self.copyWith(pagination: value));
  });
}
}


/// @nodoc
mixin _$Pagination {

 int get currentPage; int get perPage; int get total; int? get lastPage; String? get nextPageUrl; String? get prevPageUrl; int? get from; int? get to;
/// Create a copy of Pagination
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PaginationCopyWith<Pagination> get copyWith => _$PaginationCopyWithImpl<Pagination>(this as Pagination, _$identity);

  /// Serializes this Pagination to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Pagination;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Pagination&&(identical(other.currentPage, _this.currentPage) || other.currentPage == _this.currentPage)&&(identical(other.perPage, _this.perPage) || other.perPage == _this.perPage)&&(identical(other.total, _this.total) || other.total == _this.total)&&(identical(other.lastPage, _this.lastPage) || other.lastPage == _this.lastPage)&&(identical(other.nextPageUrl, _this.nextPageUrl) || other.nextPageUrl == _this.nextPageUrl)&&(identical(other.prevPageUrl, _this.prevPageUrl) || other.prevPageUrl == _this.prevPageUrl)&&(identical(other.from, _this.from) || other.from == _this.from)&&(identical(other.to, _this.to) || other.to == _this.to));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Pagination;
  return Object.hash(runtimeType,_this.currentPage,_this.perPage,_this.total,_this.lastPage,_this.nextPageUrl,_this.prevPageUrl,_this.from,_this.to);
}

@override
String toString() {
  final _this = this as Pagination;
  return 'Pagination(currentPage: ${_this.currentPage}, perPage: ${_this.perPage}, total: ${_this.total}, lastPage: ${_this.lastPage}, nextPageUrl: ${_this.nextPageUrl}, prevPageUrl: ${_this.prevPageUrl}, from: ${_this.from}, to: ${_this.to})';
}


}

/// @nodoc
abstract mixin class $PaginationCopyWith<$Res>  {
  factory $PaginationCopyWith(Pagination value, $Res Function(Pagination) _then) = _$PaginationCopyWithImpl;
@useResult
$Res call({
 int currentPage, int perPage, int total, int? lastPage, String? nextPageUrl, String? prevPageUrl, int? from, int? to
});




}
/// @nodoc
class _$PaginationCopyWithImpl<$Res>
    implements $PaginationCopyWith<$Res> {
  _$PaginationCopyWithImpl(this._self, this._then);

  final Pagination _self;
  final $Res Function(Pagination) _then;

/// Create a copy of Pagination
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? currentPage = null,Object? perPage = null,Object? total = null,Object? lastPage = freezed,Object? nextPageUrl = freezed,Object? prevPageUrl = freezed,Object? from = freezed,Object? to = freezed,}) {
  return _then(Pagination(
currentPage: null == currentPage ? _self.currentPage : currentPage // ignore: cast_nullable_to_non_nullable
as int,perPage: null == perPage ? _self.perPage : perPage // ignore: cast_nullable_to_non_nullable
as int,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,lastPage: freezed == lastPage ? _self.lastPage : lastPage // ignore: cast_nullable_to_non_nullable
as int?,nextPageUrl: freezed == nextPageUrl ? _self.nextPageUrl : nextPageUrl // ignore: cast_nullable_to_non_nullable
as String?,prevPageUrl: freezed == prevPageUrl ? _self.prevPageUrl : prevPageUrl // ignore: cast_nullable_to_non_nullable
as String?,from: freezed == from ? _self.from : from // ignore: cast_nullable_to_non_nullable
as int?,to: freezed == to ? _self.to : to // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [Pagination].
extension PaginationPatterns on Pagination {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Pagination value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Pagination() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Pagination value)  $default,){
final _that = this;
switch (_that) {
case _Pagination():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Pagination value)?  $default,){
final _that = this;
switch (_that) {
case _Pagination() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int currentPage,  int perPage,  int total,  int? lastPage,  String? nextPageUrl,  String? prevPageUrl,  int? from,  int? to)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Pagination() when $default != null:
return $default(_that.currentPage,_that.perPage,_that.total,_that.lastPage,_that.nextPageUrl,_that.prevPageUrl,_that.from,_that.to);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int currentPage,  int perPage,  int total,  int? lastPage,  String? nextPageUrl,  String? prevPageUrl,  int? from,  int? to)  $default,) {final _that = this;
switch (_that) {
case _Pagination():
return $default(_that.currentPage,_that.perPage,_that.total,_that.lastPage,_that.nextPageUrl,_that.prevPageUrl,_that.from,_that.to);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int currentPage,  int perPage,  int total,  int? lastPage,  String? nextPageUrl,  String? prevPageUrl,  int? from,  int? to)?  $default,) {final _that = this;
switch (_that) {
case _Pagination() when $default != null:
return $default(_that.currentPage,_that.perPage,_that.total,_that.lastPage,_that.nextPageUrl,_that.prevPageUrl,_that.from,_that.to);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _Pagination implements Pagination {
  const _Pagination({required this.currentPage, required this.perPage, required this.total, this.lastPage, this.nextPageUrl, this.prevPageUrl, this.from, this.to});
  factory _Pagination.fromJson(Map<String, dynamic> json) => _$PaginationFromJson(json);

@override final  int currentPage;
@override final  int perPage;
@override final  int total;
@override final  int? lastPage;
@override final  String? nextPageUrl;
@override final  String? prevPageUrl;
@override final  int? from;
@override final  int? to;

/// Create a copy of Pagination
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PaginationCopyWith<_Pagination> get copyWith => __$PaginationCopyWithImpl<_Pagination>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PaginationToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Pagination&&(identical(other.currentPage, currentPage) || other.currentPage == currentPage)&&(identical(other.perPage, perPage) || other.perPage == perPage)&&(identical(other.total, total) || other.total == total)&&(identical(other.lastPage, lastPage) || other.lastPage == lastPage)&&(identical(other.nextPageUrl, nextPageUrl) || other.nextPageUrl == nextPageUrl)&&(identical(other.prevPageUrl, prevPageUrl) || other.prevPageUrl == prevPageUrl)&&(identical(other.from, from) || other.from == from)&&(identical(other.to, to) || other.to == to));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,currentPage,perPage,total,lastPage,nextPageUrl,prevPageUrl,from,to);
}

@override
String toString() {
    return 'Pagination(currentPage: $currentPage, perPage: $perPage, total: $total, lastPage: $lastPage, nextPageUrl: $nextPageUrl, prevPageUrl: $prevPageUrl, from: $from, to: $to)';
}


}

/// @nodoc
abstract mixin class _$PaginationCopyWith<$Res> implements $PaginationCopyWith<$Res> {
  factory _$PaginationCopyWith(_Pagination value, $Res Function(_Pagination) _then) = __$PaginationCopyWithImpl;
@override @useResult
$Res call({
 int currentPage, int perPage, int total, int? lastPage, String? nextPageUrl, String? prevPageUrl, int? from, int? to
});




}
/// @nodoc
class __$PaginationCopyWithImpl<$Res>
    implements _$PaginationCopyWith<$Res> {
  __$PaginationCopyWithImpl(this._self, this._then);

  final _Pagination _self;
  final $Res Function(_Pagination) _then;

/// Create a copy of Pagination
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? currentPage = null,Object? perPage = null,Object? total = null,Object? lastPage = freezed,Object? nextPageUrl = freezed,Object? prevPageUrl = freezed,Object? from = freezed,Object? to = freezed,}) {
  return _then(_Pagination(
currentPage: null == currentPage ? _self.currentPage : currentPage // ignore: cast_nullable_to_non_nullable
as int,perPage: null == perPage ? _self.perPage : perPage // ignore: cast_nullable_to_non_nullable
as int,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,lastPage: freezed == lastPage ? _self.lastPage : lastPage // ignore: cast_nullable_to_non_nullable
as int?,nextPageUrl: freezed == nextPageUrl ? _self.nextPageUrl : nextPageUrl // ignore: cast_nullable_to_non_nullable
as String?,prevPageUrl: freezed == prevPageUrl ? _self.prevPageUrl : prevPageUrl // ignore: cast_nullable_to_non_nullable
as String?,from: freezed == from ? _self.from : from // ignore: cast_nullable_to_non_nullable
as int?,to: freezed == to ? _self.to : to // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}


/// @nodoc
mixin _$CartItem {

 int get id; int get productId; int get quantity; MolaProduct get product; String? get createdAt; String? get updatedAt;
/// Create a copy of CartItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CartItemCopyWith<CartItem> get copyWith => _$CartItemCopyWithImpl<CartItem>(this as CartItem, _$identity);

  /// Serializes this CartItem to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CartItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CartItem&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.productId, _this.productId) || other.productId == _this.productId)&&(identical(other.quantity, _this.quantity) || other.quantity == _this.quantity)&&(identical(other.product, _this.product) || other.product == _this.product)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CartItem;
  return Object.hash(runtimeType,_this.id,_this.productId,_this.quantity,_this.product,_this.createdAt,_this.updatedAt);
}

@override
String toString() {
  final _this = this as CartItem;
  return 'CartItem(id: ${_this.id}, productId: ${_this.productId}, quantity: ${_this.quantity}, product: ${_this.product}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt})';
}


}

/// @nodoc
abstract mixin class $CartItemCopyWith<$Res>  {
  factory $CartItemCopyWith(CartItem value, $Res Function(CartItem) _then) = _$CartItemCopyWithImpl;
@useResult
$Res call({
 int id, int productId, int quantity, MolaProduct product, String? createdAt, String? updatedAt
});


$MolaProductCopyWith<$Res> get product;

}
/// @nodoc
class _$CartItemCopyWithImpl<$Res>
    implements $CartItemCopyWith<$Res> {
  _$CartItemCopyWithImpl(this._self, this._then);

  final CartItem _self;
  final $Res Function(CartItem) _then;

/// Create a copy of CartItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? productId = null,Object? quantity = null,Object? product = null,Object? createdAt = freezed,Object? updatedAt = freezed,}) {
  return _then(CartItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,productId: null == productId ? _self.productId : productId // ignore: cast_nullable_to_non_nullable
as int,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as int,product: null == product ? _self.product : product // ignore: cast_nullable_to_non_nullable
as MolaProduct,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of CartItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MolaProductCopyWith<$Res> get product {
  
  return $MolaProductCopyWith<$Res>(_self.product, (value) {
    return _then(_self.copyWith(product: value));
  });
}
}


/// Adds pattern-matching-related methods to [CartItem].
extension CartItemPatterns on CartItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CartItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CartItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CartItem value)  $default,){
final _that = this;
switch (_that) {
case _CartItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CartItem value)?  $default,){
final _that = this;
switch (_that) {
case _CartItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  int productId,  int quantity,  MolaProduct product,  String? createdAt,  String? updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CartItem() when $default != null:
return $default(_that.id,_that.productId,_that.quantity,_that.product,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  int productId,  int quantity,  MolaProduct product,  String? createdAt,  String? updatedAt)  $default,) {final _that = this;
switch (_that) {
case _CartItem():
return $default(_that.id,_that.productId,_that.quantity,_that.product,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  int productId,  int quantity,  MolaProduct product,  String? createdAt,  String? updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _CartItem() when $default != null:
return $default(_that.id,_that.productId,_that.quantity,_that.product,_that.createdAt,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _CartItem implements CartItem {
  const _CartItem({required this.id, required this.productId, required this.quantity, required this.product, this.createdAt, this.updatedAt});
  factory _CartItem.fromJson(Map<String, dynamic> json) => _$CartItemFromJson(json);

@override final  int id;
@override final  int productId;
@override final  int quantity;
@override final  MolaProduct product;
@override final  String? createdAt;
@override final  String? updatedAt;

/// Create a copy of CartItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CartItemCopyWith<_CartItem> get copyWith => __$CartItemCopyWithImpl<_CartItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CartItemToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CartItem&&(identical(other.id, id) || other.id == id)&&(identical(other.productId, productId) || other.productId == productId)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.product, product) || other.product == product)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,productId,quantity,product,createdAt,updatedAt);
}

@override
String toString() {
    return 'CartItem(id: $id, productId: $productId, quantity: $quantity, product: $product, createdAt: $createdAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$CartItemCopyWith<$Res> implements $CartItemCopyWith<$Res> {
  factory _$CartItemCopyWith(_CartItem value, $Res Function(_CartItem) _then) = __$CartItemCopyWithImpl;
@override @useResult
$Res call({
 int id, int productId, int quantity, MolaProduct product, String? createdAt, String? updatedAt
});


@override $MolaProductCopyWith<$Res> get product;

}
/// @nodoc
class __$CartItemCopyWithImpl<$Res>
    implements _$CartItemCopyWith<$Res> {
  __$CartItemCopyWithImpl(this._self, this._then);

  final _CartItem _self;
  final $Res Function(_CartItem) _then;

/// Create a copy of CartItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? productId = null,Object? quantity = null,Object? product = null,Object? createdAt = freezed,Object? updatedAt = freezed,}) {
  return _then(_CartItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,productId: null == productId ? _self.productId : productId // ignore: cast_nullable_to_non_nullable
as int,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as int,product: null == product ? _self.product : product // ignore: cast_nullable_to_non_nullable
as MolaProduct,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of CartItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MolaProductCopyWith<$Res> get product {
  
  return $MolaProductCopyWith<$Res>(_self.product, (value) {
    return _then(_self.copyWith(product: value));
  });
}
}


/// @nodoc
mixin _$CartData {

 List<CartItem> get items; int get totalItems; int get totalPrice;
/// Create a copy of CartData
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CartDataCopyWith<CartData> get copyWith => _$CartDataCopyWithImpl<CartData>(this as CartData, _$identity);

  /// Serializes this CartData to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CartData;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CartData&&const DeepCollectionEquality().equals(other.items, _this.items)&&(identical(other.totalItems, _this.totalItems) || other.totalItems == _this.totalItems)&&(identical(other.totalPrice, _this.totalPrice) || other.totalPrice == _this.totalPrice));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CartData;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.items),_this.totalItems,_this.totalPrice);
}

@override
String toString() {
  final _this = this as CartData;
  return 'CartData(items: ${_this.items}, totalItems: ${_this.totalItems}, totalPrice: ${_this.totalPrice})';
}


}

/// @nodoc
abstract mixin class $CartDataCopyWith<$Res>  {
  factory $CartDataCopyWith(CartData value, $Res Function(CartData) _then) = _$CartDataCopyWithImpl;
@useResult
$Res call({
 List<CartItem> items, int totalItems, int totalPrice
});




}
/// @nodoc
class _$CartDataCopyWithImpl<$Res>
    implements $CartDataCopyWith<$Res> {
  _$CartDataCopyWithImpl(this._self, this._then);

  final CartData _self;
  final $Res Function(CartData) _then;

/// Create a copy of CartData
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? items = null,Object? totalItems = null,Object? totalPrice = null,}) {
  return _then(CartData(
items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<CartItem>,totalItems: null == totalItems ? _self.totalItems : totalItems // ignore: cast_nullable_to_non_nullable
as int,totalPrice: null == totalPrice ? _self.totalPrice : totalPrice // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [CartData].
extension CartDataPatterns on CartData {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CartData value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CartData() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CartData value)  $default,){
final _that = this;
switch (_that) {
case _CartData():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CartData value)?  $default,){
final _that = this;
switch (_that) {
case _CartData() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<CartItem> items,  int totalItems,  int totalPrice)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CartData() when $default != null:
return $default(_that.items,_that.totalItems,_that.totalPrice);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<CartItem> items,  int totalItems,  int totalPrice)  $default,) {final _that = this;
switch (_that) {
case _CartData():
return $default(_that.items,_that.totalItems,_that.totalPrice);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<CartItem> items,  int totalItems,  int totalPrice)?  $default,) {final _that = this;
switch (_that) {
case _CartData() when $default != null:
return $default(_that.items,_that.totalItems,_that.totalPrice);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _CartData implements CartData {
  const _CartData({required  List<CartItem> items, required this.totalItems, required this.totalPrice}): _items = items;
  factory _CartData.fromJson(Map<String, dynamic> json) => _$CartDataFromJson(json);

 final  List<CartItem> _items;
@override List<CartItem> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

@override final  int totalItems;
@override final  int totalPrice;

/// Create a copy of CartData
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CartDataCopyWith<_CartData> get copyWith => __$CartDataCopyWithImpl<_CartData>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CartDataToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CartData&&const DeepCollectionEquality().equals(other.items, _items)&&(identical(other.totalItems, totalItems) || other.totalItems == totalItems)&&(identical(other.totalPrice, totalPrice) || other.totalPrice == totalPrice));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_items),totalItems,totalPrice);
}

@override
String toString() {
    return 'CartData(items: $items, totalItems: $totalItems, totalPrice: $totalPrice)';
}


}

/// @nodoc
abstract mixin class _$CartDataCopyWith<$Res> implements $CartDataCopyWith<$Res> {
  factory _$CartDataCopyWith(_CartData value, $Res Function(_CartData) _then) = __$CartDataCopyWithImpl;
@override @useResult
$Res call({
 List<CartItem> items, int totalItems, int totalPrice
});




}
/// @nodoc
class __$CartDataCopyWithImpl<$Res>
    implements _$CartDataCopyWith<$Res> {
  __$CartDataCopyWithImpl(this._self, this._then);

  final _CartData _self;
  final $Res Function(_CartData) _then;

/// Create a copy of CartData
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? items = null,Object? totalItems = null,Object? totalPrice = null,}) {
  return _then(_CartData(
items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<CartItem>,totalItems: null == totalItems ? _self.totalItems : totalItems // ignore: cast_nullable_to_non_nullable
as int,totalPrice: null == totalPrice ? _self.totalPrice : totalPrice // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$CartItemRequest {

 int get productId; int get quantity;
/// Create a copy of CartItemRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CartItemRequestCopyWith<CartItemRequest> get copyWith => _$CartItemRequestCopyWithImpl<CartItemRequest>(this as CartItemRequest, _$identity);

  /// Serializes this CartItemRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CartItemRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CartItemRequest&&(identical(other.productId, _this.productId) || other.productId == _this.productId)&&(identical(other.quantity, _this.quantity) || other.quantity == _this.quantity));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CartItemRequest;
  return Object.hash(runtimeType,_this.productId,_this.quantity);
}

@override
String toString() {
  final _this = this as CartItemRequest;
  return 'CartItemRequest(productId: ${_this.productId}, quantity: ${_this.quantity})';
}


}

/// @nodoc
abstract mixin class $CartItemRequestCopyWith<$Res>  {
  factory $CartItemRequestCopyWith(CartItemRequest value, $Res Function(CartItemRequest) _then) = _$CartItemRequestCopyWithImpl;
@useResult
$Res call({
 int productId, int quantity
});




}
/// @nodoc
class _$CartItemRequestCopyWithImpl<$Res>
    implements $CartItemRequestCopyWith<$Res> {
  _$CartItemRequestCopyWithImpl(this._self, this._then);

  final CartItemRequest _self;
  final $Res Function(CartItemRequest) _then;

/// Create a copy of CartItemRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? productId = null,Object? quantity = null,}) {
  return _then(CartItemRequest(
productId: null == productId ? _self.productId : productId // ignore: cast_nullable_to_non_nullable
as int,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [CartItemRequest].
extension CartItemRequestPatterns on CartItemRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CartItemRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CartItemRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CartItemRequest value)  $default,){
final _that = this;
switch (_that) {
case _CartItemRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CartItemRequest value)?  $default,){
final _that = this;
switch (_that) {
case _CartItemRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int productId,  int quantity)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CartItemRequest() when $default != null:
return $default(_that.productId,_that.quantity);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int productId,  int quantity)  $default,) {final _that = this;
switch (_that) {
case _CartItemRequest():
return $default(_that.productId,_that.quantity);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int productId,  int quantity)?  $default,) {final _that = this;
switch (_that) {
case _CartItemRequest() when $default != null:
return $default(_that.productId,_that.quantity);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _CartItemRequest implements CartItemRequest {
  const _CartItemRequest({required this.productId, required this.quantity});
  factory _CartItemRequest.fromJson(Map<String, dynamic> json) => _$CartItemRequestFromJson(json);

@override final  int productId;
@override final  int quantity;

/// Create a copy of CartItemRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CartItemRequestCopyWith<_CartItemRequest> get copyWith => __$CartItemRequestCopyWithImpl<_CartItemRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CartItemRequestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CartItemRequest&&(identical(other.productId, productId) || other.productId == productId)&&(identical(other.quantity, quantity) || other.quantity == quantity));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,productId,quantity);
}

@override
String toString() {
    return 'CartItemRequest(productId: $productId, quantity: $quantity)';
}


}

/// @nodoc
abstract mixin class _$CartItemRequestCopyWith<$Res> implements $CartItemRequestCopyWith<$Res> {
  factory _$CartItemRequestCopyWith(_CartItemRequest value, $Res Function(_CartItemRequest) _then) = __$CartItemRequestCopyWithImpl;
@override @useResult
$Res call({
 int productId, int quantity
});




}
/// @nodoc
class __$CartItemRequestCopyWithImpl<$Res>
    implements _$CartItemRequestCopyWith<$Res> {
  __$CartItemRequestCopyWithImpl(this._self, this._then);

  final _CartItemRequest _self;
  final $Res Function(_CartItemRequest) _then;

/// Create a copy of CartItemRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? productId = null,Object? quantity = null,}) {
  return _then(_CartItemRequest(
productId: null == productId ? _self.productId : productId // ignore: cast_nullable_to_non_nullable
as int,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$HistoryItem {

 int get id; String get activity; String? get description; Map<String, dynamic>? get metadata; String? get ipAddress; String? get userAgent; String get createdAt;
/// Create a copy of HistoryItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HistoryItemCopyWith<HistoryItem> get copyWith => _$HistoryItemCopyWithImpl<HistoryItem>(this as HistoryItem, _$identity);

  /// Serializes this HistoryItem to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as HistoryItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HistoryItem&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.activity, _this.activity) || other.activity == _this.activity)&&(identical(other.description, _this.description) || other.description == _this.description)&&const DeepCollectionEquality().equals(other.metadata, _this.metadata)&&(identical(other.ipAddress, _this.ipAddress) || other.ipAddress == _this.ipAddress)&&(identical(other.userAgent, _this.userAgent) || other.userAgent == _this.userAgent)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as HistoryItem;
  return Object.hash(runtimeType,_this.id,_this.activity,_this.description,const DeepCollectionEquality().hash(_this.metadata),_this.ipAddress,_this.userAgent,_this.createdAt);
}

@override
String toString() {
  final _this = this as HistoryItem;
  return 'HistoryItem(id: ${_this.id}, activity: ${_this.activity}, description: ${_this.description}, metadata: ${_this.metadata}, ipAddress: ${_this.ipAddress}, userAgent: ${_this.userAgent}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $HistoryItemCopyWith<$Res>  {
  factory $HistoryItemCopyWith(HistoryItem value, $Res Function(HistoryItem) _then) = _$HistoryItemCopyWithImpl;
@useResult
$Res call({
 int id, String activity, String? description, Map<String, dynamic>? metadata, String? ipAddress, String? userAgent, String createdAt
});




}
/// @nodoc
class _$HistoryItemCopyWithImpl<$Res>
    implements $HistoryItemCopyWith<$Res> {
  _$HistoryItemCopyWithImpl(this._self, this._then);

  final HistoryItem _self;
  final $Res Function(HistoryItem) _then;

/// Create a copy of HistoryItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? activity = null,Object? description = freezed,Object? metadata = freezed,Object? ipAddress = freezed,Object? userAgent = freezed,Object? createdAt = null,}) {
  return _then(HistoryItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,activity: null == activity ? _self.activity : activity // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,metadata: freezed == metadata ? _self.metadata : metadata // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,ipAddress: freezed == ipAddress ? _self.ipAddress : ipAddress // ignore: cast_nullable_to_non_nullable
as String?,userAgent: freezed == userAgent ? _self.userAgent : userAgent // ignore: cast_nullable_to_non_nullable
as String?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [HistoryItem].
extension HistoryItemPatterns on HistoryItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HistoryItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HistoryItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HistoryItem value)  $default,){
final _that = this;
switch (_that) {
case _HistoryItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HistoryItem value)?  $default,){
final _that = this;
switch (_that) {
case _HistoryItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String activity,  String? description,  Map<String, dynamic>? metadata,  String? ipAddress,  String? userAgent,  String createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HistoryItem() when $default != null:
return $default(_that.id,_that.activity,_that.description,_that.metadata,_that.ipAddress,_that.userAgent,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String activity,  String? description,  Map<String, dynamic>? metadata,  String? ipAddress,  String? userAgent,  String createdAt)  $default,) {final _that = this;
switch (_that) {
case _HistoryItem():
return $default(_that.id,_that.activity,_that.description,_that.metadata,_that.ipAddress,_that.userAgent,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String activity,  String? description,  Map<String, dynamic>? metadata,  String? ipAddress,  String? userAgent,  String createdAt)?  $default,) {final _that = this;
switch (_that) {
case _HistoryItem() when $default != null:
return $default(_that.id,_that.activity,_that.description,_that.metadata,_that.ipAddress,_that.userAgent,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _HistoryItem implements HistoryItem {
  const _HistoryItem({required this.id, required this.activity, this.description,  Map<String, dynamic>? metadata, this.ipAddress, this.userAgent, required this.createdAt}): _metadata = metadata;
  factory _HistoryItem.fromJson(Map<String, dynamic> json) => _$HistoryItemFromJson(json);

@override final  int id;
@override final  String activity;
@override final  String? description;
 final  Map<String, dynamic>? _metadata;
@override Map<String, dynamic>? get metadata {
  final value = _metadata;
  if (value == null) return null;
  if (_metadata is EqualUnmodifiableMapView) return _metadata;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(value);
}

@override final  String? ipAddress;
@override final  String? userAgent;
@override final  String createdAt;

/// Create a copy of HistoryItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HistoryItemCopyWith<_HistoryItem> get copyWith => __$HistoryItemCopyWithImpl<_HistoryItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$HistoryItemToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _HistoryItem&&(identical(other.id, id) || other.id == id)&&(identical(other.activity, activity) || other.activity == activity)&&(identical(other.description, description) || other.description == description)&&const DeepCollectionEquality().equals(other.metadata, _metadata)&&(identical(other.ipAddress, ipAddress) || other.ipAddress == ipAddress)&&(identical(other.userAgent, userAgent) || other.userAgent == userAgent)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,activity,description,const DeepCollectionEquality().hash(_metadata),ipAddress,userAgent,createdAt);
}

@override
String toString() {
    return 'HistoryItem(id: $id, activity: $activity, description: $description, metadata: $metadata, ipAddress: $ipAddress, userAgent: $userAgent, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$HistoryItemCopyWith<$Res> implements $HistoryItemCopyWith<$Res> {
  factory _$HistoryItemCopyWith(_HistoryItem value, $Res Function(_HistoryItem) _then) = __$HistoryItemCopyWithImpl;
@override @useResult
$Res call({
 int id, String activity, String? description, Map<String, dynamic>? metadata, String? ipAddress, String? userAgent, String createdAt
});




}
/// @nodoc
class __$HistoryItemCopyWithImpl<$Res>
    implements _$HistoryItemCopyWith<$Res> {
  __$HistoryItemCopyWithImpl(this._self, this._then);

  final _HistoryItem _self;
  final $Res Function(_HistoryItem) _then;

/// Create a copy of HistoryItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? activity = null,Object? description = freezed,Object? metadata = freezed,Object? ipAddress = freezed,Object? userAgent = freezed,Object? createdAt = null,}) {
  return _then(_HistoryItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,activity: null == activity ? _self.activity : activity // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,metadata: freezed == metadata ? _self._metadata : metadata // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,ipAddress: freezed == ipAddress ? _self.ipAddress : ipAddress // ignore: cast_nullable_to_non_nullable
as String?,userAgent: freezed == userAgent ? _self.userAgent : userAgent // ignore: cast_nullable_to_non_nullable
as String?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$HistoryListData {

 List<HistoryItem> get histories; Pagination get pagination;
/// Create a copy of HistoryListData
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HistoryListDataCopyWith<HistoryListData> get copyWith => _$HistoryListDataCopyWithImpl<HistoryListData>(this as HistoryListData, _$identity);

  /// Serializes this HistoryListData to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as HistoryListData;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HistoryListData&&const DeepCollectionEquality().equals(other.histories, _this.histories)&&(identical(other.pagination, _this.pagination) || other.pagination == _this.pagination));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as HistoryListData;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.histories),_this.pagination);
}

@override
String toString() {
  final _this = this as HistoryListData;
  return 'HistoryListData(histories: ${_this.histories}, pagination: ${_this.pagination})';
}


}

/// @nodoc
abstract mixin class $HistoryListDataCopyWith<$Res>  {
  factory $HistoryListDataCopyWith(HistoryListData value, $Res Function(HistoryListData) _then) = _$HistoryListDataCopyWithImpl;
@useResult
$Res call({
 List<HistoryItem> histories, Pagination pagination
});


$PaginationCopyWith<$Res> get pagination;

}
/// @nodoc
class _$HistoryListDataCopyWithImpl<$Res>
    implements $HistoryListDataCopyWith<$Res> {
  _$HistoryListDataCopyWithImpl(this._self, this._then);

  final HistoryListData _self;
  final $Res Function(HistoryListData) _then;

/// Create a copy of HistoryListData
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? histories = null,Object? pagination = null,}) {
  return _then(HistoryListData(
histories: null == histories ? _self.histories : histories // ignore: cast_nullable_to_non_nullable
as List<HistoryItem>,pagination: null == pagination ? _self.pagination : pagination // ignore: cast_nullable_to_non_nullable
as Pagination,
  ));
}
/// Create a copy of HistoryListData
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PaginationCopyWith<$Res> get pagination {
  
  return $PaginationCopyWith<$Res>(_self.pagination, (value) {
    return _then(_self.copyWith(pagination: value));
  });
}
}


/// Adds pattern-matching-related methods to [HistoryListData].
extension HistoryListDataPatterns on HistoryListData {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HistoryListData value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HistoryListData() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HistoryListData value)  $default,){
final _that = this;
switch (_that) {
case _HistoryListData():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HistoryListData value)?  $default,){
final _that = this;
switch (_that) {
case _HistoryListData() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<HistoryItem> histories,  Pagination pagination)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HistoryListData() when $default != null:
return $default(_that.histories,_that.pagination);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<HistoryItem> histories,  Pagination pagination)  $default,) {final _that = this;
switch (_that) {
case _HistoryListData():
return $default(_that.histories,_that.pagination);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<HistoryItem> histories,  Pagination pagination)?  $default,) {final _that = this;
switch (_that) {
case _HistoryListData() when $default != null:
return $default(_that.histories,_that.pagination);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _HistoryListData implements HistoryListData {
  const _HistoryListData({required  List<HistoryItem> histories, required this.pagination}): _histories = histories;
  factory _HistoryListData.fromJson(Map<String, dynamic> json) => _$HistoryListDataFromJson(json);

 final  List<HistoryItem> _histories;
@override List<HistoryItem> get histories {
  if (_histories is EqualUnmodifiableListView) return _histories;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_histories);
}

@override final  Pagination pagination;

/// Create a copy of HistoryListData
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HistoryListDataCopyWith<_HistoryListData> get copyWith => __$HistoryListDataCopyWithImpl<_HistoryListData>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$HistoryListDataToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _HistoryListData&&const DeepCollectionEquality().equals(other.histories, _histories)&&(identical(other.pagination, pagination) || other.pagination == pagination));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_histories),pagination);
}

@override
String toString() {
    return 'HistoryListData(histories: $histories, pagination: $pagination)';
}


}

/// @nodoc
abstract mixin class _$HistoryListDataCopyWith<$Res> implements $HistoryListDataCopyWith<$Res> {
  factory _$HistoryListDataCopyWith(_HistoryListData value, $Res Function(_HistoryListData) _then) = __$HistoryListDataCopyWithImpl;
@override @useResult
$Res call({
 List<HistoryItem> histories, Pagination pagination
});


@override $PaginationCopyWith<$Res> get pagination;

}
/// @nodoc
class __$HistoryListDataCopyWithImpl<$Res>
    implements _$HistoryListDataCopyWith<$Res> {
  __$HistoryListDataCopyWithImpl(this._self, this._then);

  final _HistoryListData _self;
  final $Res Function(_HistoryListData) _then;

/// Create a copy of HistoryListData
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? histories = null,Object? pagination = null,}) {
  return _then(_HistoryListData(
histories: null == histories ? _self._histories : histories // ignore: cast_nullable_to_non_nullable
as List<HistoryItem>,pagination: null == pagination ? _self.pagination : pagination // ignore: cast_nullable_to_non_nullable
as Pagination,
  ));
}

/// Create a copy of HistoryListData
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PaginationCopyWith<$Res> get pagination {
  
  return $PaginationCopyWith<$Res>(_self.pagination, (value) {
    return _then(_self.copyWith(pagination: value));
  });
}
}


/// @nodoc
mixin _$NotificationItem {

 int get id; String get title; String get message; bool get isRead; String? get type; Map<String, dynamic>? get data; String get createdAt;
/// Create a copy of NotificationItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NotificationItemCopyWith<NotificationItem> get copyWith => _$NotificationItemCopyWithImpl<NotificationItem>(this as NotificationItem, _$identity);

  /// Serializes this NotificationItem to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as NotificationItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NotificationItem&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.message, _this.message) || other.message == _this.message)&&(identical(other.isRead, _this.isRead) || other.isRead == _this.isRead)&&(identical(other.type, _this.type) || other.type == _this.type)&&const DeepCollectionEquality().equals(other.data, _this.data)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as NotificationItem;
  return Object.hash(runtimeType,_this.id,_this.title,_this.message,_this.isRead,_this.type,const DeepCollectionEquality().hash(_this.data),_this.createdAt);
}

@override
String toString() {
  final _this = this as NotificationItem;
  return 'NotificationItem(id: ${_this.id}, title: ${_this.title}, message: ${_this.message}, isRead: ${_this.isRead}, type: ${_this.type}, data: ${_this.data}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $NotificationItemCopyWith<$Res>  {
  factory $NotificationItemCopyWith(NotificationItem value, $Res Function(NotificationItem) _then) = _$NotificationItemCopyWithImpl;
@useResult
$Res call({
 int id, String title, String message, bool isRead, String? type, Map<String, dynamic>? data, String createdAt
});




}
/// @nodoc
class _$NotificationItemCopyWithImpl<$Res>
    implements $NotificationItemCopyWith<$Res> {
  _$NotificationItemCopyWithImpl(this._self, this._then);

  final NotificationItem _self;
  final $Res Function(NotificationItem) _then;

/// Create a copy of NotificationItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? message = null,Object? isRead = null,Object? type = freezed,Object? data = freezed,Object? createdAt = null,}) {
  return _then(NotificationItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,isRead: null == isRead ? _self.isRead : isRead // ignore: cast_nullable_to_non_nullable
as bool,type: freezed == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String?,data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [NotificationItem].
extension NotificationItemPatterns on NotificationItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NotificationItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NotificationItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NotificationItem value)  $default,){
final _that = this;
switch (_that) {
case _NotificationItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NotificationItem value)?  $default,){
final _that = this;
switch (_that) {
case _NotificationItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String title,  String message,  bool isRead,  String? type,  Map<String, dynamic>? data,  String createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NotificationItem() when $default != null:
return $default(_that.id,_that.title,_that.message,_that.isRead,_that.type,_that.data,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String title,  String message,  bool isRead,  String? type,  Map<String, dynamic>? data,  String createdAt)  $default,) {final _that = this;
switch (_that) {
case _NotificationItem():
return $default(_that.id,_that.title,_that.message,_that.isRead,_that.type,_that.data,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String title,  String message,  bool isRead,  String? type,  Map<String, dynamic>? data,  String createdAt)?  $default,) {final _that = this;
switch (_that) {
case _NotificationItem() when $default != null:
return $default(_that.id,_that.title,_that.message,_that.isRead,_that.type,_that.data,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _NotificationItem implements NotificationItem {
  const _NotificationItem({required this.id, required this.title, required this.message, this.isRead = false, this.type,  Map<String, dynamic>? data, required this.createdAt}): _data = data;
  factory _NotificationItem.fromJson(Map<String, dynamic> json) => _$NotificationItemFromJson(json);

@override final  int id;
@override final  String title;
@override final  String message;
@override@JsonKey() final  bool isRead;
@override final  String? type;
 final  Map<String, dynamic>? _data;
@override Map<String, dynamic>? get data {
  final value = _data;
  if (value == null) return null;
  if (_data is EqualUnmodifiableMapView) return _data;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(value);
}

@override final  String createdAt;

/// Create a copy of NotificationItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NotificationItemCopyWith<_NotificationItem> get copyWith => __$NotificationItemCopyWithImpl<_NotificationItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$NotificationItemToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NotificationItem&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.message, message) || other.message == message)&&(identical(other.isRead, isRead) || other.isRead == isRead)&&(identical(other.type, type) || other.type == type)&&const DeepCollectionEquality().equals(other.data, _data)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,title,message,isRead,type,const DeepCollectionEquality().hash(_data),createdAt);
}

@override
String toString() {
    return 'NotificationItem(id: $id, title: $title, message: $message, isRead: $isRead, type: $type, data: $data, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$NotificationItemCopyWith<$Res> implements $NotificationItemCopyWith<$Res> {
  factory _$NotificationItemCopyWith(_NotificationItem value, $Res Function(_NotificationItem) _then) = __$NotificationItemCopyWithImpl;
@override @useResult
$Res call({
 int id, String title, String message, bool isRead, String? type, Map<String, dynamic>? data, String createdAt
});




}
/// @nodoc
class __$NotificationItemCopyWithImpl<$Res>
    implements _$NotificationItemCopyWith<$Res> {
  __$NotificationItemCopyWithImpl(this._self, this._then);

  final _NotificationItem _self;
  final $Res Function(_NotificationItem) _then;

/// Create a copy of NotificationItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? message = null,Object? isRead = null,Object? type = freezed,Object? data = freezed,Object? createdAt = null,}) {
  return _then(_NotificationItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,isRead: null == isRead ? _self.isRead : isRead // ignore: cast_nullable_to_non_nullable
as bool,type: freezed == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String?,data: freezed == data ? _self._data : data // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$NotificationListData {

 List<NotificationItem> get notifications; Pagination get pagination;
/// Create a copy of NotificationListData
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NotificationListDataCopyWith<NotificationListData> get copyWith => _$NotificationListDataCopyWithImpl<NotificationListData>(this as NotificationListData, _$identity);

  /// Serializes this NotificationListData to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as NotificationListData;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NotificationListData&&const DeepCollectionEquality().equals(other.notifications, _this.notifications)&&(identical(other.pagination, _this.pagination) || other.pagination == _this.pagination));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as NotificationListData;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.notifications),_this.pagination);
}

@override
String toString() {
  final _this = this as NotificationListData;
  return 'NotificationListData(notifications: ${_this.notifications}, pagination: ${_this.pagination})';
}


}

/// @nodoc
abstract mixin class $NotificationListDataCopyWith<$Res>  {
  factory $NotificationListDataCopyWith(NotificationListData value, $Res Function(NotificationListData) _then) = _$NotificationListDataCopyWithImpl;
@useResult
$Res call({
 List<NotificationItem> notifications, Pagination pagination
});


$PaginationCopyWith<$Res> get pagination;

}
/// @nodoc
class _$NotificationListDataCopyWithImpl<$Res>
    implements $NotificationListDataCopyWith<$Res> {
  _$NotificationListDataCopyWithImpl(this._self, this._then);

  final NotificationListData _self;
  final $Res Function(NotificationListData) _then;

/// Create a copy of NotificationListData
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? notifications = null,Object? pagination = null,}) {
  return _then(NotificationListData(
notifications: null == notifications ? _self.notifications : notifications // ignore: cast_nullable_to_non_nullable
as List<NotificationItem>,pagination: null == pagination ? _self.pagination : pagination // ignore: cast_nullable_to_non_nullable
as Pagination,
  ));
}
/// Create a copy of NotificationListData
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PaginationCopyWith<$Res> get pagination {
  
  return $PaginationCopyWith<$Res>(_self.pagination, (value) {
    return _then(_self.copyWith(pagination: value));
  });
}
}


/// Adds pattern-matching-related methods to [NotificationListData].
extension NotificationListDataPatterns on NotificationListData {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NotificationListData value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NotificationListData() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NotificationListData value)  $default,){
final _that = this;
switch (_that) {
case _NotificationListData():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NotificationListData value)?  $default,){
final _that = this;
switch (_that) {
case _NotificationListData() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<NotificationItem> notifications,  Pagination pagination)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NotificationListData() when $default != null:
return $default(_that.notifications,_that.pagination);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<NotificationItem> notifications,  Pagination pagination)  $default,) {final _that = this;
switch (_that) {
case _NotificationListData():
return $default(_that.notifications,_that.pagination);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<NotificationItem> notifications,  Pagination pagination)?  $default,) {final _that = this;
switch (_that) {
case _NotificationListData() when $default != null:
return $default(_that.notifications,_that.pagination);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _NotificationListData implements NotificationListData {
  const _NotificationListData({required  List<NotificationItem> notifications, required this.pagination}): _notifications = notifications;
  factory _NotificationListData.fromJson(Map<String, dynamic> json) => _$NotificationListDataFromJson(json);

 final  List<NotificationItem> _notifications;
@override List<NotificationItem> get notifications {
  if (_notifications is EqualUnmodifiableListView) return _notifications;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_notifications);
}

@override final  Pagination pagination;

/// Create a copy of NotificationListData
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NotificationListDataCopyWith<_NotificationListData> get copyWith => __$NotificationListDataCopyWithImpl<_NotificationListData>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$NotificationListDataToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NotificationListData&&const DeepCollectionEquality().equals(other.notifications, _notifications)&&(identical(other.pagination, pagination) || other.pagination == pagination));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_notifications),pagination);
}

@override
String toString() {
    return 'NotificationListData(notifications: $notifications, pagination: $pagination)';
}


}

/// @nodoc
abstract mixin class _$NotificationListDataCopyWith<$Res> implements $NotificationListDataCopyWith<$Res> {
  factory _$NotificationListDataCopyWith(_NotificationListData value, $Res Function(_NotificationListData) _then) = __$NotificationListDataCopyWithImpl;
@override @useResult
$Res call({
 List<NotificationItem> notifications, Pagination pagination
});


@override $PaginationCopyWith<$Res> get pagination;

}
/// @nodoc
class __$NotificationListDataCopyWithImpl<$Res>
    implements _$NotificationListDataCopyWith<$Res> {
  __$NotificationListDataCopyWithImpl(this._self, this._then);

  final _NotificationListData _self;
  final $Res Function(_NotificationListData) _then;

/// Create a copy of NotificationListData
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? notifications = null,Object? pagination = null,}) {
  return _then(_NotificationListData(
notifications: null == notifications ? _self._notifications : notifications // ignore: cast_nullable_to_non_nullable
as List<NotificationItem>,pagination: null == pagination ? _self.pagination : pagination // ignore: cast_nullable_to_non_nullable
as Pagination,
  ));
}

/// Create a copy of NotificationListData
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PaginationCopyWith<$Res> get pagination {
  
  return $PaginationCopyWith<$Res>(_self.pagination, (value) {
    return _then(_self.copyWith(pagination: value));
  });
}
}


/// @nodoc
mixin _$SuccessMessage {

 String get message;
/// Create a copy of SuccessMessage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SuccessMessageCopyWith<SuccessMessage> get copyWith => _$SuccessMessageCopyWithImpl<SuccessMessage>(this as SuccessMessage, _$identity);

  /// Serializes this SuccessMessage to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SuccessMessage;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SuccessMessage&&(identical(other.message, _this.message) || other.message == _this.message));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SuccessMessage;
  return Object.hash(runtimeType,_this.message);
}

@override
String toString() {
  final _this = this as SuccessMessage;
  return 'SuccessMessage(message: ${_this.message})';
}


}

/// @nodoc
abstract mixin class $SuccessMessageCopyWith<$Res>  {
  factory $SuccessMessageCopyWith(SuccessMessage value, $Res Function(SuccessMessage) _then) = _$SuccessMessageCopyWithImpl;
@useResult
$Res call({
 String message
});




}
/// @nodoc
class _$SuccessMessageCopyWithImpl<$Res>
    implements $SuccessMessageCopyWith<$Res> {
  _$SuccessMessageCopyWithImpl(this._self, this._then);

  final SuccessMessage _self;
  final $Res Function(SuccessMessage) _then;

/// Create a copy of SuccessMessage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? message = null,}) {
  return _then(SuccessMessage(
message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [SuccessMessage].
extension SuccessMessagePatterns on SuccessMessage {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SuccessMessage value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SuccessMessage() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SuccessMessage value)  $default,){
final _that = this;
switch (_that) {
case _SuccessMessage():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SuccessMessage value)?  $default,){
final _that = this;
switch (_that) {
case _SuccessMessage() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String message)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SuccessMessage() when $default != null:
return $default(_that.message);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String message)  $default,) {final _that = this;
switch (_that) {
case _SuccessMessage():
return $default(_that.message);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String message)?  $default,) {final _that = this;
switch (_that) {
case _SuccessMessage() when $default != null:
return $default(_that.message);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _SuccessMessage implements SuccessMessage {
  const _SuccessMessage({required this.message});
  factory _SuccessMessage.fromJson(Map<String, dynamic> json) => _$SuccessMessageFromJson(json);

@override final  String message;

/// Create a copy of SuccessMessage
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SuccessMessageCopyWith<_SuccessMessage> get copyWith => __$SuccessMessageCopyWithImpl<_SuccessMessage>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SuccessMessageToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SuccessMessage&&(identical(other.message, message) || other.message == message));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,message);
}

@override
String toString() {
    return 'SuccessMessage(message: $message)';
}


}

/// @nodoc
abstract mixin class _$SuccessMessageCopyWith<$Res> implements $SuccessMessageCopyWith<$Res> {
  factory _$SuccessMessageCopyWith(_SuccessMessage value, $Res Function(_SuccessMessage) _then) = __$SuccessMessageCopyWithImpl;
@override @useResult
$Res call({
 String message
});




}
/// @nodoc
class __$SuccessMessageCopyWithImpl<$Res>
    implements _$SuccessMessageCopyWith<$Res> {
  __$SuccessMessageCopyWithImpl(this._self, this._then);

  final _SuccessMessage _self;
  final $Res Function(_SuccessMessage) _then;

/// Create a copy of SuccessMessage
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(_SuccessMessage(
message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
