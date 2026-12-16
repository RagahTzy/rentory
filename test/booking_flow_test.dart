// Alur P1: booking → konfirmasi/tolak toko → sewa, isolasi vendor, cek stok,
// dan stok sewa lokal (ProductStockService).

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:rentory/core/constants/app_constants.dart';
import 'package:rentory/data/mock/booking_mock.dart' as mock;
import 'package:rentory/data/models/booking.dart';
import 'package:rentory/data/models/product.dart';
import 'package:rentory/data/models/rental.dart';
import 'package:rentory/data/services/booking_service.dart';
import 'package:rentory/data/services/product_stock_service.dart';
import 'package:rentory/presentation/shared/rental_widgets.dart';

final _day0 = DateTime(2030, 1, 10);

Booking _booking(String id, {String vendorId = 'vnd_t1', String productId = 'p1', int startOffset = 0, int days = 3, int qty = 1, String status = AppConstants.bookingMenunggu}) {
  final start = _day0.add(Duration(days: startOffset));
  return Booking(
    id: id,
    userId: 'u1',
    vendorId: vendorId,
    productId: productId,
    qty: qty,
    startDate: start.toIso8601String(),
    endDate: start.add(Duration(days: days - 1)).toIso8601String(),
    status: status,
    pickupOption: AppConstants.opsiAmbilDiToko,
    deliveryFee: 0,
    subtotal: 100000,
    depositPercent: 30,
    depositAmount: 30000,
    totalPaid: 0,
    createdAt: '2030-01-01T00:00:00.000',
    updatedAt: '2030-01-01T00:00:00.000',
  );
}

Product _product({String id = 'p1', String vendorId = 'vnd_t1', int stok = 1, String status = AppConstants.statusTersedia}) => Product(
      id: id,
      vendorId: vendorId,
      categoryId: '1',
      nama: 'Kamera Uji',
      deskripsi: '-',
      foto: const [],
      hargaPerHari: 50000,
      hargaPerMinggu: 300000,
      stok: stok,
      status: status,
      ratingRata: 0,
      totalReview: 0,
      createdAt: '',
    );

void main() {
  late List<Booking> savedBookings;
  late List<Rental> savedRentals;

  setUp(() {
    savedBookings = List.of(mock.mockBookings);
    savedRentals = List.of(mock.mockRentals);
    mock.mockBookings.clear();
    mock.mockRentals.clear();
  });

  tearDown(() {
    mock.mockBookings
      ..clear()
      ..addAll(savedBookings);
    mock.mockRentals
      ..clear()
      ..addAll(savedRentals);
  });

  group('BookingService', () {
    test('query toko hanya mengembalikan booking/sewa toko itu', () {
      mock.mockBookings.addAll([_booking('a'), _booking('b', vendorId: 'vnd_t2')]);
      expect(BookingService.bookingsByVendor('vnd_t1').map((b) => b.id), ['a']);
      expect(BookingService.bookingsByVendor('vnd_t2').map((b) => b.id), ['b']);
    });

    test('konfirmasi → booking dikonfirmasi + sewa dibuat (belum serah terima)', () async {
      mock.mockBookings.add(_booking('a'));
      final rental = await BookingService.confirm(bookingId: 'a', vendorId: 'vnd_t1', stok: 1);

      expect(mock.getBookingById('a')!.status, AppConstants.bookingDikonfirmasi);
      expect(rental.bookingId, 'a');
      expect(rental.status, AppConstants.rentalAktif);
      expect(rental.actualStartDate, isNull);
      expect(BookingService.rentalForBooking('a')?.id, rental.id);
      expect(rentalStage(rental), RentalStage.menungguSerahTerima);
      expect(BookingService.rentalsByUser('u1').single.id, rental.id);
    });

    test('toko lain tidak bisa konfirmasi/tolak', () async {
      mock.mockBookings.add(_booking('a'));
      await expectLater(
        BookingService.confirm(bookingId: 'a', vendorId: 'vnd_t2'),
        throwsA(isA<BookingException>().having((e) => e.message, 'message', contains('bukan milik toko'))),
      );
      await expectLater(BookingService.reject(bookingId: 'a', vendorId: 'vnd_t2', reason: 'x'), throwsA(isA<BookingException>()));
      expect(mock.getBookingById('a')!.status, AppConstants.bookingMenunggu);
      expect(mock.mockRentals, isEmpty);
    });

    test('tolak wajib alasan; alasan disimpan untuk penyewa', () async {
      mock.mockBookings.add(_booking('a'));
      await expectLater(BookingService.reject(bookingId: 'a', vendorId: 'vnd_t1', reason: '   '), throwsA(isA<BookingException>()));

      await BookingService.reject(bookingId: 'a', vendorId: 'vnd_t1', reason: 'Barang sedang servis');
      final b = mock.getBookingById('a')!;
      expect(b.status, AppConstants.bookingDitolak);
      expect(b.notes, 'Ditolak: Barang sedang servis');
      expect(mock.mockRentals, isEmpty);
    });

    test('booking yang sudah diproses tidak bisa diproses lagi', () async {
      mock.mockBookings.add(_booking('a'));
      await BookingService.confirm(bookingId: 'a', vendorId: 'vnd_t1');
      await expectLater(BookingService.confirm(bookingId: 'a', vendorId: 'vnd_t1'), throwsA(isA<BookingException>()));
      await expectLater(BookingService.reject(bookingId: 'a', vendorId: 'vnd_t1', reason: 'x'), throwsA(isA<BookingException>()));
      expect(mock.mockRentals, hasLength(1));
    });

    test('stok 1: booking kedua yang berbagi satu hari ditolak saat konfirmasi', () async {
      // a: 10–12 Jan, b: 12–14 Jan (sama-sama memakai tanggal 12).
      mock.mockBookings.addAll([_booking('a'), _booking('b', startOffset: 2)]);
      await BookingService.confirm(bookingId: 'a', vendorId: 'vnd_t1', stok: 1);
      await expectLater(
        BookingService.confirm(bookingId: 'b', vendorId: 'vnd_t1', stok: 1),
        throwsA(isA<BookingException>().having((e) => e.message, 'message', contains('Stok tidak cukup'))),
      );
      // Stok 2 cukup untuk keduanya.
      await BookingService.confirm(bookingId: 'b', vendorId: 'vnd_t1', stok: 2);
      expect(mock.mockRentals, hasLength(2));
    });
  });

  group('isProductAvailable', () {
    test('menghitung booking menunggu & dikonfirmasi yang bentrok (inklusif)', () {
      mock.mockBookings.add(_booking('a')); // 10–12 Jan, menunggu
      final p = _product(stok: 1);
      // Mulai tepat di hari terakhir booking a → bentrok.
      expect(mock.isProductAvailable('p1', _day0.add(const Duration(days: 2)), _day0.add(const Duration(days: 4)), product: p), isFalse);
      // Mulai sehari setelahnya → aman.
      expect(mock.isProductAvailable('p1', _day0.add(const Duration(days: 3)), _day0.add(const Duration(days: 4)), product: p), isTrue);
      // Stok 2 → masih ada satu unit.
      expect(mock.isProductAvailable('p1', _day0, _day0.add(const Duration(days: 1)), product: _product(stok: 2)), isTrue);
    });

    test('booking ditolak/dibatalkan tidak memakan stok', () {
      mock.mockBookings.addAll([
        _booking('a', status: AppConstants.bookingDitolak),
        _booking('b', status: AppConstants.bookingDibatalkan),
      ]);
      expect(mock.isProductAvailable('p1', _day0, _day0.add(const Duration(days: 1)), product: _product(stok: 1)), isTrue);
    });
  });

  group('ProductStockService', () {
    late Directory dir;

    setUp(() async {
      dir = await Directory.systemTemp.createTemp('rentory_stock_');
      Hive.init(dir.path);
    });

    tearDown(() async {
      await Hive.close();
      await dir.delete(recursive: true);
    });

    test('tanpa box terbuka, produk API dipakai apa adanya', () {
      final p = _product(stok: 4);
      expect(ProductStockService.apply(p), p);
    });

    test('pemilik mengatur stok & tersedia; reset kembali ke API', () async {
      await ProductStockService.openBox();
      final p = _product(stok: 4);

      await ProductStockService.save(vendorId: 'vnd_t1', product: p, stok: 2, aktif: true);
      expect(ProductStockService.apply(p).stok, 2);
      expect(ProductStockService.apply(p).isAvailable, isTrue);

      await ProductStockService.save(vendorId: 'vnd_t1', product: p, stok: 2, aktif: false);
      expect(ProductStockService.apply(p).status, AppConstants.statusNonaktif);
      expect(ProductStockService.apply(p).isAvailable, isFalse);

      await ProductStockService.save(vendorId: 'vnd_t1', product: p, stok: 0, aktif: true);
      expect(ProductStockService.apply(p).isAvailable, isFalse);

      await ProductStockService.reset(vendorId: 'vnd_t1', product: p);
      expect(ProductStockService.apply(p), p);
    });

    test('toko lain tidak bisa mengubah stok; stok negatif ditolak', () async {
      await ProductStockService.openBox();
      final p = _product();
      await expectLater(
        ProductStockService.save(vendorId: 'vnd_t2', product: p, stok: 5, aktif: true),
        throwsA(isA<ProductStockException>()),
      );
      await expectLater(
        ProductStockService.save(vendorId: 'vnd_t1', product: p, stok: -1, aktif: true),
        throwsA(isA<ProductStockException>()),
      );
      expect(ProductStockService.settingFor(p.id), isNull);
      expect(ProductStockService.productsOfVendor([p, _product(id: 'p2', vendorId: 'vnd_t2')], 'vnd_t1').map((x) => x.id), ['p1']);
    });
  });
}
