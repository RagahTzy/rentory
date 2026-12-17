// MockClient yang meniru Mola Store API (bentuk respons dicek 2026-12-17):
//   - sukses: {success: true, message, data}
//   - login salah: 422 {message: "Email atau password tidak sesuai.", errors}
//   - list: {success, data: [...], pagination: {...}}
//   - token Sanctum "id|acak" (bukan JWT)
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

http.Response jsonResponse(Object body, [int status = 200]) =>
    http.Response(jsonEncode(body), status, headers: {'content-type': 'application/json'});

http.Response _ok(Object? data) => jsonResponse({'success': true, 'message': 'OK', 'data': data});

/// Kata sandi semua akun palsu.
const fakePassword = 'rahasia123';

/// 78 = admin lokal (admin_mock), 72 = pemilik vnd_001 (vendor_mock), 500 = penyewa.
const fakeMolaUsers = [
  {'id': 78, 'name': 'Admin Rentory', 'email': 'admin@rentory.test', 'phone': '0811', 'role': 'customer'},
  {'id': 72, 'name': 'Pemilik Kamera', 'email': 'toko@rentory.test', 'phone': '0812', 'role': 'customer'},
  {'id': 500, 'name': 'Penyewa Uji', 'email': 'penyewa@rentory.test', 'phone': '0813', 'role': 'customer'},
];

String fakeMolaToken(int userId) => '$userId|tokenpalsu';

Map<String, dynamic> _product(int id, int categoryId, String name, String price, int stock) => {
      'id': id,
      'name': name,
      'slug': 'produk-$id',
      'sku': 'SKU-$id',
      'description': 'Deskripsi $name dari Mola API.',
      'price': price,
      'stock': stock,
      'weight': '150.00',
      'is_active': true,
      // Tanpa gambar: CachedNetworkImage butuh plugin path_provider/sqflite yang
      // tidak ada di unit test (render gambar diuji di roles_and_images_test).
      'image': null,
      'image_url': null,
      'category': {'id': categoryId, 'name': 'Kategori $categoryId', 'slug': 'kategori-$categoryId'},
    };

/// Kategori 1 (Elektronik) & 5 (Outdoor) disewakan; 8 (kue) tidak.
final fakeMolaProducts = [
  _product(1, 1, 'Kamera Mirrorless Uji', '8500000.00', 3),
  _product(2, 5, 'Tenda Dome Uji', '1200000.00', 2),
  _product(3, 8, 'Kue Lapis Uji', '85000.00', 10),
];

const fakeMolaCategories = [
  {'id': 1, 'name': 'Elektronik', 'slug': 'elektronik'},
  {'id': 5, 'name': 'Olahraga & Outdoor', 'slug': 'olahraga'},
  {'id': 8, 'name': 'Kue', 'slug': 'kue'},
];

MockClient fakeMola({List<String>? log}) {
  return MockClient((r) async {
    final path = r.url.path.replaceFirst('/api', '');
    log?.add('${r.method} $path');

    Map<String, dynamic>? me() {
      final auth = r.headers['Authorization'];
      if (auth == null || !auth.startsWith('Bearer ')) return null;
      final id = int.tryParse(auth.substring(7).split('|').first);
      for (final u in fakeMolaUsers) {
        if (u['id'] == id) return u;
      }
      return null;
    }

    Map<String, dynamic> page(List<Object> items) => {
          'success': true,
          'message': 'OK',
          'data': items,
          'pagination': {'current_page': 1, 'per_page': 100, 'total': items.length, 'last_page': 1},
        };

    if (r.method == 'POST' && path == '/login') {
      final body = jsonDecode(r.body) as Map<String, dynamic>;
      for (final u in fakeMolaUsers) {
        if (u['email'] == body['email'] && body['password'] == fakePassword) {
          return _ok({'user': u, 'token': fakeMolaToken(u['id']! as int), 'token_type': 'Bearer'});
        }
      }
      return jsonResponse({
        'message': 'Email atau password tidak sesuai.',
        'errors': {
          'email': ['Email atau password tidak sesuai.'],
        },
      }, 422);
    }
    if (path == '/products') return jsonResponse(page(fakeMolaProducts));
    if (path == '/categories') return jsonResponse(page(fakeMolaCategories));
    final product = RegExp(r'^/products/(\d+)$').firstMatch(path);
    if (product != null) {
      final id = int.parse(product.group(1)!);
      for (final p in fakeMolaProducts) {
        if (p['id'] == id) return _ok(p);
      }
      return jsonResponse({'success': false, 'message': 'Produk tidak ditemukan'}, 404);
    }

    final user = me();
    if (user == null) return jsonResponse({'message': 'Unauthenticated.'}, 401);
    if (path == '/profile') return _ok({'user': user, 'profile': null});
    if (path == '/logout') return _ok(null);
    if (path == '/notifications') return jsonResponse(page(const []));
    return jsonResponse({'message': 'not found'}, 404);
  });
}
