// lib/data/services/payment_service.dart
//
// Payment service using Hive persistent storage (rental_hive_service.dart).
// Mola API tidak punya endpoint pembayaran, jadi pakai local storage Hive.

import 'rental_hive_service.dart';
import '../../data/models/payment.dart';

class PaymentService {
  // Get payments for a rental
  static Future<List<Payment>> getPaymentsByRental(String rentalId) async {
    return RentalHiveService.getPaymentsByRental(rentalId);
  }

  // Get payments for a booking
  static Future<List<Payment>> getPaymentsByBooking(String bookingId) async {
    return RentalHiveService.getPaymentsByBooking(bookingId);
  }

  // Get payments by user
  static Future<List<Payment>> getPaymentsByUser(String userId) async {
    return RentalHiveService.getPaymentsByUser(userId);
  }

  // Get payments by vendor
  static Future<List<Payment>> getPaymentsByVendor(String vendorId) async {
    return RentalHiveService.getPaymentsByVendor(vendorId);
  }

  // Get single payment
  static Future<Payment?> getPaymentById(String id) async {
    return RentalHiveService.getPaymentById(id);
  }

  // Upload bukti pembayaran (mock - simpan URL)
  static Future<Payment> uploadProof({
    required String paymentId,
    required String proofUrl,
  }) async {
    return RentalHiveService.uploadProof(
      paymentId: paymentId,
      proofUrl: proofUrl,
    );
  }

  // Verifikasi pembayaran (Admin only)
  static Future<Payment> verifyPayment({
    required String paymentId,
    required bool approved,
    String? adminNotes,
  }) async {
    return RentalHiveService.verifyPayment(
      paymentId: paymentId,
      approved: approved,
      adminNotes: adminNotes,
    );
  }

  // Create payment record (manual/admin)
  static Future<Payment> createPayment({
    required String rentalId,
    required String bookingId,
    required String userId,
    required String vendorId,
    required String type, // 'dp' | 'pelunasan' | 'denda' | 'deposit_kembali' | 'biaya_antar'
    required int amount,
    String? notes,
  }) async {
    return RentalHiveService.createPayment(
      rentalId: rentalId,
      bookingId: bookingId,
      userId: userId,
      vendorId: vendorId,
      type: type,
      amount: amount,
      notes: notes,
    );
  }

  // Get pending payments for admin/vendor
  static Future<List<Payment>> getPendingPayments({String? vendorId}) async {
    return RentalHiveService.getPendingPayments(vendorId: vendorId);
  }

  // Generate struk (return data untuk PDF)
  static Map<String, dynamic> generateReceiptData(Payment payment) {
    return RentalHiveService.generateReceiptData(payment);
  }
}