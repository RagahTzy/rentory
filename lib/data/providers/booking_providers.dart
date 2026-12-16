// lib/data/providers/booking_providers.dart
//
// Booking & sewa milik user yang login / toko miliknya. userId & vendorId
// TIDAK pernah ditulis di UI: selalu dari auth state (Key Design Decision #7).
// Setelah mengubah data, panggil `invalidateBookingData(ref)`.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/auth/auth_state.dart';
import '../models/booking.dart';
import '../models/rental.dart';
import '../services/booking_service.dart';
import 'payment_providers.dart';
import 'vendor_providers.dart';

String? _userId(Ref ref) {
  final auth = ref.watch(authStateProvider);
  return auth is Authenticated ? auth.user.id : null;
}

/// Booking milik penyewa yang login.
final myBookingsProvider = FutureProvider<List<Booking>>((ref) async {
  final userId = _userId(ref);
  return userId == null ? const [] : BookingService.bookingsByUser(userId);
});

/// Sewa milik penyewa yang login.
final myRentalsProvider = FutureProvider<List<Rental>>((ref) async {
  final userId = _userId(ref);
  return userId == null ? const [] : BookingService.rentalsByUser(userId);
});

/// Booking masuk ke toko milik user yang login.
final vendorBookingsProvider = FutureProvider<List<Booking>>((ref) async {
  final vendor = await ref.watch(currentVendorProvider.future);
  return vendor == null ? const [] : BookingService.bookingsByVendor(vendor.id);
});

/// Sewa di toko milik user yang login.
final vendorRentalsProvider = FutureProvider<List<Rental>>((ref) async {
  final vendor = await ref.watch(currentVendorProvider.future);
  return vendor == null ? const [] : BookingService.rentalsByVendor(vendor.id);
});

/// Muat ulang semua daftar booking/sewa/pembayaran setelah ada perubahan.
void invalidateBookingData(WidgetRef ref) {
  ref.invalidate(myBookingsProvider);
  ref.invalidate(myRentalsProvider);
  ref.invalidate(vendorBookingsProvider);
  ref.invalidate(vendorRentalsProvider);
  ref.invalidate(myPaymentsProvider);
}
