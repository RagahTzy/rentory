class RentalCategory {
  final String vendorId;
  final String label;
  final String? aturanKhusus;
  const RentalCategory({required this.vendorId, required this.label, this.aturanKhusus});
}

class RentalCatalog {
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
  };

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

  static const int kursUsd = 16000;

  static const double tarifHarianPersen = 1;
  static const int tarifHarianMinimum = 10000;

  static const int hariBayarPerMinggu = 6;

  static bool isRentableByMolaId(int categoryId) => molaCategories.containsKey(categoryId);

  static bool isRentable(String category) => nameCategories.containsKey(category.toLowerCase());

  static RentalCategory? getByMolaCategoryId(int categoryId) => molaCategories[categoryId];

  static RentalCategory? getByName(String name) => nameCategories[name.toLowerCase()];

  static String? labelForMolaId(int categoryId) => molaCategories[categoryId]?.label;

  static String labelFor(String category) => nameCategories[category.toLowerCase()]?.label ?? category;

  static int hargaPerHari(num hargaBarangIdr) {
    final rupiah = hargaBarangIdr * tarifHarianPersen / 100;
    final dibulatkan = (rupiah / 1000).round() * 1000;
    return dibulatkan < tarifHarianMinimum ? tarifHarianMinimum : dibulatkan;
  }
}
