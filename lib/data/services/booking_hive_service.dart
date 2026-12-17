import 'package:hive_flutter/hive_flutter.dart';
import '../models/booking.dart';
import '../models/rental.dart';

class BookingHiveService {
  static const String _bookingsBoxName = 'bookings';
  static const String _rentalsBoxName = 'rentals';

  static Future<void> init() async {
    if (!Hive.isBoxOpen(_bookingsBoxName)) {
      await Hive.openBox(_bookingsBoxName);
    }
    if (!Hive.isBoxOpen(_rentalsBoxName)) {
      await Hive.openBox(_rentalsBoxName);
    }
  }

  static Box get _bookingsBox => Hive.box(_bookingsBoxName);
  static Box get _rentalsBox => Hive.box(_rentalsBoxName);

  // Helper: Vendor → Map yang isinya tipe dasar saja
  static Map<String, dynamic> _bookingToMap(Booking booking) => booking.toJson();
  static Booking _mapToBooking(Map<String, dynamic> map) => Booking.fromJson(map);
  static Map<String, dynamic> _rentalToMap(Rental rental) => rental.toJson();
  static Rental _mapToRental(Map<String, dynamic> map) => Rental.fromJson(map);

  // ===========================================================================
  // Booking CRUD
  // ===========================================================================

  static Future<void> saveBooking(Booking booking) async {
    await _bookingsBox.put(booking.id, _bookingToMap(booking));
  }

  static Future<void> saveBookings(List<Booking> bookings) async {
    await _bookingsBox.putAll({for (final b in bookings) b.id: _bookingToMap(b)});
  }

  static Booking? getBooking(String id) {
    final raw = _bookingsBox.get(id);
    if (raw == null) return null;
    return _mapToBooking(Map<String, dynamic>.from(raw));
  }

  static List<Booking> getAllBookings() {
    return _bookingsBox.values
        .map((raw) => _mapToBooking(Map<String, dynamic>.from(raw)))
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  static List<Booking> getBookingsByUser(String userId) {
    return _bookingsBox.values
        .map((raw) => _mapToBooking(Map<String, dynamic>.from(raw)))
        .where((b) => b.userId == userId)
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  static List<Booking> getBookingsByVendor(String vendorId) {
    return _bookingsBox.values
        .map((raw) => _mapToBooking(Map<String, dynamic>.from(raw)))
        .where((b) => b.vendorId == vendorId)
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  static List<Booking> getBookingsByProduct(String productId) {
    return _bookingsBox.values
        .map((raw) => _mapToBooking(Map<String, dynamic>.from(raw)))
        .where((b) => b.productId == productId)
        .toList();
  }

  static Future<void> deleteBooking(String id) async {
    await _bookingsBox.delete(id);
  }

  static Future<void> clearAllBookings() async {
    await _bookingsBox.clear();
  }

  // ===========================================================================
  // Rental CRUD
  // ===========================================================================

  static Future<void> saveRental(Rental rental) async {
    await _rentalsBox.put(rental.id, _rentalToMap(rental));
  }

  static Future<void> saveRentals(List<Rental> rentals) async {
    await _rentalsBox.putAll({for (final r in rentals) r.id: _rentalToMap(r)});
  }

  static Rental? getRental(String id) {
    final raw = _rentalsBox.get(id);
    if (raw == null) return null;
    return _mapToRental(Map<String, dynamic>.from(raw));
  }

  static List<Rental> getAllRentals() {
    return _rentalsBox.values
        .map((raw) => _mapToRental(Map<String, dynamic>.from(raw)))
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  static List<Rental> getRentalsByUser(String userId) {
    return _rentalsBox.values
        .map((raw) => _mapToRental(Map<String, dynamic>.from(raw)))
        .where((r) => r.userId == userId)
        .toList()
      ..sort((a, b) => b.startDate.compareTo(a.startDate));
  }

  static List<Rental> getRentalsByVendor(String vendorId) {
    return _rentalsBox.values
        .map((raw) => _mapToRental(Map<String, dynamic>.from(raw)))
        .where((r) => r.vendorId == vendorId)
        .toList()
      ..sort((a, b) => b.startDate.compareTo(a.startDate));
  }

  static List<Rental> getActiveRentalsByVendor(String vendorId) {
    return _rentalsBox.values
        .map((raw) => _mapToRental(Map<String, dynamic>.from(raw)))
        .where((r) => r.vendorId == vendorId && r.status == 'aktif')
        .toList();
  }

  static Rental? getRentalByBookingId(String bookingId) {
    try {
      return _rentalsBox.values
          .map((raw) => _mapToRental(Map<String, dynamic>.from(raw)))
          .firstWhere((r) => r.bookingId == bookingId);
    } catch (_) {
      return null;
    }
  }

  static Future<void> deleteRental(String id) async {
    await _rentalsBox.delete(id);
  }

  static Future<void> clearAllRentals() async {
    await _rentalsBox.clear();
  }

  // ===========================================================================
  // Migration dari mock data (dipanggil sekali saat first run)
  // ===========================================================================

  static Future<void> migrateFromMock({
    required List<Booking> mockBookings,
    required List<Rental> mockRentals,
  }) async {
    // Hanya migrasi kalau box masih kosong
    if (_bookingsBox.isNotEmpty || _rentalsBox.isNotEmpty) return;

    await saveBookings(mockBookings);
    await saveRentals(mockRentals);
  }
}