// P3: layar penyewa membaca toko dari satu sumber — hasil edit Profil Toko
// (Hive) menimpa vendor_mock, toko baru dari "Daftar Toko" ikut terbaca.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:rentory/core/constants/app_constants.dart';
import 'package:rentory/data/mock/vendor_mock.dart';
import 'package:rentory/data/models/vendor.dart';
import 'package:rentory/data/services/vendor_service.dart';

void main() {
  test('tanpa box Hive → data vendor_mock', () {
    expect(VendorService.vendorById('vnd_004')?.namaToko, getVendorById('vnd_004')!.namaToko);
    expect(VendorService.activeVendors().length, mockVendors.where((v) => v.isActive).length);
  });

  group('dengan Hive', () {
    late Directory dir;

    setUp(() async {
      dir = await Directory.systemTemp.createTemp('rentory_vendor_');
      Hive.init(dir.path);
      await VendorService.openBox();
    });

    tearDown(() async {
      await Hive.close();
      await dir.delete(recursive: true);
    });

    test('edit Profil Toko terlihat oleh penyewa (Hive menimpa mock)', () async {
      final asli = getVendorById('vnd_004')!;
      await VendorService.saveVendor(asli.copyWith(namaToko: 'Roda Bebas Baru', jamOperasional: '10:00-20:00'));

      final v = VendorService.vendorById('vnd_004')!;
      expect(v.namaToko, 'Roda Bebas Baru');
      expect(v.jamOperasional, '10:00-20:00');
      // Tidak dobel: jumlah toko tetap sama dengan mock.
      expect(VendorService.allVendors().length, mockVendors.length);
      expect(VendorService.activeVendors().where((x) => x.id == 'vnd_004').single.namaToko, 'Roda Bebas Baru');
    });

    test('toko baru: tampil setelah aktif, tidak tampil selama menunggu verifikasi', () async {
      final baru = mockVendors.first.copyWith(id: 'vnd_900', userId: '999', namaToko: 'Toko Baru', statusVerifikasi: AppConstants.statusMenunggu);
      await VendorService.saveVendor(baru);
      expect(VendorService.vendorById('vnd_900')?.namaToko, 'Toko Baru');
      expect(VendorService.activeVendors().any((v) => v.id == 'vnd_900'), isFalse);

      await VendorService.saveVendor(baru.copyWith(statusVerifikasi: AppConstants.statusAktif));
      expect(VendorService.activeVendors().any((v) => v.id == 'vnd_900'), isTrue);
    });

    test('data rusak di Hive tidak membuat layar crash', () async {
      await Hive.box('vendors').put('vendor_rusak', {'id': 123});
      expect(() => VendorService.allVendors(), returnsNormally);
      expect(VendorService.allVendors().length, mockVendors.length);
    });
  });
}
