// lib/presentation/rental/rental_providers.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/auth/auth_state.dart';
import '../../data/models/rental.dart';
import '../../data/services/booking_service.dart';

final myRentalsProvider = FutureProvider<List<Rental>>((ref) async {
  final authState = ref.watch(authStateProvider);
  final userId = authState.maybeWhen(
    authenticated: (user, _) => user.id,
    orElse: () => null,
  );
  if (userId == null) return const [];
  return BookingService.getRentalsByUser(userId);
});

final rentalDetailProvider = FutureProvider.family<Rental?, String>((ref, rentalId) async {
  return BookingService.getRentalById(rentalId);
});

final vendorRentalsProvider = FutureProvider.family<List<Rental>, String>((ref, vendorId) async {
  return BookingService.getRentalsByVendor(vendorId);
});

final activeRentalsByVendorProvider = FutureProvider.family<List<Rental>, String>((ref, vendorId) async {
  return BookingService.getActiveRentalsByVendor(vendorId);
});
