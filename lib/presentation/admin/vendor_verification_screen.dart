// lib/presentation/admin/vendor_verification_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rentory/core/theme/app_icons.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/format_utils.dart';
import '../../data/models/vendor.dart';
import '../../data/providers/vendor_providers.dart';
import '../../data/services/vendor_service.dart';
import '../shared/button_label.dart';
import 'admin_dashboard_screen.dart';

/// Semua toko (mock + Hive). Dulu diambil dari fungsi yang selalu [] →
/// layar ini selalu kosong.
final adminVendorsProvider = FutureProvider.autoDispose<List<Vendor>>((ref) => VendorService.allVendors());

class VendorVerificationScreen extends ConsumerWidget {
  const VendorVerificationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vendorsAsync = ref.watch(adminVendorsProvider);

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Verifikasi Pengusaha'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Menunggu'),
              Tab(text: 'Aktif'),
              Tab(text: 'Ditolak'),
            ],
          ),
        ),
        body: vendorsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Gagal memuat toko: $e')),
          data: (vendors) {
            List<Vendor> withStatus(String s) => vendors.where((v) => v.statusVerifikasi == s).toList();
            void approve(BuildContext c, Vendor v) => _approveVendor(c, ref, v);
            void reject(BuildContext c, Vendor v) => _rejectVendor(c, ref, v);
            return TabBarView(
              children: [
                _VendorListTab(vendors: withStatus(AppConstants.statusMenunggu), status: 'pending', onApprove: approve, onReject: reject),
                _VendorListTab(vendors: withStatus(AppConstants.statusAktif), status: 'active', onApprove: null, onReject: reject),
                _VendorListTab(vendors: withStatus(AppConstants.statusDitolak), status: 'rejected', onApprove: approve, onReject: null),
              ],
            );
          },
        ),
      ),
    );
  }

  /// Simpan status baru ke Hive lalu segarkan semua layar yang memakai data toko.
  Future<void> _saveStatus(BuildContext context, WidgetRef ref, Vendor vendor, String status, String message, {String? alasan}) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await VendorService.setVerificationStatus(vendor, status, alasan: alasan);
      ref.invalidate(adminVendorsProvider);
      ref.invalidate(adminOverviewProvider);
      ref.invalidate(currentVendorProvider);
      messenger.showSnackBar(SnackBar(content: Text(message)));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Gagal menyimpan: $e')));
    }
  }

  Future<void> _approveVendor(BuildContext context, WidgetRef ref, Vendor vendor) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Setujui Verifikasi'),
        content: Text('Setujui toko "${vendor.namaToko}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Batal')),
          FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('Setujui')),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    await _saveStatus(context, ref, vendor, AppConstants.statusAktif, 'Toko "${vendor.namaToko}" disetujui');
  }

  Future<void> _rejectVendor(BuildContext context, WidgetRef ref, Vendor vendor) async {
    final reasonController = TextEditingController();
    final reason = await showDialog<String>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: const Text('Tolak Verifikasi'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Tolak toko "${vendor.namaToko}"?'),
              const SizedBox(height: 16),
              TextField(
                controller: reasonController,
                onChanged: (_) => setDialogState(() {}),
                decoration: const InputDecoration(
                  labelText: 'Alasan Penolakan (wajib)',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Batal')),
            FilledButton(
              onPressed: reasonController.text.trim().isEmpty
                  ? null
                  : () => Navigator.pop(dialogContext, reasonController.text.trim()),
              style: FilledButton.styleFrom(
                backgroundColor: Theme.of(dialogContext).colorScheme.error,
                foregroundColor: Theme.of(dialogContext).colorScheme.onError,
              ),
              child: const Text('Tolak'),
            ),
          ],
        ),
      ),
    );
    if (reason == null || !context.mounted) return;
    await _saveStatus(context, ref, vendor, AppConstants.statusDitolak, 'Toko "${vendor.namaToko}" ditolak', alasan: reason);
  }
}

class _VendorListTab extends StatelessWidget {
  final List<Vendor> vendors;
  final String status;
  final void Function(BuildContext, Vendor)? onApprove;
  final void Function(BuildContext, Vendor)? onReject;

  const _VendorListTab({
    required this.vendors,
    required this.status,
    this.onApprove,
    this.onReject,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (vendors.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(AppIcons.userCheck, size: 64, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            Text(
              'Tidak ada toko ${status == 'pending' ? 'menunggu' : status == 'active' ? 'aktif' : 'ditolak'}',
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text('Belum ada data', style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey.shade600)),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: vendors.length,
      itemBuilder: (context, index) {
        final vendor = vendors[index];
        return _VendorVerificationCard(
          vendor: vendor,
          onApprove: onApprove,
          onReject: onReject,
        );
      },
    );
  }
}

class _VendorVerificationCard extends StatelessWidget {
  final Vendor vendor;
  final void Function(BuildContext, Vendor)? onApprove;
  final void Function(BuildContext, Vendor)? onReject;

  const _VendorVerificationCard({
    required this.vendor,
    this.onApprove,
    this.onReject,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isPending = vendor.statusVerifikasi == AppConstants.statusMenunggu;
    final isActive = vendor.statusVerifikasi == AppConstants.statusAktif;

    Color statusColor;
    String statusLabel;
    IconData statusIcon;

    if (isPending) {
      statusColor = Colors.orange;
      statusLabel = 'Menunggu Verifikasi';
      statusIcon = AppIcons.clock;
    } else if (isActive) {
      statusColor = Colors.green;
      statusLabel = 'Aktif';
      statusIcon = AppIcons.userCheck;
    } else {
      statusColor = Colors.red;
      statusLabel = 'Ditolak';
      statusIcon = AppIcons.x;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header: label status di bawah nama, supaya alamat tidak terjepit
            // jadi 4 baris di HP 360 dp.
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: theme.colorScheme.primaryContainer,
                  backgroundImage: vendor.logo.startsWith('http') ? NetworkImage(vendor.logo) : null,
                  onBackgroundImageError: vendor.logo.startsWith('http') ? (_, _) {} : null,
                  child: vendor.logo.startsWith('http') ? null : Icon(AppIcons.storefront, size: 28, color: theme.colorScheme.primary),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(vendor.namaToko, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                      const SizedBox(height: 2),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(AppIcons.mapPin, size: 14, color: theme.colorScheme.onSurface.withValues(alpha: 0.6)),
                          const SizedBox(width: 4),
                          Expanded(child: Text('${vendor.alamat}, ${vendor.kota}', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.6)))),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: statusColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(statusIcon, size: 14, color: statusColor),
                            const SizedBox(width: 4),
                            Flexible(child: Text(statusLabel, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: statusColor))),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Detail dua kolom (dulu tiga kolom → kontak & rekening terpotong).
            LayoutBuilder(
              builder: (context, constraints) {
                final half = (constraints.maxWidth - 12) / 2;
                Widget cell(Widget child) => SizedBox(width: half, child: child);
                return Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    cell(_DetailItem(icon: AppIcons.user, label: 'Pemilik', value: 'User ID: ${vendor.userId}')),
                    cell(_DetailItem(icon: AppIcons.phone, label: 'Kontak', value: vendor.kontak)),
                    cell(_DetailItem(icon: AppIcons.clock, label: 'Jam', value: vendor.jamOperasional)),
                    cell(_DetailItem(icon: AppIcons.percent, label: 'Deposit', value: '${vendor.persenDeposit}%')),
                    cell(_DetailItem(icon: AppIcons.currencyCircleDollar, label: 'Denda/hari', value: formatCurrency(vendor.tarifDendaPerHari))),
                    cell(_DetailItem(icon: AppIcons.truck, label: 'Opsi Ambil', value: vendor.opsiPengambilan.map(_opsiLabel).join(', '))),
                    SizedBox(
                      width: constraints.maxWidth,
                      child: _DetailItem(icon: AppIcons.bank, label: 'Rekening', value: '${vendor.rekening.bank} ${vendor.rekening.nomorRekening} a.n. ${vendor.rekening.atasNama}'),
                    ),
                    if (vendor.statusVerifikasi == AppConstants.statusDitolak && (vendor.alasanTolak ?? '').isNotEmpty)
                      SizedBox(
                        width: constraints.maxWidth,
                        child: _DetailItem(icon: AppIcons.info, label: 'Alasan Ditolak', value: vendor.alasanTolak!),
                      ),
                  ],
                );
              },
            ),
            const SizedBox(height: 16),

            // Actions
            Row(
              children: [
                if (onApprove != null)
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => onApprove!(context, vendor),
                      icon: const Icon(AppIcons.check, size: 18),
                      label: const ButtonLabel('Setujui'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.green,
                        side: BorderSide(color: Colors.green),
                        minimumSize: const Size(double.infinity, 44),
                      ),
                    ),
                  ),
                if (onApprove != null && onReject != null) const SizedBox(width: 12),
                if (onReject != null)
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () => onReject!(context, vendor),
                      icon: const Icon(AppIcons.x, size: 18),
                      label: const ButtonLabel('Tolak'),
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.red,
                        minimumSize: const Size(double.infinity, 44),
                      ),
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

class _DetailItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailItem({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = Text(value, style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w500));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.6))),
        const SizedBox(height: 4),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 16, color: theme.colorScheme.onSurface.withValues(alpha: 0.6)),
            const SizedBox(width: 4),
            // Nilai tanpa spasi (no. HP, jam) dikecilkan, jangan dipatah di tengah.
            Expanded(
              child: value.contains(' ')
                  ? text
                  : FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: text),
            ),
          ],
        ),
      ],
    );
  }
}

/// Kode opsi pengambilan → label yang dibaca manusia.
String _opsiLabel(String kode) => switch (kode) {
      AppConstants.opsiAmbilDiToko => 'Ambil di Toko',
      AppConstants.opsiDiantar => 'Diantar',
      _ => kode,
    };
