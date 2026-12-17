// Role lokal (admin dari admin_mock.dart, pengusaha dari vendor_mock.dart) &
// gambar produk Mola API (jpg/png/webp lewat cache, SVG lewat flutter_svg).
import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:rentory/core/auth/auth_state.dart';
import 'package:rentory/core/constants/app_constants.dart';
import 'package:rentory/data/mock/admin_mock.dart';
import 'package:rentory/data/models/api_models.dart';
import 'package:rentory/data/models/product.dart';
import 'package:rentory/data/services/auth_service.dart';
import 'package:rentory/data/services/vendor_service.dart';
import 'package:rentory/presentation/shared/product_image.dart';
import 'package:rentory/data/services/product_service.dart';

void main() {
  group('role lokal', () {
    late Directory hiveDir;

    setUp(() async {
      hiveDir = await Directory.systemTemp.createTemp('rentory_role_test');
      Hive.init(hiveDir.path);
      await VendorService.openBox();
    });

    tearDown(() async {
      await Hive.deleteFromDisk();
      await Hive.close();
      await hiveDir.delete(recursive: true);
    });

    Future<String> roleOf(int id, {String apiRole = 'customer'}) async {
      final user = await AuthService.userFromMola(
        MolaUser(id: id, name: 'Uji $id', email: 'uji$id@rentory.test', role: apiRole),
        null,
      );
      return user.role;
    }

    test('ID di admin_mock (customer di API) → admin & masuk dashboard admin', () async {
      expect(adminUserIds, isNotEmpty);
      for (final id in adminUserIds) {
        final user = await AuthService.userFromMola(
          MolaUser(id: int.parse(id), name: 'Admin', email: 'admin@rentory.test'),
          null,
        );
        expect(user.role, AppConstants.roleAdmin);
        expect(user.vendorId, isNull);
        expect(homePathFor(user), '/admin/dashboard');
      }
    });

    test('pemilik toko vendor_mock → pengusaha, lainnya penyewa, admin API tetap admin', () async {
      expect(await roleOf(76), AppConstants.rolePengusaha);
      expect(await roleOf(999999), AppConstants.rolePenyewa);
      expect(await roleOf(999998, apiRole: 'admin'), AppConstants.roleAdmin);
    });
  });

  group('gambar produk', () {
    Widget host(Widget child, {List overrides = const []}) => ProviderScope(
          overrides: [...overrides],
          child: MaterialApp(home: Scaffold(body: Center(child: SizedBox(width: 120, height: 120, child: child)))),
        );

    testWidgets('SVG dari API digambar flutter_svg, jpg lewat CachedNetworkImage', (tester) async {
      await tester.pumpWidget(host(const ProductImage(url: 'https://mola.forloop.my.id/storage/products/wireless-mouse.svg')));
      expect(find.byType(SvgPicture), findsOneWidget);

      await tester.pumpWidget(host(const ProductImage(url: 'https://mola.forloop.my.id/storage/products/a.jpg')));
      expect(find.byType(CachedNetworkImage), findsOneWidget);
    });

    testWidgets('ProductThumb memakai foto pertama produk dari katalog', (tester) async {
      const url = 'https://mola.forloop.my.id/storage/products/a.jpg';
      final product = Product(
        id: '13',
        vendorId: 'vnd_004',
        categoryId: '3',
        nama: 'Kipas Angin Meja',
        deskripsi: '',
        foto: const [url],
        hargaPerHari: 10000,
        hargaPerMinggu: 60000,
        stok: 1,
        status: AppConstants.statusTersedia,
        ratingRata: 0,
        totalReview: 0,
        createdAt: '',
      );
      await tester.pumpWidget(host(
        const ProductThumb('13'),
        overrides: [productDetailProvider('13').overrideWith((ref) async => product)],
      ));
      await tester.pump();
      final image = tester.widget<CachedNetworkImage>(find.byType(CachedNetworkImage));
      expect(image.imageUrl, url);
    });
  });
}
