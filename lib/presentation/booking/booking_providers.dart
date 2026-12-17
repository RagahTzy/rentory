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

final vendorBookingsProvider = FutureProvider.family<List<Booking>, String>((ref, vendorId) async {
  return BookingService.getBookingsByVendor(vendorId);
});

final vendorPendingPaymentListProvider = FutureProvider.family<List<Payment>, String>((ref, vendorId) async {
  return PaymentService.getPendingPayments(vendorId: vendorId);
});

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
