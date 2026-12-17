// lib/presentation/product/favorites_screen.dart
//
// Barang favorit user (ID di Hive, data barang dari katalog Mola API).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_icons.dart';
import '../../core/utils/format_utils.dart';
import '../../data/models/product.dart';
import '../../data/services/product_service.dart';
import '../../data/services/vendor_service.dart';
import '../shared/product_image.dart';
import '../shared/ui_kit.dart';
import 'favorite_button.dart';

class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ids = ref.watch(wishlistProvider);
    final catalog = ref.watch(catalogProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Favorit')),
      body: switch ((ids, catalog)) {
        (AsyncData(value: final ids), AsyncData(value: final catalog)) => () {
            final products = [for (final id in ids) ?catalog.byId(id)];
            if (products.isEmpty) {
              return EmptyState(
                icon: AppIcons.heart,
                title: 'Belum ada favorit',
                subtitle: 'Ketuk ikon hati di halaman barang untuk menyimpannya di sini.',
                action: FilledButton.icon(
                  onPressed: () => context.go('/home'),
                  icon: const Icon(AppIcons.magnifyingGlass, size: 18),
                  label: const Text('Jelajahi Barang'),
                ),
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: products.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, i) => _FavoriteCard(product: products[i]),
            );
          }(),
        (AsyncError(:final error), _) || (_, AsyncError(:final error)) =>
          ApiErrorView(error: error, onRetry: () => ref.invalidate(catalogProvider)),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}

class _FavoriteCard extends StatelessWidget {
  final Product product;
  const _FavoriteCard({required this.product});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final vendor = VendorService.vendorById(product.vendorId);
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/product/${product.id}'),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: SizedBox.square(dimension: 76, child: ProductImage.of(product, iconSize: 26)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.nama,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    if (vendor != null)
                      Row(
                        children: [
                          Icon(AppIcons.storefront, size: 14, color: theme.colorScheme.onSurfaceVariant),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              vendor.namaToko,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                            ),
                          ),
                        ],
                      ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          '${formatCurrency(product.hargaPerHari)}/hari',
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (!product.isAvailable)
                          StatusPill(label: 'Tidak tersedia', color: theme.colorScheme.error),
                      ],
                    ),
                  ],
                ),
              ),
              FavoriteButton(productId: product.id),
            ],
          ),
        ),
      ),
    );
  }
}
