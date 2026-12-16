// lib/data/services/product_stock_service.dart
//
// Pengaturan stok sewa per produk oleh pemilik toko, disimpan lokal (Hive).
// Mola Store API tidak menyimpan hasil PUT, jadi stok sewa & status
// "tersedia" diatur di sini lalu ditimpakan ke produk dari API
// (lihat ProductService.toRentalProduct).
//
// Isolasi vendor (Key Design Decision #7): hanya pemilik produk
// (product.vendorId == vendorId) yang boleh mengubah.

import 'package:hive/hive.dart';

import '../../core/constants/app_constants.dart';
import '../models/product.dart';

class ProductStockException implements Exception {
  final String message;
  const ProductStockException(this.message);
  @override
  String toString() => message;
}

/// Stok sewa yang diatur toko untuk satu produk.
class StockSetting {
  final int stok;
  final bool aktif;
  const StockSetting({required this.stok, required this.aktif});
}

class ProductStockService {
  static const String boxName = 'product_stock';
  static const int maxStok = 999;

  /// Buka box Hive (dipanggil sekali di main.dart setelah Hive.initFlutter).
  static Future<Box> openBox() async =>
      Hive.isBoxOpen(boxName) ? Hive.box(boxName) : await Hive.openBox(boxName);

  static Box? get _box => Hive.isBoxOpen(boxName) ? Hive.box(boxName) : null;

  /// Pengaturan tersimpan untuk [productId], atau null jika masih ikut API.
  static StockSetting? settingFor(String productId) {
    final raw = _box?.get(productId);
    if (raw is! Map) return null;
    return StockSetting(stok: (raw['stok'] as num).toInt(), aktif: raw['aktif'] == true);
  }

  /// Timpakan pengaturan toko ke produk dari API. Tanpa pengaturan (atau box
  /// belum dibuka) produk dikembalikan apa adanya.
  static Product apply(Product p) {
    final s = settingFor(p.id);
    if (s == null) return p;
    return p.copyWith(
      stok: s.stok,
      status: !s.aktif
          ? AppConstants.statusNonaktif
          : (s.stok > 0 ? AppConstants.statusTersedia : AppConstants.statusDisewa),
    );
  }

  /// Produk katalog milik toko [vendorId].
  static List<Product> productsOfVendor(Iterable<Product> catalog, String vendorId) =>
      catalog.where((p) => p.vendorId == vendorId).toList()..sort((a, b) => a.nama.compareTo(b.nama));

  /// Simpan stok sewa & status tersedia. Hanya untuk produk milik [vendorId].
  static Future<void> save({
    required String vendorId,
    required Product product,
    required int stok,
    required bool aktif,
  }) async {
    _checkOwner(vendorId, product);
    if (stok < 0 || stok > maxStok) {
      throw const ProductStockException('Stok harus antara 0 dan $maxStok');
    }
    final box = _box;
    if (box == null) throw const ProductStockException('Penyimpanan lokal belum siap');
    await box.put(product.id, {'vendor_id': vendorId, 'stok': stok, 'aktif': aktif});
  }

  /// Hapus pengaturan → stok kembali mengikuti Mola API.
  static Future<void> reset({required String vendorId, required Product product}) async {
    _checkOwner(vendorId, product);
    await _box?.delete(product.id);
  }

  static void _checkOwner(String vendorId, Product product) {
    if (vendorId.isEmpty || product.vendorId != vendorId) {
      throw const ProductStockException('Produk ini bukan milik toko Anda');
    }
  }
}
