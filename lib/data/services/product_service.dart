// lib/data/services/product_service.dart
//
// Produk dari Mola Store API (https://mola.forloop.my.id/api).
// Endpoint produk & kategori publik (tidak butuh token).
// Field khusus sewa (toko, tarif, aturan) dari RentalCatalog.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/api_constants.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/rental_catalog.dart';
import '../models/api_models.dart';
import '../models/product.dart';
import 'api_client.dart';

/// Katalog sewa: produk & kategori Mola yang disewakan.
class Catalog {
  final List<Product> products;
  final List<Category> categories;
  const Catalog({required this.products, required this.categories});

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

  /// GET /products?limit=0 + GET /categories, lalu disaring ke kategori
  /// yang disewakan dan dilengkapi data sewa (tarif, vendor, aturan).
  static Future<Catalog> fetchCatalog() async {
    final results = await Future.wait([
      ApiClient.get(ApiConstants.products, query: {'per_page': '100'}),
      ApiClient.get(ApiConstants.categories),
    ]);

    final productList = ProductListData.fromJson(results[0] as Map<String, dynamic>);
    final products = productList.products
        .map(toRentalProduct)
        .whereType<Product>()
        .toList();

    final categories = (results[1] as List<dynamic>)
        .map((e) => MolaCategory.fromJson(e as Map<String, dynamic>))
        .where((c) => RentalCatalog.isRentableByMolaId(c.id))
        .map((c) => Category(
              id: '${c.id}',
              nama: RentalCatalog.labelForMolaId(c.id) ?? c.name,
              icon: '',
              deskripsi: c.description ?? c.name,
            ))
        .toList();

    return Catalog(products: products, categories: categories);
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

    final json = await ApiClient.get(ApiConstants.products, query: query);
    return ProductListData.fromJson(json as Map<String, dynamic>);
  }

  /// GET /products/search?keyword=
  static Future<ProductListData> searchProducts(String keyword, {int page = 1, int perPage = 20}) async {
    final json = await ApiClient.get(
      ApiConstants.productSearch,
      query: {'keyword': keyword, 'page': '$page', 'per_page': '$perPage'},
    );
    return ProductListData.fromJson(json as Map<String, dynamic>);
  }

  /// GET /products/category/{categoryId}
  static Future<ProductListData> fetchProductsByCategory(int categoryId, {int page = 1, int perPage = 20}) async {
    final json = await ApiClient.get(
      '${ApiConstants.productsByCategory}/$categoryId',
      query: {'page': '$page', 'per_page': '$perPage'},
    );
    return ProductListData.fromJson(json as Map<String, dynamic>);
  }

  /// GET /categories
  static Future<List<MolaCategory>> fetchCategories() async {
    final json = await ApiClient.get(ApiConstants.categories);
    return (json as List<dynamic>)
        .map((e) => MolaCategory.fromJson(e as Map<String, dynamic>))
        .toList();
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

  /// Ubah produk Mola → produk sewa. Null jika kategorinya tidak disewakan.
  static Product? toRentalProduct(MolaProduct p) {
    final rental = RentalCatalog.getByMolaCategoryId(p.categoryId);
    if (rental == null) return null;

    final hargaPerHari = RentalCatalog.hargaPerHari(p.price);
    final habis = p.stock <= 0 || p.isActive == false;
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
      status: habis ? AppConstants.statusDisewa : AppConstants.statusTersedia,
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