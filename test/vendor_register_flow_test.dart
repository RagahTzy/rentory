import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:rentory/core/auth/auth_state.dart';
import 'package:rentory/data/models/user.dart';
import 'package:rentory/data/services/platform_service.dart';
import 'package:rentory/data/services/rental_hive_service.dart';
import 'package:rentory/data/services/vendor_service.dart';
import 'package:rentory/presentation/auth/vendor_register_screen.dart';

import 'helpers/real_fonts.dart';

class _Renter extends AuthNotifier {
  @override
  AuthState build() => const Authenticated(User(
        id: '900',
        email: 'penyewa@rentory.test',
        nama: 'Penyewa Uji',
        noHp: '081234567890',
        role: 'penyewa',
        isVerified: true,
        status: 'aktif',
      ));

  @override
  Future<void> refreshProfile() async {}
}

void main() {
  late Directory hiveDir;

  setUpAll(() async {
    await loadRealFonts();
    hiveDir = await Directory.systemTemp.createTemp('rentory_vendor_register');
    Hive.init(hiveDir.path);
    await Hive.openBox('vendors', bytes: Uint8List(0));
    await VendorService.openBox();
    await RentalHiveService.initBoxes();
    await PlatformService.openBox();
  });

  tearDownAll(() async {
    await Hive.close();
    await hiveDir.delete(recursive: true);
  });

  test('koordinat bawaan diisi sebagai teks (bukan double.toString pada const: bug DDC web)', () {
    final source = File('lib/presentation/auth/vendor_register_screen.dart').readAsStringSync();
    expect(source, isNot(contains('_defaultLat.toString()')));
    expect(source, contains("static const String _defaultLat = '-6.9175';"));
  });

  testWidgets('penyewa membuka Daftar Toko, mengisi form & submit tanpa error', (tester) async {
    tester.view.physicalSize = const Size(1080, 2220);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final router = GoRouter(
      initialLocation: '/auth/vendor-register',
      routes: [
        GoRoute(path: '/auth/vendor-register', builder: (_, _) => const VendorRegisterScreen()),
        GoRoute(path: '/vendor/pending', builder: (_, _) => const Scaffold(body: Text('PENDING'))),
        GoRoute(path: '/home', builder: (_, _) => const Scaffold(body: Text('HOME'))),
      ],
    );
    await tester.pumpWidget(ProviderScope(
      overrides: [authStateProvider.overrideWith(_Renter.new)],
      child: MaterialApp.router(routerConfig: router),
    ));
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.text('Daftar Toko Baru'), findsOneWidget);

    Future<void> fill(String label, String value) async {
      final field = find.descendant(
        of: find.ancestor(of: find.text(label), matching: find.byType(Column)).first,
        matching: find.byType(TextFormField),
      );
      await tester.ensureVisible(field);
      await tester.enterText(field, value);
    }

    await fill('Nama Toko', 'Toko Uji Coba');
    await fill('Deskripsi Toko', 'Menyewakan peralatan kemah dan kamera untuk acara.');
    await fill('Alamat Lengkap', 'Jl. Dago No. 10, Bandung');
    await fill('Kontak Toko (WA/Telepon)', '081234567890');
    await fill('Nama Bank', 'BCA');
    await fill('Nomor Rekening', '1234567890');
    await fill('Atas Nama', 'Penyewa Uji');
    await fill('Kebijakan Pembatalan', 'Batal H-1 uang kembali 50%.');

    final submit = find.text('Daftarkan Toko');
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await tester.ensureVisible(submit);
    await tester.pumpAndSettle();
    await tester.tap(submit);
    for (var i = 0; i < 15; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pump(const Duration(milliseconds: 100));
    }

    // ignore: avoid_print
    expect(tester.takeException(), isNull);
    expect(find.textContaining('Gagal'), findsNothing);
    expect(find.text('PENDING'), findsOneWidget);
    final saved = await tester.runAsync(() => VendorService.getVendorByUserId('900'));
    expect(saved, isNotNull);
    expect(saved!.latitude, -6.9175);
    expect(saved.statusVerifikasi, 'menunggu');
  });
}
