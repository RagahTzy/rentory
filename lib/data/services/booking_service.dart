// lib/data/services/booking_service.dart
//
// Satu pintu untuk data booking & sewa (masih mock in-memory di
// booking_mock.dart — hilang saat app di-restart).
//
// Isolasi data (Key Design Decision #7): query & aksi pengusaha SELALU
// difilter `vendorId`, dan aksi pada booking milik toko lain ditolak di sini,
// bukan di UI.

import '../../core/constants/app_constants.dart';
import '../mock/booking_mock.dart' as mock;
import '../models/booking.dart';
import '../models/rental.dart';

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
      _newestFirst(mock.mockBookings.where((b) => b.userId == userId));

  /// Booking masuk ke toko, terbaru dulu.
  static List<Booking> bookingsByVendor(String vendorId) =>
      _newestFirst(mock.mockBookings.where((b) => b.vendorId == vendorId));

  /// Sewa milik penyewa, terbaru dulu.
  static List<Rental> rentalsByUser(String userId) =>
      _newestFirst(mock.mockRentals.where((r) => r.userId == userId));

  /// Sewa di toko, terbaru dulu.
  static List<Rental> rentalsByVendor(String vendorId) =>
      _newestFirst(mock.mockRentals.where((r) => r.vendorId == vendorId));

  /// Sewa yang dibuat dari booking ini (null jika belum dikonfirmasi).
  static Rental? rentalForBooking(String bookingId) {
    for (final r in mock.mockRentals) {
      if (r.bookingId == bookingId) return r;
    }
    return null;
  }

  // ===========================================================================
  // Aksi
  // ===========================================================================

  /// Penyewa mengajukan booking baru (status menunggu).
  static Future<Booking> create(Booking booking) async {
    await _latency();
    mock.mockBookings.add(booking);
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
    _replaceBooking(booking.copyWith(status: AppConstants.bookingDikonfirmasi, updatedAt: now));

    final rental = Rental(
      id: mock.generateRentalId(),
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
    mock.mockRentals.add(rental);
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
    _replaceBooking(updated);
    return updated;
  }

  // ===========================================================================
  // Internal
  // ===========================================================================

  static Booking _ownedBooking(String bookingId, String vendorId) {
    final booking = mock.getBookingById(bookingId);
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
    for (final b in mock.mockBookings) {
      if (b.id == booking.id || b.productId != booking.productId) continue;
      if (b.status != AppConstants.bookingDikonfirmasi) continue;
      final bStart = DateTime.parse(b.startDate);
      final bEnd = DateTime.parse(b.endDate);
      // Inklusif (sama dengan rentalDays): berbagi satu hari = bentrok.
      if (!start.isAfter(bEnd) && !end.isBefore(bStart)) total += b.qty;
    }
    return total;
  }

  static void _replaceBooking(Booking updated) {
    final i = mock.mockBookings.indexWhere((b) => b.id == updated.id);
    if (i >= 0) mock.mockBookings[i] = updated;
  }

  static List<T> _newestFirst<T>(Iterable<T> items) {
    final list = items.toList();
    String created(T x) => x is Booking ? x.createdAt : (x as Rental).createdAt;
    list.sort((a, b) => created(b).compareTo(created(a)));
    return list;
  }

  static Future<void> _latency() => Future<void>.delayed(const Duration(milliseconds: 300));
}
