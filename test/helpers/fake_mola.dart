// lib/test/helpers/fake_mola.dart
//
// Mock server untuk Mola Store API (https://mola.forloop.my.id/api)
// Format response sesuai dokumentasi API Mola.

import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// Token Mola (format: "userId|randomString", bukan JWT)
String fakeMolaToken(int userId) => '$userId|${DateTime.now().millisecondsSinceEpoch}';

http.Response jsonResponse(Object body, [int status = 200]) =>
    http.Response(jsonEncode(body), status, headers: {'content-type': 'application/json'});

/// User Mola (subset field /profile).
const fakeMolaUsers = <Map<String, dynamic>>[
  {
    'id': 14,
    'name': 'Olivia Wilson',
    'email': 'olivia.wilson@mola.test',
    'phone': '+62 812-3456-7890',
    'role': 'customer', // di app jadi pengusaha karena punya toko di vendor_mock
    'created_at': '2024-01-15T08:00:00Z',
  },
  {
    'id': 15,
    'name': 'Alexander Jones',
    'email': 'alexander.jones@mola.test',
    'phone': '+62 821-9876-5432',
    'role': 'customer', // di app jadi pengusaha karena punya toko di vendor_mock
    'created_at': '2024-02-20T10:30:00Z',
  },
  {
    'id': 16,
    'name': 'Avery Perez',
    'email': 'avery.perez@mola.test',
    'phone': '+62 813-5555-1234',
    'role': 'customer', // di app jadi penyewa (tidak punya toko)
    'created_at': '2024-03-10T12:00:00Z',
  },
  {
    'id': 1,
    'name': 'Admin User',
    'email': 'admin@mola.test',
    'phone': '+62 811-1111-2222',
    'role': 'admin',
    'created_at': '2024-01-01T00:00:00Z',
  },
];

/// Produk Mola Store API (subset field /products).
/// Harga sudah dalam IDR.
const fakeMolaProducts = <Map<String, dynamic>>[
  {
    'id': 3,
    'name': 'Samsung Galaxy A15',
    'description': 'Smartphone Samsung terbaru dengan layar Super AMOLED 6.5", kamera 50MP, baterai 5000mAh.',
    'price': 3000000,
    'stock': 10,
    'category_id': 1, // Elektronik -> vnd_001
    'images': <String>[],
    'rating': 4.5,
    'created_at': '2024-01-10T10:00:00Z',
  },
  {
    'id': 46,
    'title': 'Sepeda Gunung Polygon',
    'description': 'Sepeda gunung Polygon full suspension, cocok untuk trail menengah.',
    'price': 5000000,
    'stock': 5,
    'category_id': 5, // Olahraga & Outdoor -> vnd_002
    'images': <String>[],
    'rating': 4.2,
    'created_at': '2024-02-15T14:00:00Z',
  },
  {
    'id': 13,
    'name': 'Kipas Angin Meja',
    'description': 'Kipas angin meja 16 inci, 3 kecepatan, hemat listrik.',
    'price': 200000,
    'stock': 20,
    'category_id': 3, // Peralatan Rumah -> vnd_004
    'images': <String>[],
    'rating': 4.0,
    'created_at': '2024-03-01T09:00:00Z',
  },
  {
    'id': 101,
    'name': 'Produk Non-Sewa',
    'description': 'Produk kategori tidak disewakan.',
    'price': 100000,
    'stock': 5,
    'category_id': 99, // Kategori tidak ada di rental_catalog
    'images': <String>[],
    'rating': 3.0,
    'created_at': '2024-04-01T00:00:00Z',
  },
];

const fakeMolaCategories = <Map<String, dynamic>>[
  {'id': 1, 'name': 'Elektronik', 'slug': 'elektronik'},
  {'id': 3, 'name': 'Peralatan Rumah', 'slug': 'peralatan-rumah'},
  {'id': 4, 'name': 'Aksesoris Gadget', 'slug': 'aksesoris-gadget'},
  {'id': 5, 'name': 'Olahraga & Outdoor', 'slug': 'olahraga-outdoor'},
  {'id': 99, 'name': 'Lainnya', 'slug': 'lainnya'},
];

/// MockClient yang meniru endpoint Mola Store API.
MockClient fakeMolaApi({List<String>? log}) {
  return MockClient((r) async {
    log?.add('${r.method} ${r.url.path}');

    final path = r.url.path;
    final apiKey = r.headers['api-key'];
    final auth = r.headers['Authorization'];

    // Validasi api-key
    if (apiKey != 'moL@-2026') {
      return jsonResponse({'message': 'Invalid API Key'}, 401);
    }

    // Helper: ambil user dari token Bearer
    Map<String, dynamic>? userFromToken() {
      if (auth == null || !auth.startsWith('Bearer ')) return null;
      try {
        final token = auth.substring(7); // "Bearer 14|xxx"
        final userId = int.parse(token.split('|').first);
        return fakeMolaUsers.firstWhere((u) => u['id'] == userId);
      } catch (_) {
        return null;
      }
    }

    // POST /register
    if (path == '/register' && r.method == 'POST') {
      final body = jsonDecode(r.body);
      final newId = fakeMolaUsers.length + 1;
      return jsonResponse({
        'id': newId,
        'name': body['name'],
        'email': body['email'],
        'phone': body['phone'],
        'role': 'customer',
        'created_at': DateTime.now().toIso8601String(),
        'access_token': fakeMolaToken(newId),
      });
    }

    // POST /login
    if (path == '/login' && r.method == 'POST') {
      final body = jsonDecode(r.body);
      for (final u in fakeMolaUsers) {
        if (u['email'] == body['email'] && u['password'] == body['password']) {
          return jsonResponse({
            'id': u['id'],
            'name': u['name'],
            'email': u['email'],
            'phone': u['phone'],
            'role': u['role'],
            'access_token': fakeMolaToken(u['id'] as int),
          });
        }
      }
      return jsonResponse({'message': 'Email atau password salah'}, 401);
    }

    // Semua endpoint /api/* butuh token
    if (path.startsWith('/')) {
      final me = userFromToken();
      if (me == null) return jsonResponse({'message': 'Unauthenticated'}, 401);

      // GET /profile
      if (path == '/profile' && r.method == 'GET') {
        return jsonResponse({
          'id': me['id'],
          'name': me['name'],
          'email': me['email'],
          'phone': me['phone'],
          'role': me['role'],
          'created_at': me['created_at'],
        });
      }

      // PUT /profile
      if (path == '/profile' && r.method == 'PUT') {
        final body = jsonDecode(r.body);
        return jsonResponse({
          'id': me['id'],
          'name': body['name'] ?? me['name'],
          'email': body['email'] ?? me['email'],
          'phone': body['phone'] ?? me['phone'],
          'role': me['role'],
          'created_at': me['created_at'],
        });
      }

      // GET /products
      if (path == '/products' && r.method == 'GET') {
        return jsonResponse({
          'data': fakeMolaProducts,
          'meta': {'total': fakeMolaProducts.length, 'per_page': 15, 'current_page': 1, 'last_page': 1},
        });
      }

      // GET /products/:id
      final productMatch = RegExp(r'^/products/(\d+)$').firstMatch(path);
      if (productMatch != null && r.method == 'GET') {
        final id = int.parse(productMatch.group(1)!);
        for (final p in fakeMolaProducts) {
          if (p['id'] == id) return jsonResponse(p);
        }
        return jsonResponse({'message': 'Product not found'}, 404);
      }

      // GET /categories
      if (path == '/categories' && r.method == 'GET') {
        return jsonResponse(fakeMolaCategories);
      }

      // POST /products (admin/vendor)
      if (path == '/products' && r.method == 'POST') {
        final body = jsonDecode(r.body);
        return jsonResponse({
          'id': fakeMolaProducts.length + 1,
          ...body,
          'created_at': DateTime.now().toIso8601String(),
        });
      }

      // PUT /products/:id
      final putProductMatch = RegExp(r'^/products/(\d+)$').firstMatch(path);
      if (putProductMatch != null && r.method == 'PUT') {
        final body = jsonDecode(r.body);
        return jsonResponse({
          'id': int.parse(putProductMatch.group(1)!),
          ...body,
          'updated_at': DateTime.now().toIso8601String(),
        });
      }
    }

    return jsonResponse({'message': 'Not found'}, 404);
  });
}