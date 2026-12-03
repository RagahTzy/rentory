// lib/data/models/vendor.dart
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:hive_flutter/hive_flutter.dart';

part 'vendor.freezed.dart';
part 'vendor.g.dart';

@HiveType(typeId: 0)
@freezed
abstract class BankAccount with _$BankAccount {
  const factory BankAccount({
    @HiveField(0) required String bank,
    @HiveField(1) required String nomorRekening,
    @HiveField(2) required String atasNama,
  }) = _BankAccount;

  factory BankAccount.fromJson(Map<String, dynamic> json) => _$BankAccountFromJson(json);
}

@HiveType(typeId: 1)
@freezed
abstract class Vendor with _$Vendor {
  const factory Vendor({
    @HiveField(0) required String id,
    @HiveField(1) required String userId,
    @HiveField(2) required String namaToko,
    @HiveField(3) required String deskripsi,
    @HiveField(4) required String logo,
    @HiveField(5) required String alamat,
    @HiveField(6) required String kota,
    @HiveField(7) required double latitude,
    @HiveField(8) required double longitude,
    @HiveField(9) required String kontak,
    @HiveField(10) required String jamOperasional,
    @HiveField(11) required String statusVerifikasi,
    @HiveField(12) String? alasanTolak,
    @HiveField(13) required BankAccount rekening,
    @HiveField(14) required int tarifDendaPerHari,
    @HiveField(15) required int persenDeposit,
    @HiveField(16) required String kebijakanBatal,
    @HiveField(17) required List<String> opsiPengambilan,
    @HiveField(18) required int biayaAntarPerKm,
    @HiveField(19) required double radiusAntarMaxKm,
    @HiveField(20) required double ratingRata,
    @HiveField(21) required int totalReview,
    @HiveField(22) required String createdAt,
  }) = _Vendor;

  factory Vendor.fromJson(Map<String, dynamic> json) => _$VendorFromJson(json);
}

extension VendorExtension on Vendor {
  bool get isActive => statusVerifikasi == 'aktif';
  bool get canAntar => opsiPengambilan.contains('diantar') && radiusAntarMaxKm > 0;
  bool get canAmbilDiToko => opsiPengambilan.contains('ambil_di_toko');
}