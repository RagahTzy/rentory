import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rentory/core/theme/app_icons.dart';
import '../../core/auth/auth_state.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/format_utils.dart';
import '../../data/models/payment.dart';
import '../../data/models/vendor.dart';
import '../../data/providers/payment_providers.dart';
import '../../data/providers/vendor_providers.dart';
import '../../data/services/payment_service.dart';

class VendorPaymentsScreen extends ConsumerWidget {
  const VendorPaymentsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vendorAsync = ref.watch(currentVendorProvider);

    return vendorAsync.when(
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(body: Center(child: Text('Gagal memuat toko: $e'))),
      data: (vendor) {
        if (vendor == null) {
          return const Scaffold(body: Center(child: Text('Toko tidak ditemukan')));
        }

        final pendingAsync = ref.watch(vendorPendingPaymentsProvider(vendor.id));
        final verifiedAsync = ref.watch(vendorVerifiedPaymentsProvider(vendor.id));
        final rejectedAsync = ref.watch(vendorRejectedPaymentsProvider(vendor.id));

        return DefaultTabController(
          length: 3,
          child: Scaffold(
            appBar: AppBar(
              title: const Text('Verifikasi Pembayaran'),
              bottom: TabBar(
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                tabs: [
                  _CountTab(label: 'Menunggu', countAsync: pendingAsync),
                  _CountTab(label: 'Terverifikasi', countAsync: verifiedAsync),
                  _CountTab(label: 'Ditolak', countAsync: rejectedAsync),
                ],
              ),
            ),
            body: TabBarView(
              children: [
                _PaymentList(
                  paymentsAsync: pendingAsync,
                  empty: const EmptyState(
                    icon: AppIcons.clock,
                    title: 'Tidak ada pembayaran menunggu',
                    message: 'Pembayaran yang sudah upload bukti oleh penyewa akan muncul di sini.',
                  ),
                  vendor: vendor,
                  canAction: true,
                ),
                _PaymentList(
                  paymentsAsync: verifiedAsync,
                  empty: const EmptyState(
                    icon: AppIcons.checkCircle,
                    title: 'Belum ada pembayaran terverifikasi',
                    message: 'Pembayaran yang kamu verifikasi akan muncul di sini.',
                  ),
                  vendor: vendor,
                  canAction: false,
                ),
                _PaymentList(
                  paymentsAsync: rejectedAsync,
                  empty: const EmptyState(
                    icon: AppIcons.xCircle,
                    title: 'Belum ada pembayaran ditolak',
                    message: 'Pembayaran yang kamu tolak akan muncul di sini.',
                  ),
                  vendor: vendor,
                  canAction: false,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _CountTab extends ConsumerWidget {
  final String label;
  final AsyncValue<List<Payment>> countAsync;

  const _CountTab({required this.label, required this.countAsync});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return countAsync.when(
      data: (list) => Tab(text: '$label (${list.length})'),
      loading: () => Tab(text: '$label...'),
      error: (_, __) => Tab(text: '$label'),
    );
  }
}

class _PaymentList extends ConsumerWidget {
  final AsyncValue<List<Payment>> paymentsAsync;
  final Widget empty;
  final Vendor vendor;
  final bool canAction;

  const _PaymentList({
    required this.paymentsAsync,
    required this.empty,
    required this.vendor,
    required this.canAction,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return RefreshIndicator(
      onRefresh: () async {
        // Refresh is handled by parent (vendorPaymentsScreen)
        await Future.delayed(const Duration(milliseconds: 100));
      },
      child: paymentsAsync.when(
        skipLoadingOnRefresh: true,
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Gagal memuat: $e')),
        data: (payments) => payments.isEmpty
            ? ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [SizedBox(height: 420, child: empty)],
              )
            : ListView.builder(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                itemCount: payments.length,
                itemBuilder: (context, i) => _PaymentCard(
                  payment: payments[i],
                  vendor: vendor,
                  canAction: canAction,
                ),
              ),
      ),
    );
  }
}

class _PaymentCard extends ConsumerStatefulWidget {
  final Payment payment;
  final Vendor vendor;
  final bool canAction;

  const _PaymentCard({
    required this.payment,
    required this.vendor,
    required this.canAction,
  });

  @override
  ConsumerState<_PaymentCard> createState() => _PaymentCardState();
}

class _PaymentCardState extends ConsumerState<_PaymentCard> {
  bool _busy = false;

  Future<void> _verify() async {
    if (!widget.canAction || _busy) return;
    setState(() => _busy = true);
    try {
      final auth = ref.read(authStateProvider);
      if (auth is! Authenticated) throw Exception('Harus login sebagai toko');
      await PaymentService.verifyPaymentByVendor(
        paymentId: widget.payment.id,
        vendorId: widget.vendor.id,
        approved: true,
        verifiedBy: auth.user.id,
      );
      if (mounted) {
        ref.invalidate(vendorPendingPaymentsProvider(widget.vendor.id));
        ref.invalidate(vendorVerifiedPaymentsProvider(widget.vendor.id));
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Pembayaran diverifikasi')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal: $e')));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _reject() async {
    if (!widget.canAction || _busy) return;
    final reason = await showDialog<String>(
      context: context,
      builder: (context) => const _RejectReasonDialog(),
    );
    if (reason == null || reason.trim().isEmpty || !mounted) return;
    setState(() => _busy = true);
    try {
      final auth = ref.read(authStateProvider);
      if (auth is! Authenticated) throw Exception('Harus login sebagai toko');
      await PaymentService.verifyPaymentByVendor(
        paymentId: widget.payment.id,
        vendorId: widget.vendor.id,
        approved: false,
        verifiedBy: auth.user.id,
        notes: 'Ditolak: ${reason.trim()}',
      );
      if (mounted) {
        ref.invalidate(vendorPendingPaymentsProvider(widget.vendor.id));
        ref.invalidate(vendorRejectedPaymentsProvider(widget.vendor.id));
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Pembayaran ditolak')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal: $e')));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _viewProof() async {
    if (widget.payment.proofUrl == null || widget.payment.proofUrl!.isEmpty) return;
    if (!mounted) return;
    showDialog(
      context: context,
      builder: (context) => Dialog(
        insetPadding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppBar(
              title: const Text('Bukti Transfer'),
              automaticallyImplyLeading: false,
              actions: [
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            Flexible(
              child: InteractiveViewer(
                child: Image.network(
                  widget.payment.proofUrl!,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => const Center(child: Text('Gagal memuat gambar')),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.payment;
    final theme = Theme.of(context);
    final isDP = p.type == AppConstants.paymentDP;
    final hasProof = (p.proofUrl ?? '').isNotEmpty;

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
                    color: (isDP ? Colors.blue : Colors.green).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    isDP ? 'DP' : 'PELUNASAN',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: isDP ? Colors.blue : Colors.green),
                  ),
                ),
                const SizedBox(width: 8),
                _StatusChip(status: p.status),
                const Spacer(),
                Text(formatCurrency(p.amount), style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700, color: theme.colorScheme.primary)),
              ],
            ),
            const SizedBox(height: 12),
            Text('ID: ${p.id}', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.6))),
            const SizedBox(height: 4),
            Text('Tanggal: ${formatDateTime(DateTime.parse(p.createdAt))}', style: theme.textTheme.bodySmall),
            if (p.notes != null && p.notes!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text('Catatan: ${p.notes}', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.7))),
            ],
            if (hasProof) ...[
              const SizedBox(height: 12),
              InkWell(
                onTap: _viewProof,
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  height: 120,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    border: Border.all(color: theme.colorScheme.outline.withValues(alpha: 0.3)),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      p.proofUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(AppIcons.image, size: 32, color: theme.colorScheme.onSurface.withValues(alpha: 0.4)),
                            const SizedBox(height: 4),
                            Text('Gagal memuat', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.5))),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              if (widget.canAction) ...[
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _busy ? null : _reject,
                        icon: const Icon(AppIcons.x, size: 18),
                        label: const ButtonLabel('Tolak'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.red,
                          side: BorderSide(color: Colors.red),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: _busy ? null : _verify,
                        icon: _busy
                            ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                            : const Icon(AppIcons.check, size: 18),
                        label: const ButtonLabel('Verifikasi'),
                      ),
                    ),
                  ],
                ),
              ] else if (p.isVerified) ...[
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: () => context.push('/payment/${p.rentalId ?? ''}/receipt/${p.id}'),
                    icon: const Icon(AppIcons.download, size: 18),
                    label: const Text('Struk'),
                  ),
                ),
              ] else if (p.isRejected) ...[
                Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    'Ditolak${(p.notes ?? '').isEmpty ? '' : ': ${p.notes}'}',
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error),
                  ),
                ),
              ],
            ] else ...[
              const SizedBox(height: 12),
              Text('Belum ada bukti transfer', style: theme.textTheme.bodySmall?.copyWith(color: Colors.orange)),
            ],
          ],
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final String status;
  const _StatusChip({required this.status});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    Color color;
    String label;
    switch (status) {
      case 'verified':
        color = Colors.green;
        label = 'TERVERIFIKASI';
        break;
      case 'rejected':
        color = Colors.red;
        label = 'DITOLAK';
        break;
      default:
        color = Colors.orange;
        label = 'MENUNGGU';
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
      child: Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: color)),
    );
  }
}

class _RejectReasonDialog extends StatefulWidget {
  const _RejectReasonDialog();

  @override
  State<_RejectReasonDialog> createState() => _RejectReasonDialogState();
}

class _RejectReasonDialogState extends State<_RejectReasonDialog> {
  final _formKey = GlobalKey<FormState>();
  final _reason = TextEditingController();

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Tolak pembayaran'),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _reason,
          autofocus: true,
          maxLines: 3,
          decoration: const InputDecoration(
            labelText: 'Alasan penolakan',
            hintText: 'Contoh: bukti tidak jelas, nominal tidak sesuai',
          ),
          validator: (v) => (v == null || v.trim().isEmpty) ? 'Alasan wajib diisi' : null,
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.error),
          onPressed: () {
            if (_formKey.currentState!.validate()) Navigator.pop(context, _reason.text.trim());
          },
          child: const Text('Tolak'),
        ),
      ],
    );
  }
}

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;

  const EmptyState({required this.icon, required this.title, required this.message, super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 64, color: theme.colorScheme.onSurface.withValues(alpha: 0.3)),
            const SizedBox(height: 16),
            Text(title, style: theme.textTheme.titleLarge, textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(message, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.6)), textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

class ButtonLabel extends StatelessWidget {
  final String text;
  const ButtonLabel(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Text(text, style: const TextStyle(fontWeight: FontWeight.w600));
  }
}