// lib/presentation/shared/product_name.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/services/product_service.dart';

/// Nama produk dari katalog Mola API (dulu kartu menulis "Produk ID: 13").
/// Selama memuat / gagal, tampil "Produk #id".
class ProductName extends ConsumerWidget {
  final String productId;
  final String suffix;
  final TextStyle? style;
  const ProductName(this.productId, {super.key, this.suffix = '', this.style});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final name = ref.watch(productDetailProvider(productId)).value?.nama ?? 'Produk #$productId';
    return Text('$name$suffix', style: style, maxLines: 2, overflow: TextOverflow.ellipsis);
  }
}
