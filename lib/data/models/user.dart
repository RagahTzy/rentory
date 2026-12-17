import 'package:freezed_annotation/freezed_annotation.dart';

part 'user.freezed.dart';
part 'user.g.dart';

@freezed
abstract class User with _$User {
  const factory User({
    required String id,
    required String email,
    required String nama,
    required String noHp,
    required String role,
    required bool isVerified,
    required String status,
    String? createdAt,
    String? alamat,
    String? noIdentitas,
    String? fotoIdentitas,
    String? vendorId,
  }) = _User;

  factory User.fromJson(Map<String, dynamic> json) => _$UserFromJson(json);
}
