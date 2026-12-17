// Alur aplikasi utuh (RentoryApp + router + Hive) dengan Mola Store API palsu:
// splash → login → halaman sesuai role, login gagal, sesi tersimpan, dan
// katalog penyewa (home, detail, search, booking) tanpa error/overflow.
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:rentory/core/auth/auth_state.dart';
import 'package:rentory/core/constants/app_constants.dart';
import 'package:rentory/core/constants/rental_catalog.dart';
import 'package:rentory/core/routing/app_router.dart';
import 'package:rentory/core/utils/format_utils.dart';
import 'package:rentory/data/services/api_client.dart';
import 'package:rentory/data/services/platform_service.dart';
import 'package:rentory/data/services/rental_hive_service.dart';
import 'package:rentory/data/services/token_storage.dart';
import 'package:rentory/data/services/vendor_service.dart';
import 'package:rentory/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/fake_mola.dart';
import 'helpers/real_fonts.dart';

String _currentPath(GoRouter router) => router.routerDelegate.currentConfiguration.uri.path;

Future<(ProviderContainer, GoRouter)> _startApp(WidgetTester tester, {Size? physicalSize}) async {
  if (physicalSize != null) {
    tester.view.physicalSize = physicalSize;
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);
  }
  // Gambar jaringan (logo toko, foto produk) selalu gagal di test (HTTP 400):
  // bukan bug alur, jadi diabaikan; error lain tetap menggagalkan test.
  final previous = FlutterError.onError;
  FlutterError.onError = (d) {
    if (d.library == 'image resource service') return;
    previous?.call(d);
  };
  addTearDown(() => FlutterError.onError = previous);
  final container = ProviderContainer();
  addTearDown(container.dispose);
  await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const RentoryApp()));
  // Splash 3 detik + cek token di SharedPreferences.
  await tester.pump(const Duration(seconds: 3));
  await _settle(tester);
  return (container, container.read(routerProvider));
}

/// Pump berwaktu (bukan pumpAndSettle: placeholder gambar & indikator loading
/// beranimasi terus) + beri waktu Future "nyata" (Hive/SharedPreferences) selesai.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await tester.pump(const Duration(milliseconds: 200));
  }
}

Future<void> _login(WidgetTester tester, String email, String password) async {
  await tester.enterText(find.byType(TextFormField).at(0), email);
  await tester.enterText(find.byType(TextFormField).at(1), password);
  await tester.tap(find.widgetWithText(FilledButton, 'Masuk'));
  await _settle(tester);
}

void main() {
  late Directory hiveDir;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await loadRealFonts();
    await initializeDateFormatting('id_ID', null);
    hiveDir = await Directory.systemTemp.createTemp('rentory_flow');
    Hive.init(hiveDir.path);
    // Box in-memory (tanpa I/O file): tulis Hive yang dimulai di zona fake-async
    // test tidak tertahan → login/restore sesi berikutnya tidak menggantung.
    for (final name in ['bookings', 'rentals', 'payments', 'reviews', 'notifications', 'chat_rooms', 'chat_messages']) {
      await Hive.openBox<Map<dynamic, dynamic>>(name, bytes: Uint8List(0));
    }
    await Hive.openBox('vendors', bytes: Uint8List(0));
    await Hive.openBox('platform', bytes: Uint8List(0));
    await VendorService.openBox();
    await RentalHiveService.initBoxes();
    await PlatformService.openBox();
  });

  tearDownAll(() async {
    await Hive.close(); // box in-memory: tidak ada file untuk dihapus
    await hiveDir.delete(recursive: true);
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    ApiClient.client = fakeMola();
  });

  testWidgets('belum login: splash → login admin lokal → admin dashboard', (tester) async {
    final (container, router) = await _startApp(tester);
    expect(_currentPath(router), '/auth/login');

    await _login(tester, 'admin@rentory.test', fakePassword);

    // Router TIDAK dibuat ulang (dulu dibuat ulang & kembali ke /splash).
    expect(identical(container.read(routerProvider), router), isTrue);
    expect(_currentPath(router), '/admin/dashboard');
    expect(await tester.runAsync(TokenStorage.getAccessToken), isNotNull);
  });

  testWidgets('login gagal menampilkan pesan Mola & tetap di halaman login', (tester) async {
    final (_, router) = await _startApp(tester);
    await _login(tester, 'penyewa@rentory.test', 'salahsalah');

    expect(find.text('Email atau password tidak sesuai.'), findsOneWidget);
    expect(_currentPath(router), '/auth/login');
  });

  testWidgets('token tersimpan: buka app langsung masuk Dashboard Toko tanpa login', (tester) async {
    SharedPreferences.setMockInitialValues({AppConstants.keyAuthToken: fakeMolaToken(72)});
    final (container, router) = await _startApp(tester);

    final auth = container.read(authStateProvider);
    expect(auth, isA<Authenticated>());
    expect((auth as Authenticated).user.vendorId, 'vnd_001'); // pemilik Sewa Kamera Jaya
    expect(_currentPath(router), '/vendor/dashboard');
  });

  // Ukuran layar: default test (800x600) dan HP kecil (360x740 logical px).
  const screenSizes = {'default 800x600': null, 'HP 360x740': Size(1080, 2220)};

  for (final MapEntry(key: label, value: physicalSize) in screenSizes.entries) {
    testWidgets('penyewa: katalog API di home, detail, search & booking tanpa error/overflow [$label]',
        (tester) async {
      final (_, router) = await _startApp(tester, physicalSize: physicalSize);
      await _login(tester, 'penyewa@rentory.test', fakePassword);
      expect(_currentPath(router), '/home');

      // Hanya kategori yang disewakan: kue (kategori 8) tidak tampil.
      expect(find.text('Kamera Mirrorless Uji'), findsWidgets);
      expect(find.text('Kue Lapis Uji'), findsNothing);
      expect(find.text('${formatCurrency(RentalCatalog.hargaPerHari(8500000))}/hari'), findsWidgets);

      for (final path in ['/product/1', '/product/2', '/search', '/booking/create/1']) {
        router.go(path);
        await _settle(tester);
        expect(_currentPath(router), path);
        expect(tester.takeException(), isNull, reason: 'error saat membuka $path');
      }

      router.go('/product/1');
      await _settle(tester);
      expect(find.textContaining('install ulang'), findsOneWidget); // aturan khusus Elektronik
    });
  }
}
