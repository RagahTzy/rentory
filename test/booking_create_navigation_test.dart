// Regresi bug "kotak merah kosong" di Buat Booking:
// 1. Layar dibuka dengan context.go → context.pop() setelah booking tersimpan
//    melempar error → ditampilkan "Gagal membuat booking" padahal tersimpan.
// 2. Tema tanpa errorContainer → latar kotak = warna teks (tidak terbaca).

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:rentory/core/auth/auth_state.dart';
import 'package:rentory/core/constants/app_constants.dart';
import 'package:rentory/core/theme/app_theme.dart';
import 'package:rentory/data/mock/booking_mock.dart' as mock;
import 'package:rentory/data/models/booking.dart';
import 'package:rentory/data/models/product.dart';
import 'package:rentory/data/models/user.dart';
import 'package:rentory/data/services/product_service.dart';
import 'package:rentory/presentation/booking/booking_create_screen.dart';

import 'helpers/real_fonts.dart';

class _LoggedInRenter extends AuthNotifier {
  @override
  AuthState build() => const Authenticated(User(
        id: '72',
        email: 'penyewa@rentory.test',
        nama: 'Penyewa Uji',
        noHp: '081234567890',
        role: 'penyewa',
        isVerified: true,
        status: 'aktif',
      ));
}

const _product = Product(
  id: '13',
  vendorId: 'vnd_004',
  categoryId: '6',
  nama: 'Kipas Angin',
  deskripsi: '-',
  foto: [],
  hargaPerHari: 10000,
  hargaPerMinggu: 60000,
  stok: 20,
  status: AppConstants.statusTersedia,
  ratingRata: 0,
  totalReview: 0,
  createdAt: '',
);

GoRouter _router(String initial) => GoRouter(
      initialLocation: initial,
      routes: [
        GoRoute(
          path: '/product',
          builder: (context, _) => Scaffold(
            body: TextButton(
              onPressed: () => context.push('/booking/create/13'),
              child: const Text('Halaman Produk'),
            ),
          ),
        ),
        GoRoute(
          path: '/booking/create/:productId',
          builder: (_, state) => BookingCreateScreen(productId: state.pathParameters['productId']!),
        ),
        GoRoute(path: '/my-bookings', builder: (_, _) => const Scaffold(body: Text('Halaman Booking Saya'))),
      ],
    );

Future<void> _pumpApp(WidgetTester tester, GoRouter router) async {
  // HP kecil + huruf 130% (pengaturan aksesibilitas) → overflow ikut ketahuan.
  tester.view.physicalSize = const Size(360, 740) * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(ProviderScope(
    overrides: [
      authStateProvider.overrideWith(_LoggedInRenter.new),
      productDetailProvider.overrideWith((ref, id) async => _product),
    ],
    child: MaterialApp.router(
      theme: AppTheme.darkTheme,
      routerConfig: router,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: const TextScaler.linear(1.3)),
        child: child!,
      ),
    ),
  ));
  await tester.pumpAndSettle();
}

/// Pilih tanggal mulai & selesai (tanggal default dialog), lalu Ajukan Booking.
Future<void> _fillAndSubmit(WidgetTester tester) async {
  for (final label in ['Mulai', 'Selesai']) {
    await tester.tap(find.ancestor(of: find.text(label), matching: find.byType(InkWell)).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
  }
  await tester.ensureVisible(find.text('Ajukan Booking'));
  await tester.tap(find.text('Ajukan Booking'));
  await tester.pump(const Duration(milliseconds: 400)); // latensi BookingService
  await tester.pumpAndSettle();
}

void main() {
  late List<Booking> saved;

  setUpAll(() async {
    await loadRealFonts();
    await initializeDateFormatting('id_ID', null);
  });
  setUp(() => saved = List.of(mock.mockBookings));
  tearDown(() => mock.mockBookings
    ..clear()
    ..addAll(saved));

  int myBookings() => mock.mockBookings.where((b) => b.userId == '72').length;

  testWidgets('dibuka dari Detail Produk: sukses → kembali ke produk, tanpa error', (tester) async {
    await _pumpApp(tester, _router('/product'));
    await tester.tap(find.text('Halaman Produk'));
    await tester.pumpAndSettle();
    expect(find.byType(BackButton), findsOneWidget); // ada tombol kembali

    await _fillAndSubmit(tester);

    expect(find.textContaining('Gagal membuat booking'), findsNothing);
    expect(find.text('Halaman Produk'), findsOneWidget);
    expect(find.text('Booking diajukan! Menunggu konfirmasi pengusaha.'), findsOneWidget);
    expect(myBookings(), 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('dibuka tanpa halaman sebelumnya: sukses → Booking Saya, tanpa error', (tester) async {
    await _pumpApp(tester, _router('/booking/create/13'));

    await _fillAndSubmit(tester);

    expect(find.textContaining('Gagal membuat booking'), findsNothing);
    expect(find.text('Halaman Booking Saya'), findsOneWidget);
    expect(myBookings(), 1);
    expect(tester.takeException(), isNull);
  });

  test('tema: kotak error & tombol pilihan punya warna teks yang terbaca', () {
    for (final theme in [AppTheme.lightTheme, AppTheme.darkTheme]) {
      final c = theme.colorScheme;
      expect(c.errorContainer, isNot(c.error));
      expect(c.onErrorContainer, isNot(c.errorContainer));
      expect(c.onSecondaryContainer, isNot(c.onSecondary));
      // Kontras teks vs latar cukup jauh (selisih luminans).
      expect((c.onErrorContainer.computeLuminance() - c.errorContainer.computeLuminance()).abs(), greaterThan(0.3));
      expect((c.onSecondaryContainer.computeLuminance() - c.secondaryContainer.computeLuminance()).abs(), greaterThan(0.3));
    }
  });
}
