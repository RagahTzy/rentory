// lib/data/services/platform_service.dart
//
// Penyimpanan Hive untuk data pelengkap yang tidak ada di Mola Store API:
// buku kontak, maintenance, sengketa, catatan/blacklist penyewa per toko,
// moderasi admin, pengaturan kategori sewa, balasan ulasan, dan favorit.
//
// Semua data ada di satu box `platform` dengan kunci ber-awalan
// (`dispute:<id>`, `maint:<id>`, ...). Pembacaan sinkron (`...Now`) dipakai
// saat membentuk katalog; jika box belum dibuka (mis. di test) hasilnya kosong.
import 'dart:convert';

import 'package:hive_flutter/hive_flutter.dart';

import '../models/platform.dart';
import '../models/user.dart';

class PlatformService {
  static const String _boxName = 'platform';

  static const _contact = 'contact:';
  static const _maint = 'maint:';
  static const _dispute = 'dispute:';
  static const _note = 'cnote:';
  static const _mod = 'mod:';
  static const _cat = 'cat:';
  static const _reply = 'reply:';
  static const _wish = 'wish:';

  static Future<Box> openBox() async {
    if (!Hive.isBoxOpen(_boxName)) return Hive.openBox(_boxName);
    return Hive.box(_boxName);
  }

  static Box? get _boxOrNull => Hive.isBoxOpen(_boxName) ? Hive.box(_boxName) : null;

  static Map<String, dynamic> _json(dynamic raw) => jsonDecode(jsonEncode(raw)) as Map<String, dynamic>;

  static Map<String, dynamic>? _getNow(String key) {
    final raw = _boxOrNull?.get(key);
    return raw == null ? null : _json(raw);
  }

  static List<Map<String, dynamic>> _allNow(String prefix) {
    final box = _boxOrNull;
    if (box == null) return const [];
    return [
      for (final k in box.keys)
        if (k is String && k.startsWith(prefix)) _json(box.get(k)),
    ];
  }

  static Future<void> _put(String key, Map<String, dynamic> value) async => (await openBox()).put(key, value);
  static Future<void> _delete(String key) async => (await openBox()).delete(key);

  static String _now() => DateTime.now().toIso8601String();
  static String newId(String prefix) => '${prefix}_${DateTime.now().microsecondsSinceEpoch}';

  // ---------------------------------------------------------------------------
  // Buku kontak
  // ---------------------------------------------------------------------------

  /// Dicatat setiap kali user login / sesi dipulihkan.
  static Future<void> saveContact(User user) => _put(
        '$_contact${user.id}',
        UserContact(
          id: user.id,
          nama: user.nama,
          email: user.email,
          noHp: user.noHp,
          role: user.role,
          updatedAt: _now(),
        ).toJson(),
      );

  static UserContact? contactNow(String userId) {
    final j = _getNow('$_contact$userId');
    return j == null ? null : UserContact.fromJson(j);
  }

  static List<UserContact> allContactsNow() => _allNow(_contact).map(UserContact.fromJson).toList();

  /// Nama tampilan user; "Penyewa #id" jika belum pernah login di perangkat ini.
  static String displayName(String userId) => contactNow(userId)?.nama ?? 'Penyewa #$userId';

  // ---------------------------------------------------------------------------
  // Maintenance
  // ---------------------------------------------------------------------------

  static List<MaintenanceRecord> maintenanceByVendorNow(String vendorId) =>
      _allNow(_maint).map(MaintenanceRecord.fromJson).where((m) => m.vendorId == vendorId).toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  /// Maintenance yang masih berjalan untuk produk ini (null jika tidak ada).
  static MaintenanceRecord? activeMaintenanceNow(String productId) {
    for (final m in _allNow(_maint).map(MaintenanceRecord.fromJson)) {
      if (m.productId == productId && m.status == 'berjalan') return m;
    }
    return null;
  }

  static Future<MaintenanceRecord> startMaintenance({
    required String vendorId,
    required String productId,
    required String description,
    int cost = 0,
  }) async {
    final record = MaintenanceRecord(
      id: newId('mnt'),
      vendorId: vendorId,
      productId: productId,
      description: description,
      cost: cost,
      startDate: _now(),
      createdAt: _now(),
    );
    await _put('$_maint${record.id}', record.toJson());
    return record;
  }

  static Future<void> finishMaintenance(MaintenanceRecord record, {int? cost}) => _put(
        '$_maint${record.id}',
        record.copyWith(status: 'selesai', endDate: _now(), cost: cost ?? record.cost).toJson(),
      );

  // ---------------------------------------------------------------------------
  // Sengketa
  // ---------------------------------------------------------------------------

  static List<Dispute> allDisputesNow() =>
      _allNow(_dispute).map(Dispute.fromJson).toList()..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  static List<Dispute> disputesForRentalNow(String rentalId) =>
      allDisputesNow().where((d) => d.rentalId == rentalId).toList();

  static Future<Dispute> createDispute({
    required String rentalId,
    required String vendorId,
    required String renterId,
    required String reporterId,
    required String reporterName,
    required String reporterRole,
    required String category,
    required String description,
  }) async {
    final dispute = Dispute(
      id: newId('dsp'),
      rentalId: rentalId,
      vendorId: vendorId,
      renterId: renterId,
      reporterId: reporterId,
      reporterName: reporterName,
      reporterRole: reporterRole,
      category: category,
      description: description,
      createdAt: _now(),
    );
    await _put('$_dispute${dispute.id}', dispute.toJson());
    return dispute;
  }

  static Future<void> saveDispute(Dispute dispute) => _put('$_dispute${dispute.id}', dispute.toJson());

  // ---------------------------------------------------------------------------
  // Catatan & blacklist penyewa per toko
  // ---------------------------------------------------------------------------

  static CustomerNote? customerNoteNow(String vendorId, String userId) {
    final j = _getNow('$_note$vendorId:$userId');
    return j == null ? null : CustomerNote.fromJson(j);
  }

  static bool isBlacklistedNow(String vendorId, String userId) =>
      customerNoteNow(vendorId, userId)?.blacklisted ?? false;

  static Future<void> saveCustomerNote({
    required String vendorId,
    required String userId,
    required String note,
    required bool blacklisted,
  }) =>
      _put(
        '$_note$vendorId:$userId',
        CustomerNote(vendorId: vendorId, userId: userId, note: note, blacklisted: blacklisted, updatedAt: _now())
            .toJson(),
      );

  // ---------------------------------------------------------------------------
  // Moderasi admin (produk diturunkan, user diblokir)
  // ---------------------------------------------------------------------------

  static const typeProduk = 'produk';
  static const typeUser = 'user';

  static ModerationFlag? flagNow(String type, String targetId) {
    final j = _getNow('$_mod$type:$targetId');
    return j == null ? null : ModerationFlag.fromJson(j);
  }

  static List<ModerationFlag> flagsNow(String type) =>
      _allNow('$_mod$type:').map(ModerationFlag.fromJson).toList();

  static bool isProductTakenDownNow(String productId) => flagNow(typeProduk, productId) != null;
  static String? blockReasonNow(String userId) => flagNow(typeUser, userId)?.reason;

  static Future<void> setFlag(String type, String targetId, String reason) => _put(
        '$_mod$type:$targetId',
        ModerationFlag(targetId: targetId, type: type, reason: reason, createdAt: _now()).toJson(),
      );

  static Future<void> clearFlag(String type, String targetId) => _delete('$_mod$type:$targetId');

  // ---------------------------------------------------------------------------
  // Kategori sewa (pengaturan admin)
  // ---------------------------------------------------------------------------

  static Map<int, CategoryOverride> categoryOverridesNow() => {
        for (final c in _allNow(_cat).map(CategoryOverride.fromJson)) c.categoryId: c,
      };

  static Future<void> saveCategoryOverride({
    required int categoryId,
    required bool rentable,
    String? vendorId,
    String? label,
  }) =>
      _put(
        '$_cat$categoryId',
        CategoryOverride(
          categoryId: categoryId,
          rentable: rentable,
          vendorId: vendorId,
          label: label,
          updatedAt: _now(),
        ).toJson(),
      );

  static Future<void> resetCategoryOverride(int categoryId) => _delete('$_cat$categoryId');

  // ---------------------------------------------------------------------------
  // Balasan ulasan
  // ---------------------------------------------------------------------------

  static ReviewReply? replyNow(String reviewId) {
    final j = _getNow('$_reply$reviewId');
    return j == null ? null : ReviewReply.fromJson(j);
  }

  static Future<void> saveReply({required String reviewId, required String vendorId, required String text}) => _put(
        '$_reply$reviewId',
        ReviewReply(reviewId: reviewId, vendorId: vendorId, text: text, createdAt: _now()).toJson(),
      );

  static Future<void> deleteReply(String reviewId) => _delete('$_reply$reviewId');

  // ---------------------------------------------------------------------------
  // Favorit (wishlist) per user
  // ---------------------------------------------------------------------------

  static List<String> wishlistNow(String userId) {
    final j = _getNow('$_wish$userId');
    return j == null ? const [] : List<String>.from(j['ids'] as List);
  }

  /// Tambah/hapus favorit. Mengembalikan status baru (true = jadi favorit).
  static Future<bool> toggleWishlist(String userId, String productId) async {
    final ids = [...wishlistNow(userId)];
    final added = !ids.remove(productId);
    if (added) ids.insert(0, productId);
    await _put('$_wish$userId', {'ids': ids});
    return added;
  }
}
