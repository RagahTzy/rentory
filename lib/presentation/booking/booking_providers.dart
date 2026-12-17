// lib/presentation/booking/booking_providers.dart
//
// Semua data booking dari Hive (BookingService → RentalHiveService), tempat
// yang sama dengan yang ditulis saat Buat Booking. Dulu dibaca dari
// booking_mock (in-memory) → booking baru tidak pernah muncul di daftar.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/auth/auth_state.dart';
import '../../data/models/booking.dart';
import '../../data/models/payment.dart';
import '../../data/providers/payment_providers.dart';
import '../../data/services/booking_service.dart';
import '../../data/services/payment_service.dart';
import '../rental/rental_providers.dart';

final myBookingsProvider = FutureProvider<List<Booking>>((ref) async {
  final authState = ref.watch(authStateProvider);
  final userId = authState.maybeWhen(
    authenticated: (user, _) => user.id,
    orElse: () => null,
  );
  if (userId == null) return const [];
  return BookingService.getBookingsByUser(userId);
});

final bookingDetailProvider = FutureProvider.family<Booking?, String>((ref, bookingId) async {
  return BookingService.getBookingById(bookingId);
});

/// Booking masuk ke satu toko. vendorId selalu dari currentVendorProvider.
final vendorBookingsProvider = FutureProvider.family<List<Booking>, String>((ref, vendorId) async {
  return BookingService.getBookingsByVendor(vendorId);
});

/// Pembayaran yang menunggu verifikasi di satu toko.
final vendorPendingPaymentListProvider = FutureProvider.family<List<Payment>, String>((ref, vendorId) async {
  return PaymentService.getPendingPayments(vendorId: vendorId);
});

/// Panggil setelah booking/sewa/pembayaran berubah supaya semua layar ikut segar.
void invalidateBookingData(dynamic ref) {
  ref.invalidate(myBookingsProvider);
  ref.invalidate(bookingDetailProvider);
  ref.invalidate(vendorBookingsProvider);
  ref.invalidate(vendorPendingPaymentListProvider);
  ref.invalidate(myRentalsProvider);
  ref.invalidate(rentalDetailProvider);
  ref.invalidate(vendorRentalsProvider);
  ref.invalidate(activeRentalsByVendorProvider);
  ref.invalidate(myPaymentsProvider);
  ref.invalidate(vendorPaymentsProvider);
  ref.invalidate(vendorPendingPaymentsProvider);
  ref.invalidate(pendingPaymentsProvider);
  ref.invalidate(paymentsByBookingProvider);
  ref.invalidate(paymentsByRentalProvider);
}
