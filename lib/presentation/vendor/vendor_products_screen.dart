// lib/presentation/vendor/vendor_products_screen.dart
//
// Kelola Produk (route /vendor/products): produk katalog milik toko user yang
// login (kategori → toko di RentalCatalog). Pemilik bisa mengatur stok sewa
// dan menandai tersedia/tidak; disimpan lokal (ProductStockService, Hive).
// Tambah/hapus produk tidak ada: produk berasal dari Mola Store API.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rentory/core/theme/app_icons.dart';

import '../../core/constants/app_constants.dart';
import '../../core/utils/format_utils.dart';
import '../../data/models/product.dart';
import '../../data/providers/vendor_providers.dart';
import '../../data/services/product_service.dart';
import '../../data/services/product_stock_service.dart';
import '../shared/product_image.dart';
import '../shared/rental_widgets.dart';

class VendorProductsScreen extends ConsumerWidget {
  const VendorProductsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vendorAsync = ref.watch(currentVendorProvider);
    final catalogAsync = ref.watch(catalogProvider);
    final vendor = vendorAsync.value;

    Widget body;
    if (catalogAsync.hasError && !catalogAsync.hasValue) {
      body = ApiErrorView(error: catalogAsync.error!, onRetry: () => ref.invalidate(catalogProvider));
    } else if (!catalogAsync.hasValue || vendorAsync.isLoading) {
      body = const Center(child: CircularProgressIndicator());
    } else if (vendor == null) {
      body = const EmptyState(
        icon: AppIcons.storefront,
        title: 'Toko tidak ditemukan',
        message: 'Akun ini belum terhubung ke toko.',
      );
    } else {
      final products = ProductStockService.productsOfVendor(catalogAsync.value!.products, vendor.id);
      final tersedia = products.where((p) => p.isAvailable).length;
      body = RefreshIndicator(
        onRefresh: () => ref.refresh(catalogProvider.future),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          children: [
            const _InfoBanner(),
            const SizedBox(height: 16),
            Text(
              '${products.length} produk • $tersedia tersedia',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            if (products.isEmpty)
              const SizedBox(
                height: 320,
                child: EmptyState(
                  icon: AppIcons.package,
                  title: 'Belum ada produk',
                  message: 'Belum ada produk di kategori milik toko ini pada Mola Store API.',
                ),
              )
            else
              for (final p in products) _ProductStockCard(product: p, vendorId: vendor.id),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Kelola Produk')),
      body: body,
    );
  }
}

class _InfoBanner extends StatelessWidget {
  const _InfoBanner();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.primaryContainer.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(AppIcons.info, size: 20, color: scheme.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Produk diambil dari Mola Store API sesuai kategori tokomu. '
              'Di sini kamu mengatur stok yang bisa disewa dan status tersedia; '
              'pengaturan disimpan di perangkat ini.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProductStockCard extends ConsumerStatefulWidget {
  final Product product;
  final String vendorId;
  const _ProductStockCard({required this.product, required this.vendorId});

  @override
  ConsumerState<_ProductStockCard> createState() => _ProductStockCardState();
}

class _ProductStockCardState extends ConsumerState<_ProductStockCard> {
  bool _busy = false;

  Future<void> _run(Future<void> Function() action, String success) async {
    setState(() => _busy = true);
    try {
      await action();
      ref.invalidate(catalogProvider);
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(success)));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal: $e')));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _toggle(bool aktif) => _run(
        () => ProductStockService.save(
          vendorId: widget.vendorId,
          product: widget.product,
          stok: widget.product.stok,
          aktif: aktif,
        ),
        aktif ? '${widget.product.nama} ditandai tersedia' : '${widget.product.nama} ditandai tidak tersedia',
      );

  Future<void> _editStock() async {
    final p = widget.product;
    final result = await showDialog<_StockResult>(
      context: context,
      builder: (_) => _StockDialog(
        nama: p.nama,
        stok: p.stok,
        customized: ProductStockService.settingFor(p.id) != null,
      ),
    );
    if (result == null || !mounted) return;
    if (result.reset) {
      await _run(() => ProductStockService.reset(vendorId: widget.vendorId, product: p), 'Stok kembali mengikuti Mola API');
    } else {
      await _run(
        () => ProductStockService.save(
          vendorId: widget.vendorId,
          product: p,
          stok: result.stok,
          aktif: p.status != AppConstants.statusNonaktif,
        ),
        'Stok ${p.nama} jadi ${result.stok}',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    final theme = Theme.of(context);
    final aktif = p.status != AppConstants.statusNonaktif;
    final customized = ProductStockService.settingFor(p.id) != null;
    final (label, color, _) = !aktif
        ? ('Tidak tersedia', Colors.grey, null)
        : p.stok > 0
            ? ('Stok ${p.stok}', Colors.green, null)
            : ('Stok habis', Colors.red, null);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 4, 12),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: SizedBox(width: 64, height: 64, child: ProductImage(url: p.foto.firstOrNull, iconSize: 24)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    p.nama,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${formatCurrency(p.hargaPerHari)}/hari',
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.primary),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      StatusChip((label, color, AppIcons.package)),
                      if (customized) StatusChip(('Diatur toko', theme.colorScheme.primary, AppIcons.pencil)),
                    ],
                  ),
                ],
              ),
            ),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Switch(value: aktif, onChanged: _busy ? null : _toggle),
                IconButton(
                  tooltip: 'Ubah stok',
                  onPressed: _busy ? null : _editStock,
                  icon: const Icon(AppIcons.pencil, size: 20),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StockResult {
  final int stok;
  final bool reset;
  const _StockResult({this.stok = 0, this.reset = false});
}

/// Dialog ubah stok sewa (+/− atau ketik angka).
class _StockDialog extends StatefulWidget {
  final String nama;
  final int stok;
  final bool customized;
  const _StockDialog({required this.nama, required this.stok, required this.customized});

  @override
  State<_StockDialog> createState() => _StockDialogState();
}

class _StockDialogState extends State<_StockDialog> {
  late final TextEditingController _ctrl = TextEditingController(text: '${widget.stok}');
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _step(int delta) {
    final v = ((int.tryParse(_ctrl.text) ?? 0) + delta).clamp(0, ProductStockService.maxStok);
    setState(() => _ctrl.text = '$v');
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Ubah Stok Sewa'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.nama, maxLines: 2, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 16),
            Row(
              children: [
                IconButton.outlined(onPressed: () => _step(-1), icon: const Icon(AppIcons.minus)),
                const SizedBox(width: 8),
                Expanded(
                  child: TextFormField(
                    controller: _ctrl,
                    textAlign: TextAlign.center,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: const InputDecoration(labelText: 'Unit', border: OutlineInputBorder()),
                    validator: (v) {
                      final n = int.tryParse(v ?? '');
                      if (n == null) return 'Wajib diisi';
                      if (n > ProductStockService.maxStok) return 'Maks ${ProductStockService.maxStok}';
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.outlined(onPressed: () => _step(1), icon: const Icon(AppIcons.plus)),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Stok 0 = habis; produk tetap tampil tapi tidak bisa dibooking.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
      actions: [
        if (widget.customized)
          TextButton(
            onPressed: () => Navigator.pop(context, const _StockResult(reset: true)),
            child: const Text('Ikuti API'),
          ),
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
        FilledButton(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              Navigator.pop(context, _StockResult(stok: int.parse(_ctrl.text)));
            }
          },
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}
