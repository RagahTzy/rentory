import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/auth/auth_state.dart';
import '../../data/models/payment.dart';
import '../../data/services/payment_service.dart';

final paymentsByRentalProvider = FutureProvider.family<List<Payment>, String>((ref, rentalId) async {
  return PaymentService.getPaymentsByRental(rentalId);
});

final paymentsByBookingProvider = FutureProvider.family<List<Payment>, String>((ref, bookingId) async {
  return PaymentService.getPaymentsByBooking(bookingId);
});

final myPaymentsProvider = FutureProvider<List<Payment>>((ref) async {
  final authState = ref.watch(authStateProvider);
  final userId = authState.maybeWhen(
    authenticated: (user, _) => user.id,
    orElse: () => null,
  );
  if (userId == null) return const [];
  return PaymentService.getPaymentsByUser(userId);
});

final vendorPaymentsProvider = FutureProvider.family<List<Payment>, String>((ref, vendorId) async {
  return PaymentService.getPaymentsByVendor(vendorId);
});

final pendingPaymentsProvider = FutureProvider<List<Payment>>((ref) async {
  return PaymentService.getPendingPayments();
});

final vendorPendingPaymentsProvider = FutureProvider.family<List<Payment>, String>((ref, vendorId) async {
  return PaymentService.getPendingPayments(vendorId: vendorId);
});

final paymentDetailProvider = FutureProvider.family<Payment?, String>((ref, paymentId) async {
  return PaymentService.getPaymentById(paymentId);
});

final receiptDataProvider = FutureProvider.family<Map<String, dynamic>, String>((ref, paymentId) async {
  final payment = await PaymentService.getPaymentById(paymentId);
  if (payment == null) throw Exception('Payment not found');
  return PaymentService.generateReceiptData(payment);
});
