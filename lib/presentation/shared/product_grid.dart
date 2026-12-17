// lib/presentation/shared/product_grid.dart
//
// Grid kartu produk (Beranda & Cari). Dulu tinggi kartu dikunci dengan
// `childAspectRatio: 0.72` → di HP yang hurufnya diperbesar teks meluber
// ke bawah ("BOTTOM OVERFLOWED BY 41 PIXELS"). Sekarang tinggi kartu =
// foto 16:10 + blok teks yang ikut skala huruf, dan foto mengisi sisa ruang
// (kalau hitungan meleset sedikit, foto yang menyesuaikan — bukan teks).

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:go_router/go_router.dart';
import 'package:rentory/core/theme/app_icons.dart';

import '../../core/utils/format_utils.dart';
import '../../data/models/product.dart';
import '../../data/services/vendor_service.dart';
import 'product_image.dart';

/// Grid 2 kolom untuk [ProductGridCard].
class ProductGridDelegate extends SliverGridDelegate {
  final TextScaler textScaler;
  final double spacing;
  const ProductGridDelegate({required this.textScaler, this.spacing = 12});

  factory ProductGridDelegate.of(BuildContext context) =>
      ProductGridDelegate(textScaler: MediaQuery.textScalerOf(context));

  /// Tinggi blok teks kartu: 5 baris teks 12 sp (nama 2 baris, toko, rating,
  /// harga) + jarak antar-baris + padding.
  double get _textBlock => textScaler.scale(12) * 1.45 * 5 + 16 + 20 + 4;

  @override
  SliverGridLayout getLayout(SliverConstraints constraints) {
    final width = (constraints.crossAxisExtent - spacing) / 2;
    final height = width * 10 / 16 + _textBlock;
    return SliverGridRegularTileLayout(
      crossAxisCount: 2,
      mainAxisStride: height + spacing,
      crossAxisStride: width + spacing,
      childMainAxisExtent: height,
      childCrossAxisExtent: width,
      reverseCrossAxis: axisDirectionIsReversed(constraints.crossAxisDirection),
    );
  }

  @override
  bool shouldRelayout(ProductGridDelegate oldDelegate) =>
      oldDelegate.textScaler != textScaler || oldDelegate.spacing != spacing;
}

/// Kartu produk: foto, nama, toko, rating, harga per hari. Ketuk → detail.
class ProductGridCard extends StatelessWidget {
  final Product product;
  const ProductGridCard({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurface.withValues(alpha: 0.6);
    final vendor = VendorService.vendorById(product.vendorId);

    return Card(
      margin: EdgeInsets.zero, // jarak antar kartu sudah diatur grid
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/product/${product.id}'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: ProductImage.of(product)),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.nama,
                    style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  if (vendor != null)
                    Text(
                      vendor.namaToko,
                      style: theme.textTheme.bodySmall?.copyWith(color: muted),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(AppIcons.star, size: 12, color: Colors.amber),
                      const SizedBox(width: 2),
                      Text('${product.ratingRata}', style: theme.textTheme.bodySmall),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '${product.totalReview} review',
                          style: theme.textTheme.bodySmall?.copyWith(color: muted),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${formatCurrency(product.hargaPerHari)}/hari',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
