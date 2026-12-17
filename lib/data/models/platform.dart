// lib/data/models/platform.dart
//
// Data pelengkap Phase 4–7 yang tidak ada di Mola Store API, disimpan di Hive
// lewat `PlatformService` (format JSON, sama seperti booking/rental).
import 'package:freezed_annotation/freezed_annotation.dart';

part 'platform.freezed.dart';
part 'platform.g.dart';

/// Buku kontak lokal: user yang pernah login di perangkat ini. Mola API tidak
/// punya endpoint daftar user, jadi nama penyewa untuk toko/admin diambil dari sini.
@freezed
abstract class UserContact with _$UserContact {
  const factory UserContact({
    required String id,
    required String nama,
    required String email,
    @Default('') String noHp,
    required String role,
    required String updatedAt,
  }) = _UserContact;

  factory UserContact.fromJson(Map<String, dynamic> json) => _$UserContactFromJson(json);
}

/// Catatan perbaikan barang. Selama `berjalan`, barang tidak bisa dibooking.
@freezed
abstract class MaintenanceRecord with _$MaintenanceRecord {
  const factory MaintenanceRecord({
    required String id,
    required String vendorId,
    required String productId,
    required String description,
    @Default(0) int cost,
    required String startDate,
    String? endDate,
    @Default('berjalan') String status, // 'berjalan' | 'selesai'
    required String createdAt,
  }) = _MaintenanceRecord;

  factory MaintenanceRecord.fromJson(Map<String, dynamic> json) => _$MaintenanceRecordFromJson(json);
}

/// Laporan sengketa dari penyewa / pengusaha, diputuskan admin.
@freezed
abstract class Dispute with _$Dispute {
  const factory Dispute({
    required String id,
    required String rentalId,
    required String vendorId,
    required String renterId,
    required String reporterId,
    required String reporterName,
    required String reporterRole, // 'penyewa' | 'pengusaha'
    required String category, // 'kerusakan' | 'denda' | 'pembayaran' | 'lainnya'
    required String description,
    @Default('terbuka') String status, // 'terbuka' | 'diproses' | 'selesai'
    String? decision,
    String? winner, // 'penyewa' | 'pengusaha' | 'seimbang'
    @Default(0) int compensation,
    required String createdAt,
    String? resolvedAt,
  }) = _Dispute;

  factory Dispute.fromJson(Map<String, dynamic> json) => _$DisputeFromJson(json);
}

/// Catatan internal toko tentang penyewa (blacklist hanya berlaku di toko itu).
@freezed
abstract class CustomerNote with _$CustomerNote {
  const factory CustomerNote({
    required String vendorId,
    required String userId,
    @Default('') String note,
    @Default(false) bool blacklisted,
    required String updatedAt,
  }) = _CustomerNote;

  factory CustomerNote.fromJson(Map<String, dynamic> json) => _$CustomerNoteFromJson(json);
}

/// Tindakan moderasi admin: produk diturunkan atau user diblokir.
@freezed
abstract class ModerationFlag with _$ModerationFlag {
  const factory ModerationFlag({
    required String targetId,
    required String type, // 'produk' | 'user'
    required String reason,
    required String createdAt,
  }) = _ModerationFlag;

  factory ModerationFlag.fromJson(Map<String, dynamic> json) => _$ModerationFlagFromJson(json);
}

/// Pengaturan admin: kategori Mola mana yang disewakan & dikelola toko mana.
/// Menimpa peta bawaan di `RentalCatalog.molaCategories`.
@freezed
abstract class CategoryOverride with _$CategoryOverride {
  const factory CategoryOverride({
    required int categoryId,
    required bool rentable,
    String? vendorId,
    String? label,
    required String updatedAt,
  }) = _CategoryOverride;

  factory CategoryOverride.fromJson(Map<String, dynamic> json) => _$CategoryOverrideFromJson(json);
}

/// Balasan toko untuk sebuah ulasan.
@freezed
abstract class ReviewReply with _$ReviewReply {
  const factory ReviewReply({
    required String reviewId,
    required String vendorId,
    required String text,
    required String createdAt,
  }) = _ReviewReply;

  factory ReviewReply.fromJson(Map<String, dynamic> json) => _$ReviewReplyFromJson(json);
}
