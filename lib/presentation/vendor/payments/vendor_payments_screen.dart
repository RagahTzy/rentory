// lib/presentation/vendor/payments/vendor_payments_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rentory/core/theme/app_icons.dart';
import '../../../core/auth/auth_state.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/format_utils.dart';
import '../../../data/mock/booking_mock.dart';
import '../../../data/mock/vendor_mock.dart';
import '../../../data/providers/payment_providers.dart';
import '../../../data/services/payment_service.dart';

class VendorPaymentsScreen extends ConsumerWidget {
  const VendorPaymentsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);
    
    return authState.when(
      data: (state) {
        if (state is! Authenticated) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        
        final vendor = getVendorByUserId(state.user.id);
        if (vendor == null) {
          return const Scaffold(body: Center(child: Text('Toko tidak ditemukan')));
        }
        
        final pendingPaymentsAsync = ref.watch(pendingPaymentsProvider(vendor.id));
        
        return Scaffold(
          appBar: AppBar(
            title: const Text('Verifikasi Pembayaran'),
            actions: [
              IconButton(
                icon: const Icon(AppIcons.filter),
                tooltip: 'Filter',
                onPressed: () => _showFilterDialog(context),
              ),
            ],
          ),
          body: DefaultTabController(
            length: 3,
            child: Column(
              children: [
                TabBar(
                  tabs: const [
                    Tab(text: 'Menunggu Verifikasi'),
                    Tab(text: 'Terverifikasi'),
                    Tab(text: 'Ditolak'),
                  ],
                ),
                Expanded(
                  child: TabBarView(
                    children: [
                      _PendingPaymentsTab(vendorId: vendor.id),
                      _VerifiedPaymentsTab(vendorId: vendor.id),
                      _RejectedPaymentsTab(vendorId: vendor.id),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(body: Center(child: Text('Error: $e'))),
    );
  }
  
  void _showFilterDialog(BuildContext context) {
    // TODO: Implement filter dialog
  }
}

class _PendingPaymentsTab extends ConsumerWidget {
  final String vendorId;
  
  const _PendingPaymentsTab({required this.vendorId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final paymentsAsync = ref.watch(pendingPaymentsProvider(vendorId));
    
    return paymentsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
      data: (payments) {
        if (payments.isEmpty) {
          return _EmptyState(
            icon: AppIcons.checkCircle,
            title: 'Tidak ada pembayaran menunggu',
            subtitle: 'Pembayaran baru akan muncul di sini',
          );
        }
        
        return RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(pendingPaymentsProvider(vendorId));
          },
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: payments.length,
            itemBuilder: (context, index) {
              final payment = payments[index];
              return _PaymentCard(payment: payment, canVerify: true);
            },
          ),
        );
      },
    );
  }
}

class _VerifiedPaymentsTab extends ConsumerWidget {
  final String vendorId;
  
  const _VerifiedPaymentsTab({required this.vendorId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final paymentsAsync = ref.watch(paymentsByVendorProvider(vendorId));
    
    return paymentsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
      data: (payments) {
        final verified = payments.where((p) => p.status == AppConstants.payVerified).toList();
        
        if (verified.isEmpty) {
          return _EmptyState(
            icon: AppIcons.checkCircle,
            title: 'Belum ada pembayaran terverifikasi',
            subtitle: 'Pembayaran yang diverifikasi akan muncul di sini',
          );
        }
        
        return RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(paymentsByVendorProvider(vendorId));
          },
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: verified.length,
            itemBuilder: (context, index) {
              final payment = verified[index];
              return _PaymentCard(payment: payment, canVerify: false);
            },
          ),
        );
      },
    );
  }
}

class _RejectedPaymentsTab extends ConsumerWidget {
  final String vendorId;
  
  const _RejectedPaymentsTab({required this.vendorId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final paymentsAsync = ref.watch(paymentsByVendorProvider(vendorId));
    
    return paymentsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
      data: (payments) {
        final rejected = payments.where((p) => p.status == AppConstants.payRejected).toList();
        
        if (rejected.isEmpty) {
          return _EmptyState(
            icon: AppIcons.x,
            title: 'Tidak ada pembayaran ditolak',
            subtitle: 'Pembayaran yang ditolak akan muncul di sini',
          );
        }
        
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: rejected.length,
          itemBuilder: (context, index) {
            final payment = rejected[index];
            return _PaymentCard(payment: payment, canVerify: false);
          },
        );
      },
    );
  }
}

class _PaymentCard extends ConsumerWidget {
  final Payment payment;
  final bool canVerify;
  
  const _PaymentCard({required this.payment, required this.canVerify, super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isDP = payment.type == AppConstants.paymentDP;
    
    Color statusColor;
    String statusLabel;
    IconData statusIcon;
    
    switch (payment.status) {
      case AppConstants.payPending:
        statusColor = Colors.orange;
        statusLabel = 'Menunggu Verifikasi';
        statusIcon = AppIcons.clock;
        break;
      case AppConstants.payVerified:
        statusColor = Colors.green;
        statusLabel = 'Terverifikasi';
        statusIcon = AppIcons.checkCircle;
        break;
      case AppConstants.payRejected:
        statusColor = Colors.red;
        statusLabel = 'Ditolak';
        statusIcon = AppIcons.x;
        break;
      default:
        statusColor = Colors.grey;
        statusLabel = payment.status;
        statusIcon = AppIcons.info;
    }
    
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: isDP ? Colors.blue.withValues(alpha: 0.1) : Colors.purple.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    isDP ? 'DP' : 'PELUNASAN',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: isDP ? Colors.blue : Colors.purple),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(statusIcon, size: 12, color: statusColor),
                      const SizedBox(width: 4),
                      Text(statusLabel, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: statusColor)),
                    ],
                  ),
                ),
                const Spacer(),
                Text(formatCurrency(payment.amount), style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700, color: theme.colorScheme.primary)),
              ],
            ),
            const SizedBox(height: 12),
            Text('ID: ${payment.id}', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.6))),
            const SizedBox(height: 8),
            Text('Tanggal: ${formatDateTime(DateTime.parse(payment.createdAt))}', style: theme.textTheme.bodySmall),
            if (payment.notes.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text('Catatan: ${payment.notes}', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.7))),
            ],
            if (payment.proofUrl != null) ...[
              const SizedBox(height: 12),
              Text('Bukti Transfer:', style: theme.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Container(
                height: 150,
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: theme.dividerColor),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    payment.proofUrl!,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      color: theme.colorScheme.surfaceContainerHighest,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(AppIcons.image, size: 32, color: theme.colorScheme.onSurface.withValues(alpha: 0.4)),
                          const SizedBox(height: 8),
                          Text('Gagal memuat bukti', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.6))),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ] else ...[
              const SizedBox(height: 12),
              Text('Belum ada bukti transfer', style: theme.textTheme.bodySmall?.copyWith(color: Colors.orange)),
            ],
            if (canVerify && payment.proofUrl != null) ...[
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _rejectPayment(context, ref),
                      icon: const Icon(AppIcons.x, size: 18),
                      label: const Text('Tolak'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red,
                        side: BorderSide(color: Colors.red),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () => _verifyPayment(context, ref),
                      icon: const Icon(AppIcons.check, size: 18),
                      label: const Text('Verifikasi'),
                    ),
                  ),
                ],
              ),
            ],
            if (payment.status == AppConstants.payRejected && payment.notes.isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.red.withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    Icon(AppIcons.info, size: 18, color: Colors.red),
                    const SizedBox(width: 8),
                    Expanded(child: Text('Alasan: ${payment.notes}', style: TextStyle(color: Colors.red.shade700, fontSize: 13))),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
  
  Future<void> _verifyPayment(BuildContext context, WidgetRef ref) async {
    try {
      await PaymentService.verifyPayment(paymentId: payment.id, approved: true);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Pembayaran ${payment.id} diverifikasi')),
        );
        ref.invalidate(pendingPaymentsProvider(payment.vendorId));
        ref.invalidate(paymentsByVendorProvider(payment.vendorId));
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal: $e')));
      }
    }
  }
  
  Future<void> _rejectPayment(BuildContext context, WidgetRef ref) async {
    final reason = await _showRejectDialog(context);
    if (reason == null || reason.trim().isEmpty) return;
    
    try {
      await PaymentService.verifyPayment(paymentId: payment.id, approved: false, adminNotes: reason);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Pembayaran ${payment.id} ditolak')),
        );
        ref.invalidate(pendingPaymentsProvider(payment.vendorId));
        ref.invalidate(paymentsByVendorProvider(payment.vendorId));
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal: $e')));
      }
    }
  }
  
  Future<String?> _showRejectDialog(BuildContext context) async {
    final controller = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tolak Pembayaran'),
        content: TextField(
          controller: controller,
          maxLines: 3,
          decoration: const InputDecoration(
            labelText: 'Alasan penolakan',
            hintText: 'Masukkan alasan mengapa pembayaran ditolak...',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Tolak'),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  
  const _EmptyState({required this.icon, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 64, color: Colors.grey.shade400),
          const SizedBox(height: 16),
          Text(title, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Text(subtitle, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.grey.shade600), textAlign: TextAlign.center),
        ],
      ),
    );
  }
}