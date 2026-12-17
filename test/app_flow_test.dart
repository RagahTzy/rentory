import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'dart:io';
import 'package:rentory/core/auth/auth_state.dart';
import 'package:rentory/core/constants/app_constants.dart';
import 'package:rentory/core/routing/app_router.dart';
import 'package:rentory/data/services/api_client.dart';
import 'package:rentory/data/services/token_storage.dart';
import 'package:rentory/data/services/vendor_service.dart';
import 'package:rentory/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/fake_mola.dart';
import 'helpers/real_fonts.dart';
import 'helpers/layout_checks.dart';
import 'package:rentory/data/services/product_service.dart';

String _currentPath(GoRouter router) => router.routerDelegate.currentConfiguration.uri.path;

Future<(ProviderContainer, GoRouter)> _startApp(WidgetTester tester, {Size? physicalSize}) async {
  if (physicalSize != null) {
    tester.view.physicalSize = physicalSize;
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);
  }
  final container = ProviderContainer();
  addTearDown(container.dispose);
  await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const RentoryApp()));
  // Splash 3 detik + cek token di SharedPreferences.
  await tester.pump(const Duration(seconds: 3));
  await tester.pumpAndSettle();
  return (container, container.read(routerProvider));
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    // Use a temporary directory for Hive in tests
    final dir = Directory.systemTemp.createTempSync('rentory_test_hive_');
    Hive.init(dir.path);
    // Open vendor box for tests
    await VendorService.openBox();
    await loadRealFonts();
    await initializeDateFormatting('id_ID', null);
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    ApiClient.client = fakeMolaApi();
  });

  testWidgets('belum login: splash -> login -> isi email admin -> admin dashboard', (tester) async {
    final (container, router) = await _startApp(tester);
    expect(_currentPath(router), '/auth/login');

    await tester.enterText(find.byType(TextFormField).at(0), 'admin@mola.test');
    await tester.enterText(find.byType(TextFormField).at(1), 'password');
    await tester.tap(find.widgetWithText(FilledButton, 'Masuk'));
    await tester.pumpAndSettle();

    // Router TIDAK dibuat ulang (dulu dibuat ulang & kembali ke /splash).
    expect(identical(container.read(routerProvider), router), isTrue);
    expect(_currentPath(router), '/admin/dashboard');
    expect(await tester.runAsync(TokenStorage.getAccessToken), isNotNull);
  });

  testWidgets('login gagal menampilkan pesan & tetap di halaman login', (tester) async {
    final (_, router) = await _startApp(tester);
    await tester.enterText(find.byType(TextFormField).at(0), 'admin@mola.test');
    await tester.enterText(find.byType(TextFormField).at(1), 'salah');
    await tester.tap(find.widgetWithText(FilledButton, 'Masuk'));
    await tester.pumpAndSettle();

    expect(find.text('Email atau password salah'), findsOneWidget);
    expect(_currentPath(router), '/auth/login');
  });

  testWidgets('token tersimpan & masih berlaku: buka app langsung masuk tanpa login', (tester) async {
    SharedPreferences.setMockInitialValues({AppConstants.keyAuthToken: fakeMolaToken(14)});
    final (container, router) = await _startApp(tester);

    final auth = container.read(authStateProvider);
    expect(auth, isA<Authenticated>());
    expect((auth as Authenticated).user.id, '14');
    // User 14 punya toko vnd_001 -> jadi pengusaha -> /vendor/dashboard
    expect(_currentPath(router), '/vendor/dashboard');
  });

  // Ukuran layar: default test (800x600) dan HP kecil (360x740 logical px).
  const screenSizes = {'default 800x600': null, 'HP 360x740': Size(1080, 2220)};

  for (final MapEntry(key: label, value: physicalSize) in screenSizes.entries) {
    testWidgets('penyewa: katalog API di home, detail, search & booking tanpa error/overflow [$label]', (tester) async {
      final (container, router) = await _startApp(tester, physicalSize: physicalSize);
      await container.read(authStateProvider.notifier).login('avery.perez@mola.test', 'password');
      await tester.pumpAndSettle();
      expect(_currentPath(router), '/home');

      // Tunggu katalog produk termuat (catalogProvider async) - tunggu sampai provider selesai
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
      
      // Tunggu catalogProvider selesai loading
      await container.read(catalogProvider.future);

      // Hanya kategori sewa; kategori non-sewa tidak tampil.
      expect(find.text('Samsung Galaxy A15'), findsOneWidget);
      expect(find.text('Produk Non-Sewa'), findsNothing);

      for (final path in ['/product/3', '/product/46', '/search', '/booking/create/3']) {
        router.go(path);
        await tester.pumpAndSettle();
        expect(_currentPath(router), path);
        expect(tester.takeException(), isNull, reason: 'error saat membuka $path');
      }

      router.go('/product/167');
      await tester.pumpAndSettle();
      // Cek aturan khusus kategori mobil (kalau ada) - minimal 1 match
      expect(find.textContaining('SIM'), findsWidgets);
    });
  }
}