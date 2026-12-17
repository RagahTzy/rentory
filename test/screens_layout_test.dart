// P3: semua layar utama di HP kecil (360 dp) dengan huruf 100% & 130%:
// tanpa overflow DAN tanpa kata yang terpotong per huruf.
//
// Tinggi 740 = layar HP sungguhan; tinggi 2400 = supaya isi di bawah lipatan
// ikut dirender (ListView hanya membangun yang terlihat) dan ikut dicek.

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:rentory/core/auth/auth_state.dart';
import 'package:rentory/core/constants/app_constants.dart';
import 'package:rentory/core/theme/app_theme.dart';
import 'package:rentory/data/mock/booking_mock.dart' as mock;
import 'package:rentory/data/mock/vendor_mock.dart';
import 'package:rentory/data/models/booking.dart';
import 'package:rentory/data/models/product.dart';
import 'package:rentory/data/models/rental.dart';
import 'package:rentory/data/models/user.dart';
import 'package:rentory/data/providers/vendor_providers.dart';
import 'package:rentory/data/services/product_service.dart';
import 'package:rentory/presentation/auth/login_screen.dart';
import 'package:rentory/presentation/auth/register_screen.dart';
import 'package:rentory/presentation/auth/vendor_register_screen.dart';
import 'package:rentory/presentation/booking/booking_create_screen.dart';
import 'package:rentory/presentation/booking/booking_detail_screen.dart';
import 'package:rentory/presentation/booking/my_bookings_screen.dart';
import 'package:rentory/presentation/home/home_screen.dart';
import 'package:rentory/presentation/product/product_detail_screen.dart';
import 'package:rentory/presentation/product/product_search_screen.dart';
import 'package:rentory/presentation/profile/profile_screen.dart';
import 'package:rentory/presentation/rental/extension_screen.dart';
import 'package:rentory/presentation/rental/handover_screen.dart';
import 'package:rentory/presentation/rental/my_rentals_screen.dart';
import 'package:rentory/presentation/rental/rental_detail_screen.dart';
import 'package:rentory/presentation/rental/return_screen.dart';
import 'package:rentory/presentation/vendor/store_profile_screen.dart';
import 'package:rentory/presentation/vendor/vendor_bookings_screen.dart';
import 'package:rentory/presentation/vendor/vendor_dashboard_screen.dart';
import 'package:rentory/presentation/vendor/vendor_products_screen.dart';
import 'package:rentory/presentation/vendor/vendor_rentals_screen.dart';

import 'helpers/layout_checks.dart';
import 'helpers/real_fonts.dart';

final _vendor = mockVendors.last; // Roda Bebas (vnd_004)

User _user({required bool owner}) => User(
      id: owner ? '76' : '72',
      email: 'uji@rentory.test',
      nama: owner ? 'Pemilik Roda Bebas' : 'Penyewa Uji Dengan Nama Panjang',
      noHp: '081234567890',
      role: owner ? AppConstants.rolePengusaha : AppConstants.rolePenyewa,
      isVerified: true,
      status: 'aktif',
      vendorId: owner ? _vendor.id : null,
    );

class _Renter extends AuthNotifier {
  @override
  AuthState build() => Authenticated(_user(owner: false));
}

class _Owner extends AuthNotifier {
  @override
  AuthState build() => Authenticated(_user(owner: true));
}

final _product = Product(
  id: '13',
  vendorId: _vendor.id,
  categoryId: '6',
  nama: 'Kipas Angin Berdiri Miyako 16 Inch Remote Control Pengatur Kecepatan',
  deskripsi: 'Kipas angin berdiri dengan remote, 3 kecepatan, timer 7 jam. Cocok untuk acara keluarga.',
  foto: const [],
  hargaPerHari: 25000,
  hargaPerMinggu: 150000,
  stok: 3,
  status: AppConstants.statusTersedia,
  aturanKhusus: 'Wajib dikembalikan dalam keadaan bersih',
  ratingRata: 0,
  totalReview: 0,
  createdAt: '',
);

final _today = DateUtils.dateOnly(DateTime.now());
String _iso(int d) => _today.add(Duration(days: d)).toIso8601String();

final _booking = Booking(
  id: 'bkg_layout',
  userId: '72',
  vendorId: _vendor.id,
  productId: '13',
  qty: 2,
  startDate: _iso(2),
  endDate: _iso(5),
  status: AppConstants.bookingMenunggu,
  pickupOption: AppConstants.opsiDiantar,
  deliveryAddress: 'Jl. Dago No. 123, Coblong, Kota Bandung',
  deliveryFee: 15000,
  subtotal: 200000,
  depositPercent: 30,
  depositAmount: 60000,
  totalPaid: 0,
  notes: 'Tolong dibungkus rapi ya, untuk acara keluarga besar',
  createdAt: _today.toIso8601String(),
  updatedAt: _today.toIso8601String(),
);

final _rental = Rental(
  id: 'rtl_layout',
  bookingId: 'bkg_layout_lama',
  userId: '72',
  vendorId: _vendor.id,
  productId: '13',
  qty: 1,
  startDate: _iso(-3),
  endDate: _iso(1), // segera kembali
  actualStartDate: _iso(-3),
  status: AppConstants.rentalAktif,
  pickupOption: AppConstants.opsiAmbilDiToko,
  deliveryFee: 0,
  subtotal: 125000,
  depositAmount: 37500,
  totalPaid: 37500,
  createdAt: _iso(-4),
  updatedAt: _iso(-3),
);

/// (nama, layar, login sebagai pemilik toko?)
final _screens = <(String, Widget, bool)>[
  ('Login', const LoginScreen(), false),
  ('Daftar', const RegisterScreen(), false),
  ('Daftar Toko', const VendorRegisterScreen(), false),
  ('Beranda', const HomeScreen(), false),
  ('Cari', const ProductSearchScreen(), false),
  ('Detail Produk', const ProductDetailScreen(productId: '13'), false),
  ('Buat Booking', const BookingCreateScreen(productId: '13'), false),
  ('Booking Saya', const MyBookingsScreen(), false),
  ('Detail Booking', const BookingDetailScreen(bookingId: 'bkg_layout'), false),
  ('Sewa Saya', const MyRentalsScreen(), false),
  ('Detail Sewa', const RentalDetailScreen(rentalId: 'rtl_layout'), false),
  ('Perpanjang', const ExtensionScreen(rentalId: 'rtl_layout'), false),
  ('Profil', const ProfileScreen(), false),
  ('Dashboard Toko', const VendorDashboardScreen(), true),
  ('Profil Toko', const StoreProfileScreen(), true),
  ('Kelola Booking', const VendorBookingsScreen(), true),
  ('Transaksi Sewa', const VendorRentalsScreen(), true),
  ('Kelola Produk', const VendorProductsScreen(), true),
  ('Serah Terima', const HandoverScreen(rentalId: 'rtl_layout'), true),
  ('Pengembalian', const ReturnScreen(rentalId: 'rtl_layout'), true),
];

void main() {
  late List<Booking> savedBookings;
  late List<Rental> savedRentals;

  setUpAll(() async {
    await loadRealFonts();
    await initializeDateFormatting('id_ID', null);
  });

  setUp(() {
    savedBookings = List.of(mock.mockBookings);
    savedRentals = List.of(mock.mockRentals);
    mock.mockBookings.add(_booking);
    mock.mockRentals.add(_rental);
  });

  tearDown(() {
    mock.mockBookings
      ..clear()
      ..addAll(savedBookings);
    mock.mockRentals
      ..clear()
      ..addAll(savedRentals);
  });

  for (final (name, screen, owner) in _screens) {
    for (final scale in [1.0, 1.3]) {
      for (final height in [740.0, 2400.0]) {
        testWidgets('$name [360x${height.toInt()}, huruf x$scale]', (tester) async {
          // Simpan rincian error layout (widget penyebab + baris kodenya) agar
          // pesan gagal test langsung menunjuk lokasinya.
          final details = <String>[];
          final original = FlutterError.onError;
          FlutterError.onError = (d) {
            details.add(const LineSplitter()
                .convert(d.toString())
                .where((l) => l.contains('overflowed') || l.contains('lib/'))
                .take(3)
                .join(' | '));
            original?.call(d);
          };
          addTearDown(() => FlutterError.onError = original);

          tester.view.physicalSize = Size(360, height) * 3;
          tester.view.devicePixelRatio = 3;
          addTearDown(tester.view.reset);

          await tester.pumpWidget(ProviderScope(
            overrides: [
              authStateProvider.overrideWith(owner ? _Owner.new : _Renter.new),
              currentVendorProvider.overrideWith((ref) async => owner ? _vendor : null),
              catalogProvider.overrideWith((ref) async => Catalog(products: [_product], categories: const [])),
              productDetailProvider.overrideWith((ref, id) async => _product),
            ],
            child: MaterialApp(
              theme: AppTheme.darkTheme,
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)),
                child: child!,
              ),
              home: screen,
            ),
          ));
          // Bukan pumpAndSettle: beberapa layar punya indikator berputar.
          for (var i = 0; i < 4; i++) {
            await tester.pump(const Duration(milliseconds: 500));
          }

          expect(tester.takeException(), isNull, reason: 'overflow/error layout di $name: ${details.join(' || ')}');
          expect(midWordBreaks(tester), isEmpty, reason: 'kata terpotong per huruf di $name');
        });
      }
    }
  }
}
