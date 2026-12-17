// lib/data/services/booking_service.dart
//
// Booking service using Hive persistent storage (rental_hive_service.dart).
// Replaces in-memory mock lists with Hive boxes for persistence across app restarts.

import '../../data/models/booking.dart';
import '../../data/models/rental.dart';
import '../../data/models/payment.dart';
import '../../data/models/product.dart';
import 'rental_hive_service.dart';
import 'app_notify.dart';
import 'platform_service.dart';

/// Booking ditolak aturan toko/sistem; `message` siap ditampilkan ke user.
class BookingException implements Exception {
  final String message;
  const BookingException(this.message);
  @override
  String toString() => message;
}

class BookingService {
  /// Sewa yang dibuat dari booking ini (null jika belum dikonfirmasi).
  static Future<Rental?> getRentalByBooking(String bookingId) =>
      RentalHiveService.getRentalByBooking(bookingId);

  /// Get bookings by user ID
  static Future<List<Booking>> getBookingsByUser(String userId) async {
    return RentalHiveService.getBookingsByUser(userId);
  }

  /// Get bookings by vendor ID
  static Future<List<Booking>> getBookingsByVendor(String vendorId) async {
    return RentalHiveService.getBookingsByVendor(vendorId);
  }

  /// Get bookings by product ID
  static Future<List<Booking>> getBookingsByProduct(String productId) async {
    return RentalHiveService.getBookingsByProduct(productId);
  }

  /// Get booking by ID
  static Future<Booking?> getBookingById(String id) async {
    return RentalHiveService.getBookingById(id);
  }

  /// Create new booking
  static Future<Booking> createBooking({
    required String userId,
    required String vendorId,
    required String productId,
    required int qty,
    required DateTime startDate,
    required DateTime endDate,
    required String pickupOption,
    String? deliveryAddress,
    required int deliveryFee,
    required int subtotal,
    required int depositPercent,
    required int depositAmount,
    required int totalPaid,
    String? notes,
  }) async {
    // Aturan di service (bukan UI): blacklist toko & maintenance.
    if (PlatformService.isBlacklistedNow(vendorId, userId)) {
      throw const BookingException('Toko ini tidak menerima booking dari akunmu. Hubungi toko lewat chat.');
    }
    if (PlatformService.isProductTakenDownNow(productId)) {
      throw const BookingException('Barang ini sudah diturunkan admin dan tidak bisa disewa.');
    }
    if (PlatformService.activeMaintenanceNow(productId) != null) {
      throw const BookingException('Barang sedang dalam perbaikan dan belum bisa dibooking.');
    }
    final booking = await RentalHiveService.createBooking(
      userId: userId,
      vendorId: vendorId,
      productId: productId,
      qty: qty,
      startDate: startDate,
      endDate: endDate,
      pickupOption: pickupOption,
      deliveryAddress: deliveryAddress,
      deliveryFee: deliveryFee,
      subtotal: subtotal,
      depositPercent: depositPercent,
      depositAmount: depositAmount,
      totalPaid: totalPaid,
      notes: notes,
    );
    await AppNotify.vendorOwner(
      vendorId,
      title: 'Booking baru masuk',
      body: '${PlatformService.displayName(userId)} mengajukan booking ${booking.id}. Konfirmasi atau tolak sekarang.',
      type: 'booking_created',
      route: '/vendor/bookings',
    );
    return booking;
  }

  /// Update booking status
  static Future<void> updateBookingStatus(String bookingId, String status, {String? notes}) async {
    await RentalHiveService.updateBookingStatus(bookingId, status, notes: notes);
  }

  /// Cancel booking
  static Future<void> cancelBooking(String bookingId) async {
    await RentalHiveService.cancelBooking(bookingId);
  }

  /// Check product availability
  static Future<bool> isProductAvailable(String productId, DateTime start, DateTime end, {int qty = 1, required Product product}) async {
    return RentalHiveService.isProductAvailable(productId, start, end, qty: qty);
  }

  /// Get rentals by user ID
  static Future<List<Rental>> getRentalsByUser(String userId) async {
    return RentalHiveService.getRentalsByUser(userId);
  }

  /// Get rentals by vendor ID
  static Future<List<Rental>> getRentalsByVendor(String vendorId) async {
    return RentalHiveService.getRentalsByVendor(vendorId);
  }

  /// Get active rentals by vendor ID
  static Future<List<Rental>> getActiveRentalsByVendor(String vendorId) async {
    return RentalHiveService.getActiveRentalsByVendor(vendorId);
  }

  /// Get rental by ID
  static Future<Rental?> getRentalById(String id) async {
    return RentalHiveService.getRentalById(id);
  }

  /// Get payments by booking ID
  static Future<List<Payment>> getPaymentsByBooking(String bookingId) async {
    return RentalHiveService.getPaymentsByBooking(bookingId);
  }

  /// Get payments by rental ID
  static Future<List<Payment>> getPaymentsByRental(String rentalId) async {
    return RentalHiveService.getPaymentsByRental(rentalId);
  }

  /// Get payments by user ID
  static Future<List<Payment>> getPaymentsByUser(String userId) async {
    return RentalHiveService.getPaymentsByUser(userId);
  }

  /// Get payments by vendor ID
  static Future<List<Payment>> getPaymentsByVendor(String vendorId) async {
    return RentalHiveService.getPaymentsByVendor(vendorId);
  }

  /// Get payment by ID
  static Future<Payment?> getPaymentById(String id) async {
    return RentalHiveService.getPaymentById(id);
  }

  /// Create rental from booking
  static Future<Rental> createRentalFromBooking(Booking booking) async {
    return RentalHiveService.createRentalFromBooking(booking);
  }

  /// Update rental with handover info
  static Future<void> updateRentalHandover({
    required String rentalId,
    required DateTime actualStartDate,
    required String handoverPhotoUrl,
    String? notes,
  }) async {
    await RentalHiveService.updateRentalHandover(
      rentalId: rentalId,
      actualStartDate: actualStartDate,
      handoverPhotoUrl: handoverPhotoUrl,
      notes: notes,
    );
  }

  /// Update rental with return info
  static Future<void> updateRentalReturn({
    required String rentalId,
    required DateTime actualEndDate,
    required String returnPhotoUrl,
    required int lateFee,
    required int damageFee,
    String? notes,
  }) async {
    await RentalHiveService.updateRentalReturn(
      rentalId: rentalId,
      actualEndDate: actualEndDate,
      returnPhotoUrl: returnPhotoUrl,
      lateFee: lateFee,
      damageFee: damageFee,
      notes: notes,
    );
  }

  /// Update rental with extension
  static Future<void> updateRentalExtension({
    required String rentalId,
    required DateTime newEndDate,
    required int additionalCost,
    String? notes,
  }) async {
    await RentalHiveService.updateRentalExtension(
      rentalId: rentalId,
      newEndDate: newEndDate,
      additionalCost: additionalCost,
      notes: notes,
    );
  }
}
