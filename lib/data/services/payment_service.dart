// lib/data/services/payment_service.dart
//
// Payment service using Hive persistent storage (rental_hive_service.dart).
// Mola API tidak punya endpoint pembayaran, jadi pakai local storage Hive.

import 'dart:convert';

import 'rental_hive_service.dart';
import 'app_notify.dart';
import 'vendor_service.dart';
import '../../core/utils/format_utils.dart';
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
    String? notes,
  }) async {
    final payment = await RentalHiveService.uploadProof(
      paymentId: paymentId,
      proofUrl: proofUrl,
      notes: notes,
    );
    await AppNotify.vendorOwner(
      payment.vendorId,
      title: 'Bukti transfer masuk',
      body: 'Pembayaran ${payment.type.toUpperCase()} ${formatCurrency(payment.amount)} menunggu verifikasimu.',
      type: 'payment_pending',
      route: '/vendor/payments',
    );
    return payment;
  }

  // Verifikasi pembayaran (Admin only)
  static Future<Payment> verifyPayment({
    required String paymentId,
    required bool approved,
    String? adminNotes,
    String verifiedBy = 'admin',
  }) async {
    final payment = await RentalHiveService.verifyPayment(
      paymentId: paymentId,
      approved: approved,
      adminNotes: adminNotes,
      verifiedBy: verifiedBy,
    );
    await AppNotify.user(
      payment.userId,
      title: approved ? 'Pembayaran diterima' : 'Pembayaran ditolak',
      body: approved
          ? 'Pembayaran ${payment.type.toUpperCase()} ${formatCurrency(payment.amount)} sudah diverifikasi toko.'
          : 'Bukti pembayaranmu ditolak: ${adminNotes ?? '-'}. Silakan upload ulang.',
      type: approved ? 'payment_verified' : 'payment_rejected',
      referenceId: payment.bookingId,
      referenceType: payment.bookingId == null ? null : 'booking',
    );
    return payment;
  }

  // Create payment record (manual/admin)
  static Future<Payment> createPayment({
    String? rentalId,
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
    // Toko (nama, alamat, rekening) ikut di struk — dulu tidak pernah diisi.
    return {
      ...RentalHiveService.generateReceiptData(payment),
      // jsonEncode → map murni (toJson Vendor masih menyimpan objek BankAccount).
      'vendor': switch (VendorService.vendorById(payment.vendorId)) {
        final v? => jsonDecode(jsonEncode(v)) as Map<String, dynamic>,
        null => null,
      },
    };
  }
}