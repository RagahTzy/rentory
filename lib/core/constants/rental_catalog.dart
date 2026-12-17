// lib/core/constants/rental_catalog.dart
//
// TAMBAHAN khusus aplikasi sewa yang TIDAK ADA di API Mola.
// Data produk (nama, deskripsi, harga barang, stok, foto) berasal dari API Mola.
// File ini mengatur:
//   1. Kategori Mola (numeric ID) yang disewakan → toko pemilik & label.
//   2. Rumus tarif sewa (Rp/hari) dari harga barang (IDR).
//   3. Aturan khusus sewa per kategori.

class RentalCategory {
  final String vendorId;
  final String label; // nama kategori versi Indonesia
  final String? aturanKhusus;
  const RentalCategory({required this.vendorId, required this.label, this.aturanKhusus});
}

class RentalCatalog {
  /// Mapping kategori Mola (numeric ID) → RentalCategory.
  /// ID sesuai GET /categories (dicek 2026-12-16). Daftar kategori lengkap
  /// tercetak di konsol debug saat katalog dimuat ("[Rentory] ... kategori Mola").
  /// Tidak disewakan: 2 Fashion, 7–13 kue/minuman/hampers, 15 Photocard.
  /// vnd_003 TechRent (status menunggu) sengaja belum diberi kategori.
  static const Map<int, RentalCategory> molaCategories = {
    1: RentalCategory(
      vendorId: 'vnd_001',
      label: 'Elektronik',
      aturanKhusus: 'Dilarang meng-install ulang sistem operasi. Kerusakan layar ditanggung penyewa.',
    ),
    4: RentalCategory(vendorId: 'vnd_001', label: 'Aksesoris Gadget'),
    5: RentalCategory(
      vendorId: 'vnd_002',
      label: 'Olahraga & Outdoor',
      aturanKhusus: 'Kembalikan dalam keadaan bersih. Kerusakan akibat pemakaian tidak wajar ditanggung penyewa.',
    ),
    3: RentalCategory(vendorId: 'vnd_004', label: 'Peralatan Rumah'),
    6: RentalCategory(vendorId: 'vnd_004', label: 'Dekorasi Rumah'),
    99: RentalCategory(
      vendorId: 'vnd_004',
      label: 'Mobil',
      aturanKhusus: 'Wajib menunjukkan SIM A & KTP asli saat pengambilan. BBM ditanggung penyewa.',
    ),
    // Contoh lama (DummyJSON, tidak dipakai):
    // 1: RentalCategory(vendorId: 'vnd_001', label: 'Smartphone'),
    // 2: RentalCategory(vendorId: 'vnd_001', label: 'Tablet'),
    // 3: RentalCategory(vendorId: 'vnd_001', label: 'Aksesoris Gadget'),
    // 4: RentalCategory(vendorId: 'vnd_002', label: 'Olahraga & Outdoor'),
    // 5: RentalCategory(vendorId: 'vnd_002', label: 'Kacamata Outdoor'),
    // 6: RentalCategory(
    //       vendorId: 'vnd_003',
    //       label: 'Laptop',
    //       aturanKhusus: 'Dilarang meng-install ulang sistem operasi. Kerusakan layar ditanggung penyewa.',
    //     ),
    // 7: RentalCategory(
    //       vendorId: 'vnd_004',
    //       label: 'Mobil',
    //       aturanKhusus: 'Wajib menunjukkan SIM A & KTP asli saat pengambilan. BBM ditanggung penyewa.',
    //     ),
    // 8: RentalCategory(
    //       vendorId: 'vnd_004',
    //       label: 'Motor',
    //       aturanKhusus: 'Wajib menunjukkan SIM C & KTP asli saat pengambilan. Helm disediakan 2 buah.',
    //     ),
  };

  /// Fallback: mapping nama kategori (slug/nama) ke rental category.
  /// Digunakan kalau numeric ID tidak cocok.
  static const Map<String, RentalCategory> nameCategories = {
    'smartphone': RentalCategory(vendorId: 'vnd_001', label: 'Smartphone'),
    'smartphones': RentalCategory(vendorId: 'vnd_001', label: 'Smartphone'),
    'tablet': RentalCategory(vendorId: 'vnd_001', label: 'Tablet'),
    'tablets': RentalCategory(vendorId: 'vnd_001', label: 'Tablet'),
    'mobile-accessories': RentalCategory(vendorId: 'vnd_001', label: 'Aksesoris Gadget'),
    'aksesoris-gadget': RentalCategory(vendorId: 'vnd_001', label: 'Aksesoris Gadget'),
    'sports-accessories': RentalCategory(vendorId: 'vnd_002', label: 'Olahraga & Outdoor'),
    'olahraga-outdoor': RentalCategory(vendorId: 'vnd_002', label: 'Olahraga & Outdoor'),
    'sunglasses': RentalCategory(vendorId: 'vnd_002', label: 'Kacamata Outdoor'),
    'kacamata-outdoor': RentalCategory(vendorId: 'vnd_002', label: 'Kacamata Outdoor'),
    'laptop': RentalCategory(
      vendorId: 'vnd_003',
      label: 'Laptop',
      aturanKhusus: 'Dilarang meng-install ulang sistem operasi. Kerusakan layar ditanggung penyewa.',
    ),
    'laptops': RentalCategory(
      vendorId: 'vnd_003',
      label: 'Laptop',
      aturanKhusus: 'Dilarang meng-install ulang sistem operasi. Kerusakan layar ditanggung penyewa.',
    ),
    'vehicle': RentalCategory(
      vendorId: 'vnd_004',
      label: 'Mobil',
      aturanKhusus: 'Wajib menunjukkan SIM A & KTP asli saat pengambilan. BBM ditanggung penyewa.',
    ),
    'mobil': RentalCategory(
      vendorId: 'vnd_004',
      label: 'Mobil',
      aturanKhusus: 'Wajib menunjukkan SIM A & KTP asli saat pengambilan. BBM ditanggung penyewa.',
    ),
    'motorcycle': RentalCategory(
      vendorId: 'vnd_004',
      label: 'Motor',
      aturanKhusus: 'Wajib menunjukkan SIM C & KTP asli saat pengambilan. Helm disediakan 2 buah.',
    ),
    'motor': RentalCategory(
      vendorId: 'vnd_004',
      label: 'Motor',
      aturanKhusus: 'Wajib menunjukkan SIM C & KTP asli saat pengambilan. Helm disediakan 2 buah.',
    ),
  };

  /// Kurs USD→IDR (untuk kompatibilitas lama, Mola API sudah pakai IDR).
  static const int kursUsd = 16000;

  /// Tarif sewa per hari = 1% dari harga barang (dibulatkan ke Rp1.000).
  static const double tarifHarianPersen = 1;
  static const int tarifHarianMinimum = 10000;

  /// Sewa mingguan = 6x tarif harian (gratis 1 hari).
  static const int hariBayarPerMinggu = 6;

  /// Cek apakah kategori Mola (by numeric ID) disewakan.
  static bool isRentableByMolaId(int categoryId) => molaCategories.containsKey(categoryId);

  /// Cek apakah kategori (by name/slug) disewakan.
  static bool isRentable(String category) => nameCategories.containsKey(category.toLowerCase());

  /// Ambil RentalCategory by Mola numeric ID.
  static RentalCategory? getByMolaCategoryId(int categoryId) => molaCategories[categoryId];

  /// Ambil RentalCategory by name/slug (fallback).
  static RentalCategory? getByName(String name) => nameCategories[name.toLowerCase()];

  /// Label untuk Mola numeric ID.
  static String? labelForMolaId(int categoryId) => molaCategories[categoryId]?.label;

  /// Label untuk name/slug.
  static String labelFor(String category) => nameCategories[category.toLowerCase()]?.label ?? category;

  /// Hitung harga sewa per hari dari harga barang (IDR).
  /// Mola API price sudah dalam IDR, jadi tidak perlu konversi USD.
  static int hargaPerHari(num hargaBarangIdr) {
    final rupiah = hargaBarangIdr * tarifHarianPersen / 100;
    final dibulatkan = (rupiah / 1000).round() * 1000;
    return dibulatkan < tarifHarianMinimum ? tarifHarianMinimum : dibulatkan;
  }
}