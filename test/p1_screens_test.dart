// Layar P1: Kelola Booking, Transaksi Sewa, Sewa Saya, Kelola Produk.
// Dicek tampil dengan data, tanpa overflow di HP kecil & teks diperbesar.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:rentory/core/constants/app_constants.dart';
import 'package:rentory/core/theme/app_theme.dart';
import 'package:rentory/data/mock/vendor_mock.dart';
import 'package:rentory/data/models/booking.dart';
import 'package:rentory/data/models/product.dart';
import 'package:rentory/data/models/rental.dart';
import 'package:rentory/data/providers/booking_providers.dart';
import 'package:rentory/data/providers/vendor_providers.dart';
import 'package:rentory/data/services/product_service.dart';
import 'package:rentory/presentation/rental/my_rentals_screen.dart';
import 'package:rentory/presentation/vendor/vendor_bookings_screen.dart';
import 'package:rentory/presentation/vendor/vendor_products_screen.dart';
import 'package:rentory/presentation/vendor/vendor_rentals_screen.dart';

import 'helpers/real_fonts.dart';

final _vendor = mockVendors.last; // Roda Bebas (vnd_004)
final _now = DateTime.now();
String _iso(int days) => DateTime(_now.year, _now.month, _now.day).add(Duration(days: days)).toIso8601String();

final _product = Product(
  id: '13',
  vendorId: _vendor.id,
  categoryId: '6',
  nama: 'Kipas Angin Berdiri Miyako 16 Inch dengan Nama yang Cukup Panjang',
  deskripsi: '-',
  foto: const [],
  hargaPerHari: 25000,
  hargaPerMinggu: 150000,
  stok: 3,
  status: AppConstants.statusTersedia,
  ratingRata: 0,
  totalReview: 0,
  createdAt: '',
);

Booking _booking(String id, String status, {String? notes, String pickup = AppConstants.opsiDiantar}) => Booking(
      id: id,
      userId: '72',
      vendorId: _vendor.id,
      productId: '13',
      qty: 2,
      startDate: _iso(2),
      endDate: _iso(5),
      status: status,
      pickupOption: pickup,
      deliveryFee: 15000,
      subtotal: 1250000,
      depositPercent: 30,
      depositAmount: 375000,
      totalPaid: 0,
      notes: notes,
      createdAt: _now.subtract(const Duration(hours: 3)).toIso8601String(),
      updatedAt: _now.toIso8601String(),
    );

Rental _rental(String id, {String? actualStart, String? actualEnd, String status = AppConstants.rentalAktif, int start = 2, int end = 5}) => Rental(
      id: id,
      bookingId: 'b_$id',
      userId: '72',
      vendorId: _vendor.id,
      productId: '13',
      qty: 1,
      startDate: _iso(start),
      endDate: _iso(end),
      actualStartDate: actualStart,
      actualEndDate: actualEnd,
      status: status,
      pickupOption: AppConstants.opsiAmbilDiToko,
      deliveryFee: 0,
      subtotal: 100000,
      depositAmount: 30000,
      totalPaid: 30000,
      createdAt: _now.toIso8601String(),
      updatedAt: _now.toIso8601String(),
    );

final _bookings = [
  _booking('b1', AppConstants.bookingMenunggu, notes: 'Tolong dibungkus rapi ya, untuk acara keluarga besar di rumah'),
  _booking('b2', AppConstants.bookingMenunggu, pickup: AppConstants.opsiAmbilDiToko),
  _booking('b3', AppConstants.bookingDitolak, notes: 'Ditolak: Barang sedang diservis'),
];

final _rentals = [
  _rental('r1'), // menunggu serah terima
  _rental('r2', actualStart: _iso(-3), start: -3, end: 2), // berjalan
  _rental('r3', actualStart: _iso(-6), start: -6, end: -2), // terlambat
  _rental('r4', actualStart: _iso(-10), actualEnd: _iso(-7), status: AppConstants.rentalSelesai, start: -10, end: -7),
];

Future<void> _pump(WidgetTester tester, Widget screen, Size size, double textScale) async {
  tester.view.physicalSize = size * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(ProviderScope(
    overrides: [
      currentVendorProvider.overrideWith((ref) async => _vendor),
      catalogProvider.overrideWith((ref) async => Catalog(products: [_product], categories: const [])),
      vendorBookingsProvider.overrideWith((ref) async => _bookings),
      vendorRentalsProvider.overrideWith((ref) async => _rentals),
      myRentalsProvider.overrideWith((ref) async => _rentals),
    ],
    child: MaterialApp(
      theme: AppTheme.lightTheme,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      home: screen,
    ),
  ));
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() async {
    await loadRealFonts();
    await initializeDateFormatting('id_ID', null);
  });

  const sizes = {'360x740': Size(360, 740), '412x915': Size(412, 915)};

  for (final MapEntry(key: name, value: size) in sizes.entries) {
    for (final scale in [1.0, 1.3]) {
      final tag = '[$name, teks x$scale]';

      testWidgets('Kelola Booking $tag', (tester) async {
        await _pump(tester, const VendorBookingsScreen(), size, scale);
        expect(find.text('Menunggu (2)'), findsOneWidget);
        expect(find.text('Konfirmasi'), findsNWidgets(2));
        expect(find.text('Penyewa #72'), findsWidgets);
        expect(tester.takeException(), isNull);

        await tester.tap(find.text('Riwayat'));
        await tester.pumpAndSettle();
        expect(find.text('Ditolak: Barang sedang diservis'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });

      testWidgets('Transaksi Sewa toko $tag', (tester) async {
        await _pump(tester, const VendorRentalsScreen(), size, scale);
        expect(find.text('Perlu Diserahkan (1)'), findsOneWidget);
        expect(find.text('Serahkan barang ke penyewa'), findsOneWidget);
        expect(tester.takeException(), isNull);

        await tester.tap(find.text('Sedang Disewa (2)'));
        await tester.pumpAndSettle();
        expect(find.text('Terlambat Kembali'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });

      testWidgets('Sewa Saya $tag', (tester) async {
        await _pump(tester, const MyRentalsScreen(), size, scale);
        expect(find.text('Aktif (3)'), findsOneWidget);
        expect(find.text('Penyewa #72'), findsNothing); // sisi penyewa tidak menampilkan ID dirinya
        expect(tester.takeException(), isNull);
      });

      testWidgets('Kelola Produk $tag', (tester) async {
        await _pump(tester, const VendorProductsScreen(), size, scale);
        expect(find.text('1 produk • 1 tersedia'), findsOneWidget);
        expect(find.text('Stok 3'), findsOneWidget);
        expect(find.byType(Switch), findsOneWidget);
        expect(tester.takeException(), isNull);

        await tester.tap(find.byTooltip('Ubah stok'));
        await tester.pumpAndSettle();
        expect(find.text('Ubah Stok Sewa'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }
}
