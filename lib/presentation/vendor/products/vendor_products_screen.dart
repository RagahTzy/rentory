// lib/presentation/vendor/products/vendor_products_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rentory/core/theme/app_icons.dart';
import '../../../core/auth/auth_state.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/format_utils.dart';
import '../../../data/mock/vendor_mock.dart';
import '../../../data/services/product_service.dart';
import '../../../data/models/product.dart';

class VendorProductsScreen extends ConsumerWidget {
  const VendorProductsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);
    final catalogAsync = ref.watch(catalogProvider);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kelola Produk'),
        actions: [
          IconButton(
            icon: const Icon(AppIcons.plus),
            tooltip: 'Tambah Produk',
            onPressed: () => _showAddProductDialog(context, ref),
          ),
          IconButton(
            icon: const Icon(AppIcons.filter),
            tooltip: 'Filter',
            onPressed: () => _showFilterDialog(context),
          ),
        ],
      ),
      body: _buildBody(authState, catalogAsync, context, ref),
    );
  }
  
  Widget _buildBody(AuthState authState, AsyncValue<Catalog> catalogAsync, BuildContext context, WidgetRef ref) {
    return authState.maybeWhen(
      authenticated: (user, profile) {
        final vendor = getVendorByUserId(user.id);
        if (vendor == null) {
          return const Center(child: Text('Toko tidak ditemukan'));
        }
        return _buildProductList(catalogAsync, vendor.id, context, ref);
      },
      orElse: () => const Center(child: CircularProgressIndicator()),
    );
  }
  
  Widget _buildProductList(AsyncValue<Catalog> catalogAsync, String vendorId, BuildContext context, WidgetRef ref) {
    return catalogAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
      data: (catalog) {
        final vendorProducts = catalog.products.where((p) => p.vendorId == vendorId).toList();
        
        if (vendorProducts.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(AppIcons.package, size: 64, color: Colors.grey.shade400),
                const SizedBox(height: 16),
                Text('Belum ada produk', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 8),
                Text('Tambah produk pertama Anda', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.grey.shade600)),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: () => _showAddProductDialog(context, ref),
                  icon: const Icon(AppIcons.plus),
                  label: const Text('Tambah Produk'),
                ),
              ],
            ),
          );
        }
        
        return RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(catalogProvider);
          },
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: vendorProducts.length,
            itemBuilder: (context, index) {
              final product = vendorProducts[index];
              return _ProductCard(product: product, vendorId: vendorId);
            },
          ),
        );
      },
    );
  }
  
  void _showFilterDialog(BuildContext context) {
    // TODO: Implement filter dialog
  }
  
  void _showAddProductDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => _AddProductDialog(vendorId: ''),
    );
  }
}

class _ProductCard extends ConsumerWidget {
  final Product product;
  final String vendorId;
  
  const _ProductCard({required this.product, required this.vendorId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: product.foto.isNotEmpty
                  ? Image.network(
                      product.foto.first,
                      width: 80,
                      height: 80,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _placeholderImage(theme),
                    )
                  : _placeholderImage(theme),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          product.nama,
                          style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: product.isAvailable ? Colors.green.withValues(alpha: 0.1) : Colors.grey.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          product.isAvailable ? 'Tersedia' : 'Habis',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: product.isAvailable ? Colors.green : Colors.grey,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'ID: ${product.id} \u2022 Stok: ${product.stok}',
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.6)),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(AppIcons.currencyCircleDollar, size: 14, color: theme.colorScheme.primary),
                      const SizedBox(width: 4),
                      Text(
                        'Harian: ${formatCurrency(product.hargaPerHari)}',
                        style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w500, color: theme.colorScheme.primary),
                      ),
                      const SizedBox(width: 12),
                      Icon(AppIcons.currencyCircleDollar, size: 14, color: Colors.green),
                      const SizedBox(width: 4),
                      Text(
                        'Mingguan: ${formatCurrency(product.hargaPerMinggu)}',
                        style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w500, color: Colors.green),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            PopupMenuButton<String>(
              icon: Icon(AppIcons.threeDots, color: theme.colorScheme.onSurface.withValues(alpha: 0.6)),
              onSelected: (value) => _handleAction(context, value),
              itemBuilder: (context) => [
                const PopupMenuItem(value: 'edit', child: Row(children: [Icon(AppIcons.pencil, size: 18), SizedBox(width: 8), Text('Edit')])),
                const PopupMenuItem(value: 'toggle', child: Row(children: [Icon(AppIcons.eye, size: 18), SizedBox(width: 8), Text('Sembunyikan/Tampilkan')])),
                const PopupMenuItem(value: 'delete', child: Row(children: [Icon(AppIcons.trash, size: 18, color: Colors.red), SizedBox(width: 8), Text('Hapus', style: TextStyle(color: Colors.red))])),
              ],
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _placeholderImage(ThemeData theme) {
    return Container(
      width: 80,
      height: 80,
      color: theme.colorScheme.surfaceContainerHighest,
      child: Icon(AppIcons.image, size: 32, color: theme.colorScheme.onSurface.withValues(alpha: 0.4)),
    );
  }
  
  void _handleAction(BuildContext context, String action) {
    switch (action) {
      case 'edit':
        _showEditDialog(context);
        break;
      case 'toggle':
        _toggleAvailability(context);
        break;
      case 'delete':
        _confirmDelete(context);
        break;
    }
  }
  
  void _showEditDialog(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Edit produk ${product.nama}')),
    );
  }
  
  void _toggleAvailability(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Toggle ketersediaan ${product.nama}')),
    );
  }
  
  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Produk'),
        content: Text('Hapus ${product.nama}? Produk yang dihapus tidak bisa dikembalikan.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Produk ${product.nama} dihapus')),
              );
            },
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }
}

class _AddProductDialog extends ConsumerStatefulWidget {
  final String vendorId;
  
  const _AddProductDialog({required this.vendorId});

  @override
  ConsumerState<_AddProductDialog> createState() => _AddProductDialogState();
}

class _AddProductDialogState extends ConsumerState<_AddProductDialog> {
  final _formKey = GlobalKey<FormState>();
  String _selectedProductId = '';
  int _hargaHarian = 0;
  bool _isAvailable = true;

  @override
  Widget build(BuildContext context) {
    final catalogAsync = ref.watch(catalogProvider);
    
    return AlertDialog(
      title: const Text('Tambah Produk ke Toko'),
      content: SizedBox(
        width: 400,
        child: catalogAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Text('Error: $e'),
          data: (catalog) {
            final availableProducts = catalog.products.where((p) => p.vendorId == widget.vendorId && !p.isAvailable).toList();
            
            if (availableProducts.isEmpty) {
              return const Text('Semua produk sudah ditambahkan ke toko Anda.');
            }
            
            return Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<String>(
                    value: _selectedProductId.isEmpty ? null : _selectedProductId,
                    decoration: const InputDecoration(labelText: 'Pilih Produk', border: OutlineInputBorder()),
                    items: availableProducts.map((p) => DropdownMenuItem(
                      value: p.id,
                      child: Text(p.nama),
                    )).toList(),
                    onChanged: (v) => setState(() => _selectedProductId = v ?? ''),
                    validator: (v) => v == null || v.isEmpty ? 'Pilih produk' : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    initialValue: _hargaHarian.toString(),
                    decoration: const InputDecoration(labelText: 'Harga Harian (Rp)', border: OutlineInputBorder(), prefixText: 'Rp '),
                    keyboardType: TextInputType.number,
                    onChanged: (v) => _hargaHarian = int.tryParse(v) ?? 0,
                    validator: (v) => v == null || v.isEmpty ? 'Wajib diisi' : null,
                  ),
                  const SizedBox(height: 16),
                  SwitchListTile(
                    title: const Text('Tersedia untuk disewa'),
                    value: _isAvailable,
                    onChanged: (v) => setState(() => _isAvailable = v),
                  ),
                ],
              ),
            );
          },
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
        FilledButton(
          onPressed: () => _submit(context),
          child: const Text('Tambah'),
        ),
      ],
    );
  }
  
  void _submit(BuildContext context) {
    if (_formKey.currentState!.validate()) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Produk ditambahkan dengan harga Rp ${formatNumber(_hargaHarian)}/hari')),
      );
    }
  }
}

String formatNumber(int n) => n.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.');