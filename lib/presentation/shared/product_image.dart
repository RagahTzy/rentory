// lib/presentation/shared/product_image.dart
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:rentory/core/theme/app_icons.dart';

import '../../data/models/product.dart';
import '../../data/services/product_service.dart';

/// Foto produk dari CDN Mola Store API (di-cache), dengan placeholder bila kosong/gagal.
class ProductImage extends StatelessWidget {
  final String? url;
  final double iconSize;
  const ProductImage({super.key, required this.url, this.iconSize = 32});

  /// Foto pertama produk (untuk kartu / thumbnail).
  ProductImage.of(Product product, {super.key, this.iconSize = 32})
      : url = product.foto.isEmpty ? null : product.foto.first;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final placeholder = ColoredBox(
      color: scheme.surfaceContainerHighest,
      child: Center(child: Icon(AppIcons.package, size: iconSize, color: scheme.primary)),
    );
    final src = url;
    if (src == null || src.isEmpty) return placeholder;
    final broken = ColoredBox(
      color: scheme.surfaceContainerHighest,
      child: Center(child: Icon(AppIcons.image, size: iconSize, color: scheme.outline)),
    );
    // Web: server gambar Mola (/storage/...) tidak mengirim header CORS, jadi
    // unduhan byte oleh Flutter web selalu gagal. `fallback` menampilkan gambar
    // lewat elemen <img> browser (tanpa CORS; SVG juga ikut tampil).
    if (kIsWeb) {
      return Image.network(
        src,
        fit: BoxFit.cover,
        width: double.infinity,
        webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
        loadingBuilder: (_, child, progress) => progress == null ? child : placeholder,
        errorBuilder: (_, _, _) => broken,
      );
    }
    // HP: 5 produk Mola (Aksesoris) berupa SVG → tidak bisa didekode Image biasa.
    if (Uri.tryParse(src)?.path.toLowerCase().endsWith('.svg') ?? false) {
      return SvgPicture.network(
        src,
        fit: BoxFit.cover,
        width: double.infinity,
        placeholderBuilder: (_) => placeholder,
        errorBuilder: (_, _, _) => broken,
      );
    }
    return CachedNetworkImage(
      imageUrl: src,
      fit: BoxFit.cover,
      width: double.infinity,
      placeholder: (_, _) => placeholder,
      errorWidget: (_, _, _) => broken,
    );
  }
}

/// Foto kecil produk (dari katalog Mola API) untuk kartu booking / sewa.
class ProductThumb extends ConsumerWidget {
  final String productId;
  final double size;
  const ProductThumb(this.productId, {super.key, this.size = 48});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final product = ref.watch(productDetailProvider(productId)).value;
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: SizedBox.square(
        dimension: size,
        child: product == null
            ? const ProductImage(url: null, iconSize: 22)
            : ProductImage.of(product, iconSize: 22),
      ),
    );
  }
}

/// Tampilan standar saat katalog API gagal dimuat.
class ApiErrorView extends StatelessWidget {
  final Object error;
  final VoidCallback onRetry;
  const ApiErrorView({super.key, required this.error, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(AppIcons.warningCircle, size: 48, color: Theme.of(context).colorScheme.error),
            const SizedBox(height: 12),
            Text('$error', textAlign: TextAlign.center),
            const SizedBox(height: 12),
            FilledButton.tonal(onPressed: onRetry, child: const Text('Coba Lagi')),
          ],
        ),
      ),
    );
  }
}
