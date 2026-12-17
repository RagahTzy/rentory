// lib/data/services/booking_service.dart
//
// Satu pintu untuk data booking & sewa (Hive local storage).
// Isolasi data (Key Design Decision #7): query & aksi pengusaha SELALU
// difilter `vendorId`, dan aksi pada booking milik toko lain ditolak di sini,
// bukan di UI.

import '../../core/constants/app_constants.dart';
import '../models/booking.dart';
import '../models/rental.dart';
import 'booking_hive_service.dart';

class BookingException implements Exception {
  final String message;
  const BookingException(this.message);
  @override
  String toString() => message;
}

class BookingService {
  // ===========================================================================
  // Query
  // ===========================================================================

  /// Booking milik penyewa, terbaru dulu.
  static List<Booking> bookingsByUser(String userId) =>
      BookingHiveService.getBookingsByUser(userId);

  /// Booking masuk ke toko, terbaru dulu.
  static List<Booking> bookingsByVendor(String vendorId) =>
      BookingHiveService.getBookingsByVendor(vendorId);

  /// Semua booking (admin).
  static List<Booking> allBookings() =>
      BookingHiveService.getAllBookings();

  /// Sewa milik penyewa, terbaru dulu.
  static List<Rental> rentalsByUser(String userId) =>
      BookingHiveService.getRentalsByUser(userId);

  /// Sewa di toko, terbaru dulu.
  static List<Rental> rentalsByVendor(String vendorId) =>
      BookingHiveService.getRentalsByVendor(vendorId);

  /// Semua sewa (admin).
  static List<Rental> allRentals() =>
      BookingHiveService.getAllRentals();

  /// Sewa yang dibuat dari booking ini (null jika belum dikonfirmasi).
  static Rental? rentalForBooking(String bookingId) =>
      BookingHiveService.getRentalByBookingId(bookingId);

  // ===========================================================================
  // Aksi
  // ===========================================================================

  /// Penyewa mengajukan booking baru (status menunggu).
  static Future<Booking> create(Booking booking) async {
    await _latency();
    await BookingHiveService.saveBooking(booking);
    return booking;
  }

  /// Pengusaha mengonfirmasi booking → booking `dikonfirmasi` dan SEWA dibuat
  /// (status aktif, `actualStartDate` kosong sampai serah terima).
  ///
  /// [stok] = stok produk; jika diisi, dicek supaya jumlah barang yang sudah
  /// dikonfirmasi di tanggal yang bertabrakan tidak melebihi stok.
  static Future<Rental> confirm({required String bookingId, required String vendorId, int? stok}) async {
    await _latency();
    final booking = _ownedBooking(bookingId, vendorId);
    if (booking.status != AppConstants.bookingMenunggu) {
      throw const BookingException('Booking ini sudah diproses sebelumnya');
    }

    if (stok != null) {
      final terpakai = _confirmedQtyOverlapping(booking);
      if (terpakai + booking.qty > stok) {
        throw BookingException(
          'Stok tidak cukup di tanggal tersebut: $terpakai dari $stok unit sudah dikonfirmasi untuk booking lain',
        );
      }
    }

    final now = DateTime.now().toIso8601String();
    final updatedBooking = booking.copyWith(status: AppConstants.bookingDikonfirmasi, updatedAt: now);
    await BookingHiveService.saveBooking(updatedBooking);

    final rental = Rental(
      id: 'rtl_${DateTime.now().millisecondsSinceEpoch}',
      bookingId: booking.id,
      userId: booking.userId,
      vendorId: booking.vendorId,
      productId: booking.productId,
      qty: booking.qty,
      startDate: booking.startDate,
      endDate: booking.endDate,
      status: AppConstants.rentalAktif,
      pickupOption: booking.pickupOption,
      deliveryAddress: booking.deliveryAddress,
      deliveryFee: booking.deliveryFee,
      subtotal: booking.subtotal,
      depositAmount: booking.depositAmount,
      totalPaid: booking.totalPaid,
      createdAt: now,
      updatedAt: now,
    );
    await BookingHiveService.saveRental(rental);
    return rental;
  }

  /// Pengusaha menolak booking (dengan alasan untuk penyewa).
  static Future<Booking> reject({required String bookingId, required String vendorId, required String reason}) async {
    await _latency();
    final booking = _ownedBooking(bookingId, vendorId);
    if (booking.status != AppConstants.bookingMenunggu) {
      throw const BookingException('Booking ini sudah diproses sebelumnya');
    }
    final alasan = reason.trim();
    if (alasan.isEmpty) throw const BookingException('Alasan penolakan wajib diisi');

    final updated = booking.copyWith(
      status: AppConstants.bookingDitolak,
      notes: 'Ditolak: $alasan',
      updatedAt: DateTime.now().toIso8601String(),
    );
    await BookingHiveService.saveBooking(updated);
    return updated;
  }

  /// Penyewa membatalkan booking (hanya kalau status menunggu atau dikonfirmasi).
  static Future<Booking> cancel({required String bookingId, required String userId}) async {
    await _latency();
    final booking = BookingHiveService.getBooking(bookingId);
    if (booking == null) throw const BookingException('Booking tidak ditemukan');
    if (booking.userId != userId) {
      throw const BookingException('Booking ini bukan milik Anda');
    }
    if (!booking.canCancel) {
      throw const BookingException('Booking tidak bisa dibatalkan pada status ini');
    }

    final updated = booking.copyWith(
      status: AppConstants.bookingDibatalkan,
      updatedAt: DateTime.now().toIso8601String(),
    );
    await BookingHiveService.saveBooking(updated);
    return updated;
  }

  // ===========================================================================
  // Internal
  // ===========================================================================

  static Booking _ownedBooking(String bookingId, String vendorId) {
    final booking = BookingHiveService.getBooking(bookingId);
    if (booking == null) throw const BookingException('Booking tidak ditemukan');
    if (booking.vendorId != vendorId) {
      throw const BookingException('Booking ini bukan milik toko Anda');
    }
    return booking;
  }

  static int _confirmedQtyOverlapping(Booking booking) {
    final start = DateTime.parse(booking.startDate);
    final end = DateTime.parse(booking.endDate);
    var total = 0;
    for (final b in BookingHiveService.getBookingsByProduct(booking.productId)) {
      if (b.id == booking.id || b.productId != booking.productId) continue;
      if (b.status != AppConstants.bookingDikonfirmasi) continue;
      final bStart = DateTime.parse(b.startDate);
      final bEnd = DateTime.parse(b.endDate);
      // Inklusif (sama dengan rentalDays): berbagi satu hari = bentrok.
      if (!start.isAfter(bEnd) && !end.isBefore(bStart)) total += b.qty;
    }
    return total;
  }

  static Future<void> _latency() => Future<void>.delayed(const Duration(milliseconds: 300));

  // ===========================================================================
  // Migration helper (dipanggil sekali di first run)
  // ===========================================================================

  static Future<void> migrateFromMock({
    required List<Booking> mockBookings,
    required List<Rental> mockRentals,
  }) async {
    await BookingHiveService.migrateFromMock(
      mockBookings: mockBookings,
      mockRentals: mockRentals,
    );
  }
}