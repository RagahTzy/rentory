// lib/data/mock/booking_mock.dart
//
// Data booking & rental MOCK (bukan dari API Mola).
// Digunakan untuk fase development sebelum backend rental tersedia.

import 'dart:math';

import '../../../data/models/booking.dart';
import '../../../data/models/rental.dart';
import '../../../data/models/payment.dart';
import '../../../data/models/product.dart';
import '../../../data/models/vendor.dart';
import '../../../core/constants/app_constants.dart';
import '../mock/vendor_mock.dart';

final List<Booking> mockBookings = [
  Booking(
    id: 'bkg_001',
    userId: '16', // avery.perez (penyewa)
    vendorId: 'vnd_001',
    productId: '3', // Smartphone Samsung Galaxy A15 (Elektronik → vnd_001)
    qty: 1,
    startDate: DateTime.now().add(const Duration(days: 2)).toIso8601String(),
    endDate: DateTime.now().add(const Duration(days: 5)).toIso8601String(),
    status: AppConstants.bookingMenunggu,
    pickupOption: AppConstants.opsiAmbilDiToko,
    deliveryAddress: null,
    deliveryFee: 0,
    subtotal: 300000, // 100k/hari * 3 hari
    depositPercent: 30,
    depositAmount: 90000,
    totalPaid: 90000,
    notes: 'Butuh untuk event prewedding',
    createdAt: DateTime.now().subtract(const Duration(days: 1)).toIso8601String(),
    updatedAt: DateTime.now().subtract(const Duration(days: 1)).toIso8601String(),
  ),
  Booking(
    id: 'bkg_002',
    userId: '16',
    vendorId: 'vnd_002',
    productId: '46', // Sepeda Gunung Polygon (Olahraga → vnd_002)
    qty: 2,
    startDate: DateTime.now().add(const Duration(days: 10)).toIso8601String(),
    endDate: DateTime.now().add(const Duration(days: 14)).toIso8601String(),
    status: AppConstants.bookingDikonfirmasi,
    pickupOption: AppConstants.opsiDiantar,
    deliveryAddress: 'Jl. Cihampelas No. 50, Bandung',
    deliveryFee: 25000,
    subtotal: 500000,
    depositPercent: 25,
    depositAmount: 125000,
    totalPaid: 150000,
    notes: 'Camping gunung',
    createdAt: DateTime.now().subtract(const Duration(days: 3)).toIso8601String(),
    updatedAt: DateTime.now().subtract(const Duration(days: 1)).toIso8601String(),
  ),
  Booking(
    id: 'bkg_003',
    userId: '16',
    vendorId: 'vnd_004',
    productId: '13', // Kipas Angin Meja (Peralatan Rumah → vnd_004)
    qty: 1,
    startDate: DateTime.now().subtract(const Duration(days: 2)).toIso8601String(),
    endDate: DateTime.now().add(const Duration(days: 1)).toIso8601String(),
    status: AppConstants.bookingDikonfirmasi,
    pickupOption: AppConstants.opsiAmbilDiToko,
    deliveryAddress: null,
    deliveryFee: 0,
    subtotal: 200000,
    depositPercent: 20,
    depositAmount: 40000,
    totalPaid: 40000,
    notes: '',
    createdAt: DateTime.now().subtract(const Duration(days: 5)).toIso8601String(),
    updatedAt: DateTime.now().subtract(const Duration(days: 2)).toIso8601String(),
  ),
];

final List<Rental> mockRentals = [
  Rental(
    id: 'rtl_001',
    bookingId: 'bkg_003',
    userId: '16',
    vendorId: 'vnd_004',
    productId: '13',
    qty: 1,
    startDate: DateTime.now().subtract(const Duration(days: 2)).toIso8601String(),
    endDate: DateTime.now().add(const Duration(days: 1)).toIso8601String(),
    actualStartDate: DateTime.now().subtract(const Duration(days: 2, hours: 2)).toIso8601String(),
    actualEndDate: null,
    status: AppConstants.rentalAktif,
    pickupOption: AppConstants.opsiAmbilDiToko,
    deliveryAddress: null,
    deliveryFee: 0,
    subtotal: 200000,
    depositAmount: 40000,
    totalPaid: 200000,
    lateFee: 0,
    damageFee: 0,
    notes: '',
    handoverPhotoUrl: null,
    returnPhotoUrl: null,
    createdAt: DateTime.now().subtract(const Duration(days: 2)).toIso8601String(),
    updatedAt: DateTime.now().subtract(const Duration(days: 2)).toIso8601String(),
  ),
];

final List<Payment> mockPayments = [
  Payment(
    id: 'pay_001',
    rentalId: null,
    bookingId: 'bkg_001',
    userId: '16',
    vendorId: 'vnd_001',
    type: AppConstants.paymentDP,
    amount: 90000,
    status: AppConstants.payPending,
    proofUrl: null,
    verifiedAt: null,
    verifiedBy: null,
    notes: 'DP Booking #bkg_001',
    createdAt: DateTime.now().subtract(const Duration(days: 1)).toIso8601String(),
  ),
  Payment(
    id: 'pay_002',
    rentalId: null,
    bookingId: 'bkg_002',
    userId: '16',
    vendorId: 'vnd_002',
    type: AppConstants.paymentDP,
    amount: 150000,
    status: AppConstants.payVerified,
    proofUrl: 'https://example.com/bukti1.jpg',
    verifiedAt: DateTime.now().subtract(const Duration(hours: 2)).toIso8601String(),
    verifiedBy: 'admin',
    notes: 'DP Booking #bkg_002',
    createdAt: DateTime.now().subtract(const Duration(days: 2)).toIso8601String(),
  ),
  Payment(
    id: 'pay_003',
    rentalId: 'rtl_001',
    bookingId: 'bkg_003',
    userId: '16',
    vendorId: 'vnd_004',
    type: AppConstants.paymentPelunasan,
    amount: 160000,
    status: AppConstants.payVerified,
    proofUrl: 'https://example.com/bukti2.jpg',
    verifiedAt: DateTime.now().subtract(const Duration(days: 1)).toIso8601String(),
    verifiedBy: 'admin',
    notes: 'Pelunasan Rental #rtl_001',
    createdAt: DateTime.now().subtract(const Duration(days: 2)).toIso8601String(),
  ),
];

// Helper functions
List<Booking> getBookingsByUser(String userId) =>
    mockBookings.where((b) => b.userId == userId).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

List<Booking> getBookingsByVendor(String vendorId) =>
    mockBookings.where((b) => b.vendorId == vendorId).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

List<Booking> getBookingsByProduct(String productId) =>
    mockBookings.where((b) => b.productId == productId).toList();

Booking? getBookingById(String id) {
  try {
    return mockBookings.firstWhere((b) => b.id == id);
  } catch (_) {
    return null;
  }
}

List<Rental> getRentalsByUser(String userId) =>
    mockRentals.where((r) => r.userId == userId).toList()
      ..sort((a, b) => b.startDate.compareTo(a.startDate));

List<Rental> getRentalsByVendor(String vendorId) =>
    mockRentals.where((r) => r.vendorId == vendorId).toList()
      ..sort((a, b) => b.startDate.compareTo(a.startDate));

List<Rental> getActiveRentalsByVendor(String vendorId) =>
    mockRentals.where((r) => r.vendorId == vendorId && r.status == AppConstants.rentalAktif).toList();

Rental? getRentalById(String id) {
  try {
    return mockRentals.firstWhere((r) => r.id == id);
  } catch (_) {
    return null;
  }
}

List<Payment> getPaymentsByBooking(String bookingId) =>
    mockPayments.where((p) => p.bookingId == bookingId).toList();

List<Payment> getPaymentsByRental(String rentalId) =>
    mockPayments.where((p) => p.rentalId == rentalId).toList();

List<Payment> getPaymentsByUser(String userId) =>
    mockPayments.where((p) => p.userId == userId).toList();

List<Payment> getPaymentsByVendor(String vendorId) =>
    mockPayments.where((p) => p.vendorId == vendorId).toList();

Payment? getPaymentById(String id) {
  try {
    return mockPayments.firstWhere((p) => p.id == id);
  } catch (_) {
    return null;
  }
}

/// Cek apakah produk tersedia di rentang tanggal: jumlah unit yang sudah
/// dipesan (booking menunggu/dikonfirmasi) yang tanggalnya bertabrakan +
/// [qty] tidak boleh melebihi stok. Booking ditolak/dibatalkan tidak dihitung.
/// (Dulu: SATU booking bertabrakan apa pun = tidak tersedia, termasuk yang
/// sudah ditolak, walau stok masih banyak.)
bool isProductAvailable(String productId, DateTime start, DateTime end, {int qty = 1, Product? product}) {
  if (product == null) return false;
  if (product.stok < qty) return false;

  var terpakai = 0;
  for (final booking in getBookingsByProduct(productId)) {
    if (booking.status != AppConstants.bookingMenunggu &&
        booking.status != AppConstants.bookingDikonfirmasi) {
      continue;
    }
    final bookingStart = DateTime.parse(booking.startDate);
    final bookingEnd = DateTime.parse(booking.endDate);
    // Inklusif: hari terakhir sewa A = hari pertama sewa B tetap bentrok.
    if (!start.isAfter(bookingEnd) && !end.isBefore(bookingStart)) terpakai += booking.qty;
  }
  return terpakai + qty <= product.stok;
}

/// Generate ID unik
String generateBookingId() => 'bkg_${DateTime.now().millisecondsSinceEpoch}${Random().nextInt(1000).toString().padLeft(3, '0')}';
String generateRentalId() => 'rtl_${DateTime.now().millisecondsSinceEpoch}${Random().nextInt(1000).toString().padLeft(3, '0')}';
String generatePaymentId() => 'pay_${DateTime.now().millisecondsSinceEpoch}${Random().nextInt(1000).toString().padLeft(3, '0')}';