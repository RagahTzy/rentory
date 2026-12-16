import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:rentory/data/mock/vendor_mock.dart';
import 'package:rentory/data/models/vendor.dart';
import 'package:rentory/data/providers/vendor_providers.dart';
import 'package:rentory/data/services/vendor_service.dart';
import 'package:rentory/presentation/vendor/store_profile_screen.dart';

void main() {
  late Directory hiveDir;
  final tokoMock = mockVendors.first; // vnd_001, Sewa Kamera Jaya

  setUp(() async {
    hiveDir = await Directory.systemTemp.createTemp('rentory_hive_test');
    Hive.init(hiveDir.path);
  });

  tearDown(() async {
    await Hive.deleteFromDisk();
    await Hive.close();
    await hiveDir.delete(recursive: true);
  });

  group('VendorService (Hive)', () {
    test('simpan & baca ulang toko (rekening bersarang ikut tersimpan)', () async {
      final edited = tokoMock.copyWith(
        namaToko: 'Kamera Jaya Baru',
        rekening: const BankAccount(bank: 'BNI', nomorRekening: '9999888877', atasNama: 'Olivia W'),
      );
      await VendorService.saveVendor(edited);

      final loaded = await VendorService.getVendorById(tokoMock.id);
      expect(loaded, edited);
    });

    test('findByUserId: salinan di Hive menang atas vendor_mock', () async {
      expect((await VendorService.findByUserId(tokoMock.userId))?.namaToko, tokoMock.namaToko);

      await VendorService.saveVendor(tokoMock.copyWith(namaToko: 'Hasil Edit'));
      expect((await VendorService.findByUserId(tokoMock.userId))?.namaToko, 'Hasil Edit');
    });

    test('generateVendorId tidak bentrok dengan ID vendor_mock', () async {
      final id = await VendorService.generateVendorId();
      expect(mockVendors.map((v) => v.id), isNot(contains(id)));
      expect(id, 'vnd_00${mockVendors.length + 1}');
    });
  });

  testWidgets('Profil Toko: form terisi, validasi, lalu simpan ke Hive', (tester) async {
    tester.view.physicalSize = const Size(1200, 6000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, _) => const Scaffold(body: Text('dashboard'))),
        GoRoute(path: '/vendor/store-profile', builder: (_, _) => const StoreProfileScreen()),
      ],
    );
    await tester.pumpWidget(ProviderScope(
      overrides: [currentVendorProvider.overrideWith((ref) async => tokoMock)],
      child: MaterialApp.router(routerConfig: router),
    ));
    router.push('/vendor/store-profile');
    await tester.pumpAndSettle();

    // Data toko yang ada langsung tampil di form.
    expect(find.text(tokoMock.namaToko), findsWidgets);
    expect(find.widgetWithText(TextFormField, tokoMock.rekening.atasNama), findsOneWidget);

    // Nama kosong → validasi, tidak tersimpan.
    final namaField = find.widgetWithText(TextFormField, tokoMock.namaToko);
    await tester.enterText(namaField, '');
    await tester.tap(find.text('Simpan Perubahan'));
    await tester.pumpAndSettle();
    expect(find.text('Nama toko wajib diisi'), findsOneWidget);

    // Isi nama baru → simpan → kembali ke halaman sebelumnya.
    await tester.enterText(find.byType(TextFormField).first, 'Kamera Jaya Baru');
    await tester.runAsync(() async {
      await tester.tap(find.text('Simpan Perubahan'));
      // Beri waktu IO Hive selesai (IO asli tidak jalan di fake async).
      for (var i = 0; i < 50 && find.text('dashboard').evaluate().isEmpty; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
        await tester.pump();
      }
    });
    await tester.pumpAndSettle();
    expect(find.text('dashboard'), findsOneWidget);

    final saved = await tester.runAsync(() => VendorService.getVendorById(tokoMock.id));
    expect(saved?.namaToko, 'Kamera Jaya Baru');
    expect(saved?.opsiPengambilan, contains('ambil_di_toko'));
  });
}
