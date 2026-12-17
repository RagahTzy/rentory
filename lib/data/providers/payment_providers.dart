// lib/data/providers/payment_providers.dart
//
// Payment providers menggunakan PaymentService (mock).

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/auth/auth_state.dart';
import '../../data/models/payment.dart';
import '../../data/services/payment_service.dart';

// Payments untuk rental tertentu
final paymentsByRentalProvider = FutureProvider.family<List<Payment>, String>((ref, rentalId) async {
  return PaymentService.getPaymentsByRental(rentalId);
});

// Payments untuk booking tertentu
final paymentsByBookingProvider = FutureProvider.family<List<Payment>, String>((ref, bookingId) async {
  return PaymentService.getPaymentsByBooking(bookingId);
});

// Payments user login
final myPaymentsProvider = FutureProvider<List<Payment>>((ref) async {
  final auth = ref.watch(authStateProvider);
  if (auth is! Authenticated) return const [];
  return PaymentService.getPaymentsByUser(auth.user.id);
});

// Payments vendor
final vendorPaymentsProvider = FutureProvider.family<List<Payment>, String>((ref, vendorId) async {
  return PaymentService.getPaymentsByVendor(vendorId);
});

// Pending payments untuk admin
final pendingPaymentsProvider = FutureProvider<List<Payment>>((ref) async {
  return PaymentService.getPendingPayments();
});

// Pending payments untuk vendor (hanya yang sudah upload bukti)
final vendorPendingPaymentsProvider = FutureProvider.family<List<Payment>, String>((ref, vendorId) async {
  final payments = await PaymentService.getPendingPayments(vendorId: vendorId);
  return payments.where((p) => p.proofUrl != null && p.proofUrl!.isNotEmpty).toList();
});

// Verified payments untuk vendor
final vendorVerifiedPaymentsProvider = FutureProvider.family<List<Payment>, String>((ref, vendorId) async {
  final payments = await PaymentService.getPaymentsByVendor(vendorId);
  return payments.where((p) => p.status == 'verified').toList()
    ..sort((a, b) => (b.verifiedAt ?? '').compareTo(a.verifiedAt ?? ''));
});

// Rejected payments untuk vendor
final vendorRejectedPaymentsProvider = FutureProvider.family<List<Payment>, String>((ref, vendorId) async {
  final payments = await PaymentService.getPaymentsByVendor(vendorId);
  return payments.where((p) => p.status == 'rejected').toList()
    ..sort((a, b) => (b.verifiedAt ?? '').compareTo(a.verifiedAt ?? ''));
});

// Single payment detail
final paymentDetailProvider = FutureProvider.family<Payment?, String>((ref, paymentId) async {
  return PaymentService.getPaymentById(paymentId);
});

// Receipt data
final receiptDataProvider = FutureProvider.family<Map<String, dynamic>, String>((ref, paymentId) async {
  final payment = await PaymentService.getPaymentById(paymentId);
  if (payment == null) throw Exception('Payment not found');
  return PaymentService.generateReceiptData(payment);
});