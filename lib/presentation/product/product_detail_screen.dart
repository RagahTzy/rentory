// lib/presentation/product/product_detail_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rentory/core/theme/app_icons.dart';
import '../../core/utils/format_utils.dart';
import '../../data/models/product.dart';
import '../../data/models/vendor.dart';
import '../../data/services/product_service.dart';
import '../../data/services/vendor_service.dart';
import '../shared/product_image.dart';
import '../chat/chat_providers.dart';
import 'favorite_button.dart';
import '../../data/services/rental_hive_service.dart';
import '../../data/services/platform_service.dart';

/// Rata-rata & jumlah ulasan produk dari Hive (ulasan penyewa).
final productRatingProvider = FutureProvider.autoDispose.family<({double avg, int count}), String>((ref, id) async {
  try {
    final reviews = await RentalHiveService.getReviewsByProduct(id);
    if (reviews.isEmpty) return (avg: 0.0, count: 0);
    return (avg: reviews.fold<int>(0, (s, r) => s + r.rating) / reviews.length, count: reviews.length);
  } catch (_) {
    return (avg: 0.0, count: 0);
  }
});

class ProductDetailScreen extends ConsumerStatefulWidget {
  final String productId;
  const ProductDetailScreen({super.key, required this.productId});

  @override
  ConsumerState<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends ConsumerState<ProductDetailScreen> {
  int _currentImageIndex = 0;

  @override
  Widget build(BuildContext context) {
    // GET /auth/products/{id} (atau dari katalog yang sudah dimuat).
    final provider = productDetailProvider(widget.productId);
    return ref.watch(provider).when(
          loading: () => Scaffold(appBar: AppBar(), body: const Center(child: CircularProgressIndicator())),
          error: (e, _) => Scaffold(
            appBar: AppBar(title: const Text('Produk')),
            body: ApiErrorView(error: e, onRetry: () => ref.invalidate(provider)),
          ),
          data: _buildDetail,
        );
  }

  Widget _buildDetail(Product product) {
    final vendor = VendorService.vendorById(product.vendorId);
    // categoryId = ID kategori Mola (angka) → label sewa (bukan RentalCatalog.labelFor, yang mencari nama).
    final rating = ref.watch(productRatingProvider(product.id)).value ?? (avg: 0.0, count: 0);
    final categoryLabel =
        ProductService.rentalCategoryFor(int.tryParse(product.categoryId) ?? -1)?.label ?? product.categoryId;

    return Scaffold(
      appBar: AppBar(
        title: Text(product.nama, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [FavoriteButton(productId: product.id)],
      ),
      bottomNavigationBar: _buildBottomBar(context, product, vendor),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image Gallery
            _buildImageGallery(product),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title & Rating
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(product.nama, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
                            const SizedBox(height: 4),
                            if (vendor != null) ...[
                              Row(
                                children: [
                                  Icon(AppIcons.storefront, size: 16, color: Theme.of(context).colorScheme.primary),
                                  const SizedBox(width: 4),
                                  Text(vendor.namaToko, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.w500)),
                                ],
                              ),
                              const SizedBox(height: 4),
                            ],
                            // Rating dari ulasan penyewa (Hive); Mola API tidak punya rating.
                            // Wrap: dulu Row bisa meluap di HP sempit.
                            Wrap(
                              spacing: 12,
                              runSpacing: 6,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                InkWell(
                                  onTap: () => context.push('/review/product/${product.id}'),
                                  borderRadius: BorderRadius.circular(6),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(AppIcons.starFill, size: 16, color: Colors.amber),
                                      const SizedBox(width: 4),
                                      Text(
                                        rating.count == 0 ? 'Belum ada ulasan' : rating.avg.toStringAsFixed(1),
                                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                                      ),
                                      if (rating.count > 0) ...[
                                        const SizedBox(width: 6),
                                        Text(
                                          '(${rating.count} ulasan)',
                                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                                color: Theme.of(context).colorScheme.primary,
                                                decoration: TextDecoration.underline,
                                              ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                                if (vendor != null)
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: vendor.isActive ? Colors.green.withValues(alpha: 0.1) : Colors.orange.withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      vendor.isActive ? 'Aktif' : 'Menunggu Verifikasi',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: vendor.isActive ? Colors.green : Colors.orange,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Price & Duration Options
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Harga Sewa', style: Theme.of(context).textTheme.labelMedium?.copyWith(color: Theme.of(context).colorScheme.onPrimaryContainer.withValues(alpha: 0.7))),
                                Text(
                                  formatCurrency(product.hargaPerHari),
                                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: Theme.of(context).colorScheme.primary,
                                  ),
                                ),
                              ],
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text('/ hari', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.onPrimaryContainer.withValues(alpha: 0.7))),
                                if (product.hargaPerJam != null)
                                  Text(
                                    '${formatCurrency(product.hargaPerJam!)}/jam',
                                    style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.onPrimaryContainer.withValues(alpha: 0.7)),
                                  ),
                                if (product.hargaPerMinggu > 0)
                                  Text(
                                    '${formatCurrency(product.hargaPerMinggu)}/minggu',
                                    style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.onPrimaryContainer.withValues(alpha: 0.7)),
                                  ),
                              ],
                            ),
                          ],
                        ),
                        if (product.hargaPerJam != null || product.hargaPerMinggu > 0) ...[
                          const SizedBox(height: 12),
                          const Divider(height: 1),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              _PriceOption(label: 'Per Jam', price: formatCurrency(product.hargaPerJam ?? 0)),
                              _PriceOption(label: 'Per Hari', price: formatCurrency(product.hargaPerHari)),
                              _PriceOption(label: 'Per Minggu', price: formatCurrency(product.hargaPerMinggu)),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Description
                  Text('Deskripsi', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  Text(product.deskripsi, style: Theme.of(context).textTheme.bodyMedium),
                  const SizedBox(height: 16),

                  // Special Rules
                  if (product.aturanKhusus != null && product.aturanKhusus!.isNotEmpty) ...[
                    Text('Aturan Khusus', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.amber.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.amber.withValues(alpha: 0.3)),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(AppIcons.warning, size: 20, color: Colors.amber.shade700),
                          const SizedBox(width: 8),
                          Expanded(child: Text(product.aturanKhusus!, style: Theme.of(context).textTheme.bodyMedium)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  // Vendor Info
                  if (vendor != null) ...[
                    Text('Info Toko', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 12),
                    InkWell(
                      onTap: () => context.push('/review/vendor/${vendor.id}'),
                      borderRadius: BorderRadius.circular(12),
                      child: _VendorInfoCard(vendor: vendor),
                    ),
                    const SizedBox(height: 16),
                  ],

                  // Category
                  Row(
                    children: [
                      Icon(AppIcons.tag, size: 18, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6)),
                      const SizedBox(width: 8),
                      Text('Kategori: $categoryLabel', style: Theme.of(context).textTheme.bodyMedium),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImageGallery(Product product) {
    if (product.foto.isEmpty) {
      return Container(
        height: 280,
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        child: Center(child: Icon(AppIcons.package, size: 64, color: Theme.of(context).colorScheme.primary)),
      );
    }

    return Stack(
      children: [
        SizedBox(
          height: 280,
          child: PageView.builder(
            itemCount: product.foto.length,
            onPageChanged: (i) => setState(() => _currentImageIndex = i),
            itemBuilder: (context, index) => ProductImage(url: product.foto[index], iconSize: 64),
          ),
        ),
        if (product.foto.length > 1)
          Positioned(
            bottom: 12,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                product.foto.length,
                (index) => Container(
                  width: 8,
                  height: 8,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _currentImageIndex == index ? Colors.white : Colors.white.withValues(alpha: 0.5),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildBottomBar(BuildContext context, Product product, Vendor? vendor) {
    final takenDown = PlatformService.isProductTakenDownNow(product.id);
    if (vendor == null || !vendor.isActive || !product.isAvailable || takenDown) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          border: Border(top: BorderSide(color: Theme.of(context).dividerColor)),
        ),
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: null,
                child: Text(takenDown
                    ? 'Diturunkan Admin'
                    : (product.status == 'maintenance' ? 'Sedang Diperbaiki' : 'Tidak Tersedia')),
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border(top: BorderSide(color: Theme.of(context).dividerColor)),
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 8, offset: const Offset(0, -2))],
      ),
      child: Row(
        children: [
          Expanded(
            // .icon membuat label Flexible; padding dikecilkan karena tombol ini
            // hanya ~1/3 lebar layar (dulu overflow di layar HP 360px).
            child: OutlinedButton.icon(
              onPressed: () => openChatWithStore(context, ref, vendor),
              style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14)),
              icon: const Icon(AppIcons.chatCircle, size: 18),
              label: const Text('Tanya', maxLines: 1, overflow: TextOverflow.ellipsis),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: FilledButton(
              onPressed: () => context.push('/booking/create/${product.id}'),
              child: const Text('Sewa Sekarang'),
            ),
          ),
        ],
      ),
    );
  }
}

class _PriceOption extends StatelessWidget {
  final String label;
  final String price;

  const _PriceOption({required this.label, required this.price});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label, style: Theme.of(context).textTheme.labelSmall?.copyWith(color: Theme.of(context).colorScheme.onPrimaryContainer.withValues(alpha: 0.7))),
        const SizedBox(height: 4),
        Text(price, style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700, color: Theme.of(context).colorScheme.primary)),
      ],
    );
  }
}

class _VendorInfoCard extends StatelessWidget {
  final Vendor vendor;

  const _VendorInfoCard({required this.vendor});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                  child: Icon(AppIcons.storefront, color: Theme.of(context).colorScheme.primary),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(vendor.namaToko, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                      Text('${vendor.kota} • ${vendor.alamat}', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6))),
                    ],
                  ),
                ),
                Column(
                  children: [
                    Icon(AppIcons.star, color: Colors.amber),
                    Text('${vendor.ratingRata}', style: const TextStyle(fontWeight: FontWeight.w600)),
                    Text('(${vendor.totalReview})', style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _InfoItem(icon: AppIcons.clock, label: 'Buka', value: vendor.jamOperasional),
                ),
                Expanded(
                  child: _InfoItem(icon: AppIcons.phone, label: 'Kontak', value: vendor.kontak),
                ),
                Expanded(
                  child: _InfoItem(
                    icon: vendor.canAntar ? AppIcons.truck : AppIcons.package,
                    label: 'Ambil',
                    value: vendor.canAntar ? 'Diantar & Ambil' : 'Hanya Ambil',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoItem({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
        const SizedBox(height: 4),
        Text(label, style: Theme.of(context).textTheme.labelSmall?.copyWith(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6))),
        // Nilai satu kata (jam "07:00-23:00", no. HP) dikecilkan agar muat satu
        // baris; dulu dipotong di tengah ("23:0│0"). Yang berspasi boleh turun baris.
        if (value.contains(' '))
          Text(value, style: Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w500), textAlign: TextAlign.center)
        else
          FittedBox(fit: BoxFit.scaleDown, child: Text(value, maxLines: 1, softWrap: false, style: Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w500))),
      ],
    );
  }
}