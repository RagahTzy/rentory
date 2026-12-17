// lib/presentation/admin/vendor_verification_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rentory/core/theme/app_icons.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/format_utils.dart';
import '../../data/mock/vendor_mock.dart';
import '../../data/models/vendor.dart';
import 'vendor_mock_data.dart';

class VendorVerificationScreen extends ConsumerWidget {
  const VendorVerificationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vendors = getAllVendorsMock();
    final pendingVendors = vendors.where((v) => v.statusVerifikasi == AppConstants.statusMenunggu).toList();
    final activeVendors = vendors.where((v) => v.statusVerifikasi == AppConstants.statusAktif).toList();
    final rejectedVendors = vendors.where((v) => v.statusVerifikasi == AppConstants.statusDitolak).toList();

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
        body: TabBarView(
          children: [
            _VendorListTab(vendors: pendingVendors, status: 'pending', onApprove: _approveVendor, onReject: _rejectVendor),
            _VendorListTab(vendors: activeVendors, status: 'active', onApprove: null, onReject: _rejectVendor),
            _VendorListTab(vendors: rejectedVendors, status: 'rejected', onApprove: _approveVendor, onReject: null),
          ],
        ),
      ),
    );
  }

  void _approveVendor(BuildContext context, Vendor vendor) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Setujui Verifikasi'),
        content: Text('Setujui toko "${vendor.namaToko}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Toko "${vendor.namaToko}" disetujui')),
              );
            },
            child: const Text('Setujui'),
          ),
        ],
      ),
    );
  }

  void _rejectVendor(BuildContext context, Vendor vendor) {
    final reasonController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tolak Verifikasi'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Tolak toko "${vendor.namaToko}"?'),
            const SizedBox(height: 16),
            TextField(
              controller: reasonController,
              decoration: const InputDecoration(
                labelText: 'Alasan Penolakan (wajib)',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          FilledButton(
            onPressed: () {
              if (reasonController.text.trim().isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Alasan penolakan wajib diisi')),
                );
                return;
              }
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Toko "${vendor.namaToko}" ditolak')),
              );
            },
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Tolak'),
          ),
        ],
      ),
    );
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
    final isRejected = vendor.statusVerifikasi == AppConstants.statusDitolak;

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
            // Header
            Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: theme.colorScheme.primaryContainer,
                  backgroundImage: vendor.logo.startsWith('http') ? NetworkImage(vendor.logo) : null,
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
                        children: [
                          Icon(AppIcons.mapPin, size: 14, color: theme.colorScheme.onSurface.withValues(alpha: 0.6)),
                          const SizedBox(width: 4),
                          Expanded(child: Text('${vendor.alamat}, ${vendor.kota}', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.6)))),
                        ],
                      ),
                    ],
                  ),
                ),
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
                      Text(statusLabel, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: statusColor)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Details
            Row(
              children: [
                Expanded(child: _DetailItem(icon: AppIcons.user, label: 'Pemilik', value: 'User ID: ${vendor.userId}')),
                Expanded(child: _DetailItem(icon: AppIcons.phone, label: 'Kontak', value: vendor.kontak)),
                Expanded(child: _DetailItem(icon: AppIcons.clock, label: 'Jam', value: vendor.jamOperasional)),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: _DetailItem(icon: AppIcons.bank, label: 'Rekening', value: '${vendor.rekening.bank} - ${vendor.rekening.nomorRekening}')),
                Expanded(child: _DetailItem(icon: AppIcons.percent, label: 'Deposit', value: '${vendor.persenDeposit}%')),
                Expanded(child: _DetailItem(icon: AppIcons.currencyCircleDollar, label: 'Denda/hari', value: formatCurrency(vendor.tarifDendaPerHari))),
              ],
            ),
            const SizedBox(height: 12),
            _DetailItem(icon: AppIcons.truck, label: 'Opsi Ambil', value: vendor.opsiPengambilan.join(', ')),
            const SizedBox(height: 12),

            // Bank Account Details
            _DetailItem(icon: AppIcons.user, label: 'Atas Nama', value: vendor.rekening.atasNama),
            const SizedBox(height: 16),

            // Actions
            Row(
              children: [
                if (onApprove != null)
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => onApprove!(context, vendor),
                      icon: const Icon(AppIcons.check, size: 18),
                      label: const Text('Setujui'),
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
                      label: const Text('Tolak'),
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.6))),
        const SizedBox(height: 4),
        Row(
          children: [
            Icon(icon, size: 16, color: theme.colorScheme.onSurface.withValues(alpha: 0.6)),
            const SizedBox(width: 4),
            Expanded(child: Text(value, style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w500), overflow: TextOverflow.ellipsis)),
          ],
        ),
      ],
    );
  }
}