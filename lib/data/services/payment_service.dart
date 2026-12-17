// lib/data/services/payment_service.dart
//
// Payment service menggunakan Hive local storage.
// Mola API tidak punya endpoint pembayaran, jadi pakai Hive lokal.

import '../models/payment.dart';
import '../models/rental.dart';
import '../models/booking.dart';
import '../services/booking_hive_service.dart';
import '../services/payment_hive_service.dart';
import '../services/vendor_service.dart';
import '../../core/constants/app_constants.dart';

class PaymentService {
  // Get payments for a rental
  static Future<List<Payment>> getPaymentsByRental(String rentalId) async {
    await _latency();
    return PaymentHiveService.getPaymentsByRental(rentalId);
  }

  // Get payments for a booking
  static Future<List<Payment>> getPaymentsByBooking(String bookingId) async {
    await _latency();
    return PaymentHiveService.getPaymentsByBooking(bookingId);
  }

  // Get payments by user
  static Future<List<Payment>> getPaymentsByUser(String userId) async {
    await _latency();
    return PaymentHiveService.getPaymentsByUser(userId);
  }

  // Get payments by vendor
  static Future<List<Payment>> getPaymentsByVendor(String vendorId) async {
    await _latency();
    return PaymentHiveService.getPaymentsByVendor(vendorId);
  }

  // Get single payment
  static Future<Payment?> getPaymentById(String id) async {
    await _latency();
    return PaymentHiveService.getPayment(id);
  }

  // Upload bukti pembayaran (mock - simpan URL)
  static Future<Payment> uploadProof({
    required String paymentId,
    required String proofUrl,
  }) async {
    await _latency();

    final payment = await getPaymentById(paymentId);
    if (payment == null) throw Exception('Payment tidak ditemukan');

    final updated = payment.copyWith(
      proofUrl: proofUrl,
      status: 'pending', // Menunggu verifikasi vendor
    );

    await PaymentHiveService.savePayment(updated);
    return updated;
  }

  // Verifikasi pembayaran (Admin) - legacy, dipakai admin
  static Future<Payment> verifyPayment({
    required String paymentId,
    required bool approved,
    required String verifiedBy,
    String? notes,
  }) async {
    await _latency();

    final payment = await getPaymentById(paymentId);
    if (payment == null) throw Exception('Payment tidak ditemukan');

    // Untuk admin: tidak validasi vendorId, tapi tetap butuh bukti kalau approved
    if (approved && (payment.proofUrl == null || payment.proofUrl!.isEmpty)) {
      throw Exception('Tidak bisa verifikasi tanpa bukti transfer');
    }

    final updated = payment.copyWith(
      status: approved ? 'verified' : 'rejected',
      verifiedAt: DateTime.now().toIso8601String(),
      verifiedBy: verifiedBy,
      notes: notes ?? payment.notes,
    );

    await PaymentHiveService.savePayment(updated);

    // Jika DP/pelunasan verified, update rental totalPaid
    if (approved &&
        !payment.isVerified &&
        (payment.type == 'dp' || payment.type == 'pelunasan')) {
      final rental = await _getRentalById(payment.rentalId ?? '');
      if (rental != null) {
        final updatedRental = rental.copyWith(
          totalPaid: rental.totalPaid + payment.amount,
          updatedAt: DateTime.now().toIso8601String(),
        );
        await BookingHiveService.saveRental(updatedRental);
      }
    }

    return updated;
  }

  // Verifikasi pembayaran oleh VENDOR (hanya toko pemilik, butuh bukti)
  static Future<Payment> verifyPaymentByVendor({
    required String paymentId,
    required String vendorId,
    required bool approved,
    required String verifiedBy, // user.id dari auth
    String? notes,
  }) async {
    await _latency();

    final payment = await getPaymentById(paymentId);
    if (payment == null) throw Exception('Payment tidak ditemukan');

    // Validasi: payment harus milik vendor ini
    if (payment.vendorId != vendorId) {
      throw Exception('Pembayaran ini bukan milik toko Anda');
    }

    // Validasi: tidak bisa verifikasi kalau sudah diproses
    if (payment.status != 'pending') {
      throw Exception('Pembayaran ini sudah diproses sebelumnya');
    }

    // Validasi: approved wajib ada bukti
    if (approved && (payment.proofUrl == null || payment.proofUrl!.isEmpty)) {
      throw Exception('Tidak bisa verifikasi: penyewa belum upload bukti transfer');
    }

    // Validasi: tolak wajib ada alasan
    if (!approved && (notes == null || notes.trim().isEmpty)) {
      throw Exception('Alasan penolakan wajib diisi');
    }

    final updated = payment.copyWith(
      status: approved ? 'verified' : 'rejected',
      verifiedAt: DateTime.now().toIso8601String(),
      verifiedBy: verifiedBy,
      notes: notes ?? payment.notes,
    );

    await PaymentHiveService.savePayment(updated);

    // Jika DP/pelunasan verified, update rental totalPaid
    if (approved &&
        !payment.isVerified &&
        (payment.type == 'dp' || payment.type == 'pelunasan')) {
      final rental = await _getRentalById(payment.rentalId ?? '');
      if (rental != null) {
        final updatedRental = rental.copyWith(
          totalPaid: rental.totalPaid + payment.amount,
          updatedAt: DateTime.now().toIso8601String(),
        );
        await BookingHiveService.saveRental(updatedRental);
      }
    }

    return updated;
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
    await _latency();

    final payment = Payment(
      id: 'pay_${DateTime.now().millisecondsSinceEpoch}',
      rentalId: rentalId,
      bookingId: bookingId,
      userId: userId,
      vendorId: vendorId,
      type: type,
      amount: amount,
      status: 'pending',
      proofUrl: null,
      verifiedAt: null,
      verifiedBy: null,
      notes: notes ?? '',
      createdAt: DateTime.now().toIso8601String(),
    );

    await PaymentHiveService.savePayment(payment);
    return payment;
  }

  // Get pending payments for admin/vendor
  static Future<List<Payment>> getPendingPayments({String? vendorId}) async {
    await _latency();
    return PaymentHiveService.getPendingPayments(vendorId: vendorId);
  }

  // Generate struk (return data untuk PDF)
  static Future<Map<String, dynamic>> generateReceiptData(Payment payment) async {
    final rental = payment.rentalId != null ? await _getRentalById(payment.rentalId!) : null;
    final booking = payment.bookingId != null ? await _getBookingById(payment.bookingId!) : null;
    final vendor = payment.vendorId != null ? await VendorService.findByUserId(payment.vendorId!) : null;

    return {
      'payment': payment.toJson(),
      'rental': rental?.toJson(),
      'booking': booking?.toJson(),
      'vendor': vendor?.toJson(),
      'generatedAt': DateTime.now().toIso8601String(),
    };
  }

  // Internal helpers
  static Future<Rental?> _getRentalById(String id) async {
    await _latency();
    return BookingHiveService.getRental(id);
  }

  static Future<Booking?> _getBookingById(String id) async {
    await _latency();
    return BookingHiveService.getBooking(id);
  }

  // Migration helper (dipanggil sekali di first run)
  static Future<void> migrateFromMock(List<Payment> mockPayments) async {
    await PaymentHiveService.migrateFromMock(mockPayments);
  }

  static Future<void> _latency() => Future<void>.delayed(const Duration(milliseconds: 200));
}