// lib/data/services/payment_hive_service.dart
//
// Hive service untuk Payment (persistensi lokal).
// Data tidak hilang saat app ditutup.

import 'package:hive_flutter/hive_flutter.dart';
import '../models/payment.dart';

class PaymentHiveService {
  static const String _paymentsBoxName = 'payments';

  static Future<void> init() async {
    if (!Hive.isBoxOpen(_paymentsBoxName)) {
      await Hive.openBox<Payment>(_paymentsBoxName);
    }
  }

  static Box<Payment> get _paymentsBox => Hive.box<Payment>(_paymentsBoxName);

  // ===========================================================================
  // Payment CRUD
  // ===========================================================================

  static Future<void> savePayment(Payment payment) async {
    await _paymentsBox.put(payment.id, payment);
  }

  static Future<void> savePayments(List<Payment> payments) async {
    await _paymentsBox.putAll({for (final p in payments) p.id: p});
  }

  static Payment? getPayment(String id) {
    return _paymentsBox.get(id);
  }

  static List<Payment> getAllPayments() {
    return _paymentsBox.values.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  static List<Payment> getPaymentsByUser(String userId) {
    return _paymentsBox.values
        .where((p) => p.userId == userId)
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  static List<Payment> getPaymentsByVendor(String vendorId) {
    return _paymentsBox.values
        .where((p) => p.vendorId == vendorId)
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  static List<Payment> getPaymentsByBooking(String bookingId) {
    return _paymentsBox.values
        .where((p) => p.bookingId == bookingId)
        .toList();
  }

  static List<Payment> getPaymentsByRental(String rentalId) {
    return _paymentsBox.values
        .where((p) => p.rentalId == rentalId)
        .toList();
  }

  static List<Payment> getPendingPayments({String? vendorId}) {
    var payments = _paymentsBox.values.where((p) => p.status == 'pending').toList();
    if (vendorId != null) {
      payments = payments.where((p) => p.vendorId == vendorId).toList();
    }
    return payments..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  static Future<void> deletePayment(String id) async {
    await _paymentsBox.delete(id);
  }

  static Future<void> clearAllPayments() async {
    await _paymentsBox.clear();
  }

  // ===========================================================================
  // Migration dari mock data (dipanggil sekali saat first run)
  // ===========================================================================

  static Future<void> migrateFromMock(List<Payment> mockPayments) async {
    // Hanya migrasi kalau box masih kosong
    if (_paymentsBox.isNotEmpty) return;

    await savePayments(mockPayments);
  }
}