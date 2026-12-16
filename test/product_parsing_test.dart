import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:rentory/data/models/api_models.dart';
import 'package:rentory/data/services/api_client.dart';
import 'package:rentory/data/services/product_service.dart';
import 'package:rentory/data/services/token_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Produk persis seperti GET /products asli (dicek 2026-12-16).
Map<String, dynamic> _product(int id, int categoryId) => {
      'id': id,
      'category': {'id': categoryId, 'name': 'Kategori $categoryId', 'slug': 'kategori-$categoryId'},
      'name': 'Produk $id',
      'slug': 'produk-$id',
      'sku': 'SKU-$id',
      'description': 'Deskripsi $id',
      'price': '149000.00',
      'stock': 10,
      'weight': '150.00',
      'image': 'products/abc.jpg',
      'image_url': 'https://mola.forloop.my.id/storage/products/abc.jpg',
      'is_active': true,
      'created_at': '2026-12-16T14:44:08.000000Z',
      'updated_at': '2026-12-16T14:48:49.000000Z',
    };

Map<String, dynamic> _category(int id) => {
      'id': id,
      'name': 'Kategori $id',
      'slug': 'kategori-$id',
      'description': 'Desk',
      'image': null,
      'is_active': true,
      'created_at': '2026-12-14T10:00:00.000000Z',
      'updated_at': '2026-12-14T10:00:00.000000Z',
    };

/// Body list Mola asli: data = list, pagination DI LUAR data.
http.Response _page(List<Object> data, int page, int lastPage) => http.Response(
      jsonEncode({
        'success': true,
        'message': 'ok',
        'data': data,
        'pagination': {'current_page': page, 'per_page': 10, 'total': 99, 'last_page': lastPage},
      }),
      200,
      headers: {'content-type': 'application/json'},
    );

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await TokenStorage.saveToken('1|token-test');
  });

  test('MolaProduct.fromJson: bentuk asli API (harga teks, kategori bersarang, image_url)', () {
    final p = MolaProduct.fromJson(_product(52, 15));
    expect(p.categoryId, 15);
    expect(p.price, 149000);
    expect(p.weight, 150.0);
    expect(p.stock, 10);
    expect(p.image, 'https://mola.forloop.my.id/storage/products/abc.jpg');
    expect(p.category?.name, 'Kategori 15');
  });

  test('MolaProduct.fromJson: bentuk dokumentasi (category_id, angka) tetap bisa', () {
    final p = MolaProduct.fromJson({
      'id': 1, 'category_id': 3, 'name': 'A', 'slug': 'a', 'sku': 'S', 'description': 'D',
      'price': 5499000, 'stock': 2, 'weight': 0.2, 'image': 'https://x/y.jpg',
    });
    expect(p.categoryId, 3);
    expect(p.price, 5499000);
    expect(p.image, 'https://x/y.jpg');
  });

  test('fetchCatalog: data berupa list + semua halaman produk & kategori diambil', () async {
    final calls = <String>[];
    ApiClient.client = MockClient((req) async {
      final page = int.parse(req.url.queryParameters['page'] ?? '1');
      calls.add('${req.url.path}?page=$page');
      return switch (req.url.path) {
        '/api/products' => page == 1
            ? _page([_product(1, 15), _product(2, 7)], 1, 2)
            : _page([_product(3, 1)], 2, 2),
        '/api/categories' => page == 1 ? _page([_category(15), _category(7)], 1, 2) : _page([_category(1)], 2, 2),
        _ => http.Response('{}', 404),
      };
    });

    final catalog = await ProductService.fetchCatalog(); // dulu: TypeError JSArray bukan Map

    expect(calls, containsAll(['/api/products?page=1', '/api/products?page=2', '/api/categories?page=1', '/api/categories?page=2']));
    // Isi katalog bergantung pada RentalCatalog.molaCategories (kategori yang disewakan).
    expect(catalog.products, isA<List>());
  });

  test('fetchProducts (CRUD admin) membaca pagination yang ada di luar data', () async {
    ApiClient.client = MockClient((req) async => _page([_product(1, 15), _product(2, 7)], 1, 3));

    final list = await ProductService.fetchProducts();
    expect(list.products, hasLength(2));
    expect(list.pagination.lastPage, 3);
    expect(list.pagination.total, 99);
  });
}
