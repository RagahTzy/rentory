import 'rental_hive_service.dart';
import 'vendor_service.dart';

class AppNotify {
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
    }
  }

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
