// lib/data/services/app_notify.dart
//
// Kirim notifikasi in-app (Hive) saat terjadi kejadian penting: booking baru,
// dikonfirmasi/ditolak, bukti bayar masuk, pembayaran diverifikasi, chat, dll.
// Gagal kirim notifikasi tidak boleh menggagalkan aksi utamanya.
import 'rental_hive_service.dart';
import 'vendor_service.dart';

class AppNotify {
  /// `referenceType: 'route'` → `referenceId` adalah path tujuan saat diketuk.
  static Future<void> user(
    String userId, {
    required String title,
    required String body,
    required String type,
    String? referenceId,
    String? referenceType,
  }) async {
    if (userId.isEmpty) return;
    try {
      await RentalHiveService.createNotification(
        userId: userId,
        title: title,
        body: body,
        type: type,
        referenceId: referenceId,
        referenceType: referenceType,
      );
    } catch (_) {
      // Box notifikasi belum siap (mis. di test) → abaikan.
    }
  }

  /// Notifikasi ke pemilik toko (user Mola yang memiliki `vendorId`).
  static Future<void> vendorOwner(
    String vendorId, {
    required String title,
    required String body,
    required String type,
    required String route,
  }) async {
    final owner = VendorService.vendorById(vendorId)?.userId;
    if (owner == null) return;
    await user(owner, title: title, body: body, type: type, referenceId: route, referenceType: 'route');
  }
}
