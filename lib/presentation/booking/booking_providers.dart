// lib/presentation/booking/booking_providers.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/auth/auth_state.dart';
import '../../data/mock/booking_mock.dart';
import '../../data/models/booking.dart';

final myBookingsProvider = FutureProvider<List<Booking>>((ref) async {
  await Future.delayed(const Duration(milliseconds: 300));
  final authState = ref.watch(authStateProvider);
  final userId = authState.maybeWhen(
    authenticated: (user, _) => user.id,
    orElse: () => '16',
  );
  return getBookingsByUser(userId);
});

final bookingDetailProvider = FutureProvider.family<Booking?, String>((ref, bookingId) async {
  await Future.delayed(const Duration(milliseconds: 200));
  return getBookingById(bookingId);
});
