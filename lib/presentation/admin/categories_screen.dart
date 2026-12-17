// lib/presentation/admin/categories_screen.dart
//
// Kelola Kategori (DESIGN.md §C.4). Kategori master dari Mola Store API
// (GET /categories); admin aplikasi mengatur kategori mana yang DISEWAKAN,
// dikelola toko mana, dan labelnya. Disimpan di Hive (PlatformService) dan
// menimpa peta bawaan RentalCatalog — katalog penyewa langsung ikut berubah.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/rental_catalog.dart';
import '../../core/theme/app_icons.dart';
import '../../data/models/api_models.dart';
import '../../data/models/vendor.dart';
import '../../data/services/platform_service.dart';
import '../../data/services/product_service.dart';
import '../../data/services/vendor_service.dart';
import '../shared/product_image.dart';
import '../shared/ui_kit.dart';

class CategoriesScreen extends ConsumerStatefulWidget {
  const CategoriesScreen({super.key});

  @override
  ConsumerState<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends ConsumerState<CategoriesScreen> {
  Future<void> _edit(MolaCategory c) async {
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _CategorySheet(category: c),
    );
    if (saved == true) {
      ref.invalidate(catalogProvider);
      if (mounted) setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Kelola Kategori')),
      body: ref.watch(catalogProvider).when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => ApiErrorView(error: e, onRetry: () => ref.invalidate(catalogProvider)),
            data: (catalog) {
              final cats = [...catalog.apiCategories]..sort((a, b) {
                  final ra = ProductService.rentalCategoryFor(a.id) != null ? 0 : 1;
                  final rb = ProductService.rentalCategoryFor(b.id) != null ? 0 : 1;
                  return ra != rb ? ra - rb : a.name.compareTo(b.name);
                });
              final rentable = cats.where((c) => ProductService.rentalCategoryFor(c.id) != null).length;
              if (cats.isEmpty) return const EmptyState(icon: AppIcons.tag, title: 'Tidak ada kategori dari API');

              return RefreshIndicator(
                onRefresh: () => ref.refresh(catalogProvider.future),
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    TwoColumn(children: [
                      StatTile(icon: AppIcons.tag, label: 'Kategori di Mola API', value: '${cats.length}', color: theme.colorScheme.primary),
                      StatTile(icon: AppIcons.checkCircle, label: 'Disewakan', value: '$rentable', color: Colors.green.shade700),
                    ]),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primaryContainer.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(AppIcons.info, size: 18, color: theme.colorScheme.primary),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Daftar kategori berasal dari Mola Store API. Di sini kamu mengatur kategori yang disewakan '
                              'dan toko pengelolanya; perubahan langsung tampil di katalog penyewa.',
                              style: theme.textTheme.bodySmall,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    for (final c in cats) ...[
                      _CategoryCard(category: c, productCount: catalog.apiProductCount[c.id] ?? 0, onTap: () => _edit(c)),
                      const SizedBox(height: 10),
                    ],
                  ],
                ),
              );
            },
          ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  final MolaCategory category;
  final int productCount;
  final VoidCallback onTap;
  const _CategoryCard({required this.category, required this.productCount, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final rental = ProductService.rentalCategoryFor(category.id, apiName: category.name);
    final vendor = rental == null ? null : VendorService.vendorById(rental.vendorId);
    final custom = PlatformService.categoryOverridesNow().containsKey(category.id);

    return Card(
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: (rental != null ? scheme.primary : scheme.outline).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(AppIcons.tag, color: rental != null ? scheme.primary : scheme.outline),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      rental?.label ?? category.name,
                      style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    Text(
                      'Mola: ${category.name} • $productCount produk',
                      style: theme.textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                    const SizedBox(height: 6),
                    Wrap(spacing: 6, runSpacing: 4, children: [
                      rental != null
                          ? StatusPill(label: vendor?.namaToko ?? rental.vendorId, color: Colors.green.shade700, icon: AppIcons.storefront)
                          : StatusPill(label: 'Tidak disewakan', color: scheme.outline),
                      if (custom) StatusPill(label: 'Diatur admin', color: scheme.tertiary),
                    ]),
                  ],
                ),
              ),
              Icon(AppIcons.pencil, size: 18, color: scheme.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategorySheet extends StatefulWidget {
  final MolaCategory category;
  const _CategorySheet({required this.category});

  @override
  State<_CategorySheet> createState() => _CategorySheetState();
}

class _CategorySheetState extends State<_CategorySheet> {
  late final List<Vendor> _vendors = VendorService.allVendorsNow().where((v) => v.isActive).toList();
  late final RentalCategory? _current = ProductService.rentalCategoryFor(widget.category.id, apiName: widget.category.name);
  late bool _rentable = _current != null;
  late String? _vendorId = _current?.vendorId ?? (_vendors.isEmpty ? null : _vendors.first.id);
  late final _label = TextEditingController(text: _current?.label ?? widget.category.name);

  @override
  void dispose() {
    _label.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    await PlatformService.saveCategoryOverride(
      categoryId: widget.category.id,
      rentable: _rentable,
      vendorId: _vendorId,
      label: _label.text.trim(),
    );
    if (mounted) Navigator.pop(context, true);
  }

  Future<void> _reset() async {
    await PlatformService.resetCategoryOverride(widget.category.id);
    if (mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasOverride = PlatformService.categoryOverridesNow().containsKey(widget.category.id);
    final hasDefault = RentalCatalog.getByMolaCategoryId(widget.category.id) != null;
    // Toko yang sedang dipilih bisa saja belum aktif → tetap tampil di daftar.
    final options = {
      for (final v in _vendors) v.id: v.namaToko,
      if (_vendorId != null && !_vendors.any((v) => v.id == _vendorId)) _vendorId!: VendorService.vendorById(_vendorId!)?.namaToko ?? _vendorId!,
    };

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Kategori "${widget.category.name}"', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
            Text('ID Mola ${widget.category.id} • slug ${widget.category.slug}', style: theme.textTheme.labelSmall),
            const SizedBox(height: 12),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: _rentable,
              onChanged: (v) => setState(() => _rentable = v),
              title: const Text('Disewakan'),
              subtitle: const Text('Produk kategori ini tampil di katalog sewa'),
            ),
            if (_rentable) ...[
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                initialValue: _vendorId,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Toko pengelola', border: OutlineInputBorder()),
                items: [for (final e in options.entries) DropdownMenuItem(value: e.key, child: Text(e.value))],
                onChanged: (v) => setState(() => _vendorId = v),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _label,
                decoration: const InputDecoration(labelText: 'Label di aplikasi', border: OutlineInputBorder()),
              ),
            ],
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _rentable && _vendorId == null ? null : _save,
                child: const Text('Simpan'),
              ),
            ),
            if (hasOverride) ...[
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: _reset,
                  child: Text(hasDefault ? 'Kembalikan ke pengaturan bawaan' : 'Hapus pengaturan (tidak disewakan)'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
