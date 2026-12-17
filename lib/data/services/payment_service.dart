// lib/data/services/payment_service.dart
//
// Payment service menggunakan mock data (bukan API Mola).
// Mola API tidak punya endpoint pembayaran, jadi pakai mock lokal.

import '../../data/mock/booking_mock.dart';
import '../../data/services/vendor_service.dart';
import '../../data/models/payment.dart';

class PaymentService {
  // Get payments for a rental
  static Future<List<Payment>> getPaymentsByRental(String rentalId) async {
    await Future.delayed(const Duration(milliseconds: 200));
    return mockPayments.where((p) => p.rentalId == rentalId).toList();
  }

  // Get payments for a booking
  static Future<List<Payment>> getPaymentsByBooking(String bookingId) async {
    await Future.delayed(const Duration(milliseconds: 200));
    return mockPayments.where((p) => p.bookingId == bookingId).toList();
  }

  // Get payments by user
  static Future<List<Payment>> getPaymentsByUser(String userId) async {
    await Future.delayed(const Duration(milliseconds: 200));
    return mockPayments.where((p) => p.userId == userId).toList();
  }

  // Get payments by vendor
  static Future<List<Payment>> getPaymentsByVendor(String vendorId) async {
    await Future.delayed(const Duration(milliseconds: 200));
    return mockPayments.where((p) => p.vendorId == vendorId).toList();
  }

  // Get single payment
  static Future<Payment?> getPaymentById(String id) async {
    await Future.delayed(const Duration(milliseconds: 100));
    try {
      return mockPayments.firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }

  // Upload bukti pembayaran (mock - simpan URL)
  static Future<Payment> uploadProof({
    required String paymentId,
    required String proofUrl,
  }) async {
    await Future.delayed(const Duration(milliseconds: 500));
    
    final payment = await getPaymentById(paymentId);
    if (payment == null) throw Exception('Payment tidak ditemukan');
    
    final updated = payment.copyWith(
      proofUrl: proofUrl,
      status: 'pending', // Menunggu verifikasi admin
    );
    
    final index = mockPayments.indexWhere((p) => p.id == paymentId);
    if (index != -1) {
      mockPayments[index] = updated;
    }
    
    return updated;
  }

  // Verifikasi pembayaran (Admin/Vendor)
  static Future<Payment> verifyPayment({
    required String paymentId,
    required bool approved,
    required String verifiedBy,
    String? notes,
  }) async {
    await Future.delayed(const Duration(milliseconds: 300));

    final payment = await getPaymentById(paymentId);
    if (payment == null) throw Exception('Payment tidak ditemukan');

    final updated = payment.copyWith(
      status: approved ? 'verified' : 'rejected',
      verifiedAt: DateTime.now().toIso8601String(),
      verifiedBy: verifiedBy,
      notes: notes ?? payment.notes,
    );
    
    final index = mockPayments.indexWhere((p) => p.id == paymentId);
    if (index != -1) {
      mockPayments[index] = updated;
    }
    
    // Jika DP/pelunasan verified, update rental totalPaid
    if (approved &&
        !payment.isVerified &&
        (payment.type == 'dp' || payment.type == 'pelunasan')) {
      final rental = await getRentalById(payment.rentalId ?? '');
      if (rental != null) {
        final rentalIndex = mockRentals.indexWhere((r) => r.id == rental.id);
        if (rentalIndex != -1) {
          mockRentals[rentalIndex] = rental.copyWith(
            totalPaid: rental.totalPaid + payment.amount,
            updatedAt: DateTime.now().toIso8601String(),
          );
        }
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
    await Future.delayed(const Duration(milliseconds: 200));
    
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
    
    mockPayments.add(payment);
    return payment;
  }

  // Get pending payments for admin/vendor
  static Future<List<Payment>> getPendingPayments({String? vendorId}) async {
    await Future.delayed(const Duration(milliseconds: 200));
    var payments = mockPayments.where((p) => p.status == 'pending').toList();
    if (vendorId != null) {
      payments = payments.where((p) => p.vendorId == vendorId).toList();
    }
    return payments;
  }

  // Generate struk (return data untuk PDF)
  static Map<String, dynamic> generateReceiptData(Payment payment) {
    final rental = payment.rentalId != null ? getRentalById(payment.rentalId!) : null;
    final booking = payment.bookingId != null ? getBookingById(payment.bookingId!) : null;
    final vendor = payment.vendorId != null ? VendorService.vendorById(payment.vendorId!) : null;
    
    return {
      'payment': payment.toJson(),
      'rental': rental?.toJson(),
      'booking': booking?.toJson(),
      'vendor': vendor?.toJson(),
      'generatedAt': DateTime.now().toIso8601String(),
    };
  }
}