// lib/data/services/product_service.dart
//
// Produk dari Mola Store API (https://mola.forloop.my.id/api).
// Endpoint produk & kategori publik (tidak butuh token).
// Field khusus sewa (toko, tarif, aturan) dari RentalCatalog.

import 'package:flutter/foundation.dart' show debugPrint, kDebugMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/api_constants.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/rental_catalog.dart';
import '../models/api_models.dart';
import '../models/product.dart';
import 'api_client.dart';
import 'platform_service.dart';

/// Katalog sewa: produk & kategori Mola yang disewakan.
class Catalog {
  final List<Product> products;
  final List<Category> categories;

  /// Semua kategori Mola (termasuk yang tidak disewakan) — untuk admin.
  final List<MolaCategory> apiCategories;

  /// Jumlah produk Mola per kategori (semua produk, disewakan atau tidak).
  final Map<int, int> apiProductCount;
  const Catalog({
    required this.products,
    required this.categories,
    this.apiCategories = const [],
    this.apiProductCount = const {},
  });

  List<Product> get available => products.where((p) => p.isAvailable).toList();

  Product? byId(String id) {
    for (final p in products) {
      if (p.id == id) return p;
    }
    return null;
  }
}

class ProductService {
  // ===========================================================================
  // Katalog sewa (Read) - Endpoint publik
  // ===========================================================================

  /// Semua halaman GET /products + GET /categories, lalu disaring ke kategori
  /// yang disewakan dan dilengkapi data sewa (tarif, vendor, aturan).
  static Future<Catalog> fetchCatalog() async {
    final results = await Future.wait([
      _fetchAllPages(ApiConstants.products),
      _fetchAllPages(ApiConstants.categories),
    ]);

    final apiProducts = results[0].map((e) => MolaProduct.fromJson(e as Map<String, dynamic>)).toList();
    final apiCategories = results[1].map((e) => MolaCategory.fromJson(e as Map<String, dynamic>)).toList();
    _logCategories(apiCategories, apiProducts);

    // Produk yang diturunkan admin (Moderasi → Produk) tidak tampil di katalog,
    // tapi tetap bisa dibaca lewat fetchProduct (riwayat booking tetap bernama).
    final products = apiProducts
        .map(toRentalProduct)
        .whereType<Product>()
        .where((p) => !PlatformService.isProductTakenDownNow(p.id))
        .toList();

    final categories = apiCategories
        .where((c) => rentalCategoryFor(c.id) != null)
        .map((c) => Category(
              id: '${c.id}',
              nama: rentalCategoryFor(c.id, apiName: c.name)!.label,
              icon: '',
              deskripsi: c.description ?? c.name,
            ))
        .toList();

    final counts = <int, int>{};
    for (final p in apiProducts) {
      counts[p.categoryId] = (counts[p.categoryId] ?? 0) + 1;
    }
    return Catalog(products: products, categories: categories, apiCategories: apiCategories, apiProductCount: counts);
  }

  /// Ambil item dari semua halaman endpoint berhalaman (dibatasi [maxPages]).
  /// `per_page` dikirim, tapi server boleh mengabaikannya — yang dipegang
  /// adalah `pagination.last_page` dari respons.
  static Future<List<dynamic>> _fetchAllPages(String path, {int maxPages = 20}) async {
    final items = <dynamic>[];
    for (var page = 1; page <= maxPages; page++) {
      final body = await ApiClient.getPage(path, query: {'page': '$page', 'per_page': '100'});
      final pageData = parsePage(body);
      items.addAll(pageData.items);
      final lastPage = pageData.pagination?.lastPage ?? page;
      if (page >= lastPage || pageData.items.isEmpty) break;
    }
    return items;
  }

  /// Body list Mola → (items, pagination). Bentuk asli:
  /// `{data: [...], pagination: {...}}`. Bentuk di dokumentasi lama
  /// `{data: {products: [...], pagination: {...}}}` tetap didukung.
  static ({List<dynamic> items, Pagination? pagination}) parsePage(Map<String, dynamic> body) {
    final data = body['data'];
    List<dynamic> items = const [];
    Object? pagination = body['pagination'];
    if (data is List) {
      items = data;
    } else if (data is Map) {
      final inner = data['products'] ?? data['categories'] ?? data['data'];
      if (inner is List) items = inner;
      pagination ??= data['pagination'];
    }
    return (
      items: items,
      pagination: pagination is Map<String, dynamic> ? Pagination.fromJson(pagination) : null,
    );
  }

  static ProductListData _productListFrom(Map<String, dynamic> body) {
    final page = parsePage(body);
    final products = page.items.map((e) => MolaProduct.fromJson(e as Map<String, dynamic>)).toList();
    return ProductListData(
      products: products,
      pagination: page.pagination ??
          Pagination(currentPage: 1, perPage: products.length, total: products.length, lastPage: 1),
    );
  }

  /// Bantu mengisi `RentalCatalog.molaCategories`: cetak kategori Mola
  /// (ID, nama, jumlah produk) ke konsol debug.
  static void _logCategories(List<MolaCategory> categories, List<MolaProduct> products) {
    if (!kDebugMode) return;
    final counts = <int, int>{};
    for (final p in products) {
      counts[p.categoryId] = (counts[p.categoryId] ?? 0) + 1;
    }
    debugPrint('[Rentory] ${products.length} produk, ${categories.length} kategori Mola:');
    for (final c in categories) {
      final mark = RentalCatalog.isRentableByMolaId(c.id) ? 'disewakan' : '-';
      debugPrint('  id=${c.id} "${c.name}" produk=${counts[c.id] ?? 0} $mark');
    }
  }

  /// GET /products/{id} → produk sewa (detail lengkap).
  static Future<Product> fetchProduct(String id) async {
    final apiId = int.tryParse(id);
    if (apiId == null) throw const ApiException('Produk tidak ditemukan', statusCode: 404);
    final product = toRentalProduct(await fetchApiProduct(apiId));
    if (product == null) {
      throw const ApiException('Produk ini tidak tersedia untuk disewa', statusCode: 404);
    }
    return product;
  }

  /// GET /products?search=&category_id=&min_price=&max_price=&page=
  static Future<ProductListData> fetchProducts({
    int page = 1,
    int perPage = 20,
    String? search,
    int? categoryId,
    int? minPrice,
    int? maxPrice,
  }) async {
    final query = <String, String>{
      'page': '$page',
      'per_page': '$perPage',
    };
    if (search != null && search.isNotEmpty) query['search'] = search;
    if (categoryId != null) query['category_id'] = '$categoryId';
    if (minPrice != null) query['min_price'] = '$minPrice';
    if (maxPrice != null) query['max_price'] = '$maxPrice';

    return _productListFrom(await ApiClient.getPage(ApiConstants.products, query: query));
  }

  /// GET /products/search?keyword=
  static Future<ProductListData> searchProducts(String keyword, {int page = 1, int perPage = 20}) async {
    return _productListFrom(await ApiClient.getPage(
      ApiConstants.productSearch,
      query: {'keyword': keyword, 'page': '$page', 'per_page': '$perPage'},
    ));
  }

  /// GET /products/category/{categoryId}
  static Future<ProductListData> fetchProductsByCategory(int categoryId, {int page = 1, int perPage = 20}) async {
    return _productListFrom(await ApiClient.getPage(
      '${ApiConstants.productsByCategory}/$categoryId',
      query: {'page': '$page', 'per_page': '$perPage'},
    ));
  }

  /// GET /categories (semua halaman — API membatasi 10 per halaman)
  static Future<List<MolaCategory>> fetchCategories() async {
    final items = await _fetchAllPages(ApiConstants.categories);
    return items.map((e) => MolaCategory.fromJson(e as Map<String, dynamic>)).toList();
  }

  /// GET /categories/{id}
  static Future<MolaCategory> fetchCategory(int id) async {
    final json = await ApiClient.get('${ApiConstants.categoryById}/$id');
    return MolaCategory.fromJson(json as Map<String, dynamic>);
  }

  /// GET /products/{id} (detail produk Mola)
  static Future<MolaProduct> fetchApiProduct(int id) async {
    final json = await ApiClient.get('${ApiConstants.productById}/$id');
    return MolaProduct.fromJson(json as Map<String, dynamic>);
  }

  // ===========================================================================
  // CRUD Produk (Admin only - butuh Bearer token + admin role)
  // ===========================================================================

  /// POST /products (Create)
  static Future<MolaProduct> createApiProduct(Map<String, dynamic> data) async {
    final json = await ApiClient.post(ApiConstants.products, body: data);
    return MolaProduct.fromJson(json as Map<String, dynamic>);
  }

  /// PUT /products/{id} (Update)
  static Future<MolaProduct> updateApiProduct(int id, Map<String, dynamic> data) async {
    final json = await ApiClient.put('${ApiConstants.productById}/$id', body: data);
    return MolaProduct.fromJson(json as Map<String, dynamic>);
  }

  /// DELETE /products/{id} (Delete)
  static Future<bool> deleteApiProduct(int id) async {
    final json = await ApiClient.delete('${ApiConstants.productById}/$id');
    return json is Map && json['success'] == true;
  }

  // ===========================================================================
  // Mapping MolaProduct → Product (Rental)
  // ===========================================================================

  /// Kategori sewa untuk kategori Mola: pengaturan admin (Kelola Kategori)
  /// menimpa peta bawaan `RentalCatalog.molaCategories`. Null = tidak disewakan.
  static RentalCategory? rentalCategoryFor(int molaCategoryId, {String? apiName}) {
    final base = RentalCatalog.getByMolaCategoryId(molaCategoryId);
    final o = PlatformService.categoryOverridesNow()[molaCategoryId];
    if (o == null) return base;
    final vendorId = o.vendorId ?? base?.vendorId;
    if (!o.rentable || vendorId == null) return null;
    return RentalCategory(
      vendorId: vendorId,
      label: (o.label?.isNotEmpty ?? false) ? o.label! : (base?.label ?? apiName ?? 'Kategori $molaCategoryId'),
      aturanKhusus: base?.aturanKhusus,
    );
  }

  /// Ubah produk Mola → produk sewa. Null jika kategorinya tidak disewakan.
  static Product? toRentalProduct(MolaProduct p) {
    final rental = rentalCategoryFor(p.categoryId, apiName: p.category?.name);
    if (rental == null) return null;

    final hargaPerHari = RentalCatalog.hargaPerHari(p.price);
    final habis = p.stock <= 0 || p.isActive == false;
    final maintenance = PlatformService.activeMaintenanceNow('${p.id}') != null;
    return Product(
      id: '${p.id}',
      vendorId: rental.vendorId,
      categoryId: '${p.categoryId}',
      nama: p.name,
      deskripsi: p.description,
      foto: p.image != null ? [p.image!] : [],
      hargaPerHari: hargaPerHari,
      hargaPerMinggu: hargaPerHari * RentalCatalog.hariBayarPerMinggu,
      stok: p.stock,
      status: maintenance
          ? AppConstants.statusMaintenance
          : (habis ? AppConstants.statusDisewa : AppConstants.statusTersedia),
      aturanKhusus: rental.aturanKhusus,
      ratingRata: 0.0, // Mola API tidak return rating di list produk
      totalReview: 0,
      createdAt: p.createdAt ?? '',
    );
  }
}

// =============================================================================
// Provider (dipakai layar Beranda, Cari, Detail, Booking)
// =============================================================================

/// Katalog sewa dari API. Di-cache selama sesi; di-reset saat logout.
/// `retry: null` → tidak retry otomatis; layar menyediakan tombol "Coba Lagi".
final catalogProvider = FutureProvider<Catalog>(
  (ref) => ProductService.fetchCatalog(),
  retry: (_, _) => null,
);

/// Detail produk: pakai katalog jika sudah dimuat, jika belum GET /products/{id}.
final productDetailProvider = FutureProvider.autoDispose.family<Product, String>(
  (ref, id) async {
    final cached = ref.read(catalogProvider).value?.byId(id);
    return cached ?? await ProductService.fetchProduct(id);
  },
  retry: (_, _) => null,
);