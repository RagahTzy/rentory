// lib/presentation/vendor/vendor_maintenance_screen.dart
//
// Maintenance barang (DESIGN.md §B.8): catat perbaikan + biaya. Selama
// berjalan, barang berstatus `maintenance` di katalog dan tidak bisa dibooking.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_icons.dart';
import '../../core/utils/format_utils.dart';
import '../../data/models/platform.dart';
import '../../data/models/product.dart';
import '../../data/models/vendor.dart';
import '../../data/services/platform_service.dart';
import '../../data/services/product_service.dart';
import '../shared/button_label.dart';
import '../shared/product_image.dart';
import '../shared/product_name.dart';
import '../shared/ui_kit.dart';
import 'vendor_gate.dart';

class VendorMaintenanceScreen extends StatelessWidget {
  const VendorMaintenanceScreen({super.key});

  @override
  Widget build(BuildContext context) => VendorGate(
        title: 'Maintenance',
        builder: (context, vendor) => _MaintenanceBody(vendor: vendor),
      );
}

class _MaintenanceBody extends ConsumerStatefulWidget {
  final Vendor vendor;
  const _MaintenanceBody({required this.vendor});

  @override
  ConsumerState<_MaintenanceBody> createState() => _MaintenanceBodyState();
}

class _MaintenanceBodyState extends ConsumerState<_MaintenanceBody> {
  void _changed() {
    // Status barang di katalog ikut berubah (tersedia ↔ maintenance).
    ref.invalidate(catalogProvider);
    setState(() {});
  }

  Future<void> _create(List<Product> products) async {
    final busy = {
      for (final m in PlatformService.maintenanceByVendorNow(widget.vendor.id))
        if (m.status == 'berjalan') m.productId,
    };
    final candidates = products.where((p) => !busy.contains(p.id)).toList();
    if (candidates.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Semua barang sedang dalam perbaikan')));
      return;
    }
    final created = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _NewMaintenanceSheet(vendorId: widget.vendor.id, products: candidates),
    );
    if (created == true) _changed();
  }

  Future<void> _finish(MaintenanceRecord record) async {
    final costText = await askText(
      context,
      title: 'Perbaikan selesai',
      label: 'Biaya akhir (Rp)',
      initial: record.cost > 0 ? '${record.cost}' : '',
      confirm: 'Selesai',
      required: false,
      maxLines: 1,
    );
    if (costText == null) return;
    await PlatformService.finishMaintenance(record, cost: int.tryParse(costText.replaceAll(RegExp(r'\D'), '')));
    _changed();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Barang kembali tersedia untuk disewa')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final catalog = ref.watch(catalogProvider);
    final records = PlatformService.maintenanceByVendorNow(widget.vendor.id);
    final running = records.where((r) => r.status == 'berjalan').toList();
    final history = records.where((r) => r.status != 'berjalan').toList();
    final totalCost = records.fold<int>(0, (s, r) => s + r.cost);
    final products = catalog.value?.products.where((p) => p.vendorId == widget.vendor.id).toList() ?? const <Product>[];
    final theme = Theme.of(context);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Maintenance'),
          bottom: TabBar(tabs: [
            Tab(text: 'Berjalan (${running.length})'),
            Tab(text: 'Riwayat (${history.length})'),
          ]),
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: catalog.hasValue ? () => _create(products) : null,
          icon: const Icon(AppIcons.wrench),
          label: const Text('Catat Perbaikan'),
        ),
        body: TabBarView(
          children: [
            running.isEmpty
                ? const EmptyState(
                    icon: AppIcons.wrench,
                    title: 'Tidak ada barang diperbaiki',
                    subtitle: 'Barang yang sedang diperbaiki tidak bisa dibooking penyewa.',
                  )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
                    children: [
                      for (final r in running) ...[
                        _MaintenanceCard(record: r, onFinish: () => _finish(r)),
                        const SizedBox(height: 12),
                      ],
                    ],
                  ),
            history.isEmpty
                ? const EmptyState(icon: AppIcons.clock, title: 'Belum ada riwayat perbaikan')
                : ListView(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
                    children: [
                      TwoColumn(children: [
                        StatTile(
                          icon: AppIcons.wrench,
                          label: 'Total perbaikan',
                          value: '${records.length}',
                          color: theme.colorScheme.primary,
                        ),
                        StatTile(
                          icon: AppIcons.currencyCircleDollar,
                          label: 'Total biaya',
                          value: formatCurrency(totalCost),
                          color: theme.colorScheme.tertiary,
                        ),
                      ]),
                      const SizedBox(height: 16),
                      for (final r in history) ...[
                        _MaintenanceCard(record: r),
                        const SizedBox(height: 12),
                      ],
                    ],
                  ),
          ],
        ),
      ),
    );
  }
}

class _MaintenanceCard extends StatelessWidget {
  final MaintenanceRecord record;
  final VoidCallback? onFinish;
  const _MaintenanceCard({required this.record, this.onFinish});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final start = DateTime.parse(record.startDate);
    final end = record.endDate == null ? null : DateTime.parse(record.endDate!);
    final days = (end ?? DateTime.now()).difference(start).inDays + 1;
    final running = record.status == 'berjalan';

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ProductThumb(record.productId, size: 56),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ProductName(record.productId, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 6),
                      StatusPill(
                        label: running ? 'Diperbaiki • hari ke-$days' : 'Selesai • $days hari',
                        color: running ? Colors.orange.shade800 : Colors.green.shade700,
                        icon: running ? AppIcons.wrench : AppIcons.checkCircle,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(record.description, style: theme.textTheme.bodyMedium),
            const SizedBox(height: 10),
            Wrap(
              spacing: 16,
              runSpacing: 4,
              children: [
                _Info(icon: AppIcons.calendar, text: end == null ? 'Mulai ${formatDate(start)}' : '${formatDate(start)} – ${formatDate(end)}'),
                _Info(icon: AppIcons.currencyCircleDollar, text: record.cost > 0 ? formatCurrency(record.cost) : 'Biaya belum dicatat'),
              ],
            ),
            if (onFinish != null) ...[
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: onFinish,
                  icon: const Icon(AppIcons.checkCircle, size: 18),
                  label: const ButtonLabel('Tandai Selesai'),
                  style: FilledButton.styleFrom(backgroundColor: scheme.secondary, foregroundColor: scheme.onSecondary),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Info extends StatelessWidget {
  final IconData icon;
  final String text;
  const _Info({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurfaceVariant;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: color),
        const SizedBox(width: 4),
        Flexible(child: Text(text, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: color))),
      ],
    );
  }
}

class _NewMaintenanceSheet extends StatefulWidget {
  final String vendorId;
  final List<Product> products;
  const _NewMaintenanceSheet({required this.vendorId, required this.products});

  @override
  State<_NewMaintenanceSheet> createState() => _NewMaintenanceSheetState();
}

class _NewMaintenanceSheetState extends State<_NewMaintenanceSheet> {
  late String _productId = widget.products.first.id;
  final _desc = TextEditingController();
  final _cost = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _desc.dispose();
    _cost.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    await PlatformService.startMaintenance(
      vendorId: widget.vendorId,
      productId: _productId,
      description: _desc.text.trim(),
      cost: int.tryParse(_cost.text) ?? 0,
    );
    if (mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Catat Perbaikan', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            Text(
              'Selama diperbaiki, barang tidak bisa dibooking.',
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _productId,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Barang', border: OutlineInputBorder()),
              items: [
                for (final p in widget.products)
                  DropdownMenuItem(value: p.id, child: Text(p.nama, maxLines: 1, overflow: TextOverflow.ellipsis)),
              ],
              onChanged: (v) => setState(() => _productId = v ?? _productId),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _desc,
              maxLines: 3,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                labelText: 'Kerusakan / pekerjaan',
                hintText: 'mis. Ganti baterai, servis lensa',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _cost,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(
                labelText: 'Perkiraan biaya (opsional)',
                prefixText: 'Rp ',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _saving || _desc.text.trim().isEmpty ? null : _save,
                child: Text(_saving ? 'Menyimpan…' : 'Mulai Perbaikan'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
