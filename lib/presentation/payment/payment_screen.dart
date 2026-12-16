import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_icons.dart';
import '../../core/utils/format_utils.dart';
import '../../data/mock/booking_mock.dart' show getRentalById;
import '../../data/mock/vendor_mock.dart' as vendor_mock;
import '../../data/models/payment.dart';
import '../../data/models/rental.dart';
import '../../data/models/vendor.dart';
import '../../data/providers/payment_providers.dart';
import '../../data/services/payment_service.dart';
import '../../data/services/vendor_service.dart';

// Hive dulu (hasil edit Profil Toko), lalu mock.
final _paymentVendorProvider =
    FutureProvider.autoDispose.family<Vendor?, String>((ref, id) async {
  return await VendorService.getVendorById(id) ?? vendor_mock.getVendorById(id);
});

class PaymentScreen extends ConsumerStatefulWidget {
  final String rentalId;
  const PaymentScreen({super.key, required this.rentalId});

  @override
  ConsumerState<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends ConsumerState<PaymentScreen> {
  bool _payFull = false;
  bool _busy = false;

  void _refresh() => ref.invalidate(paymentsByRentalProvider(widget.rentalId));

  Future<void> _openUpload(String paymentId) async {
    await context.push('/payment/${widget.rentalId}/upload-proof/$paymentId');
    if (mounted) _refresh();
  }

  Future<void> _create(Rental rental, String type, int amount) async {
    setState(() => _busy = true);
    try {
      final payment = await PaymentService.createPayment(
        rentalId: rental.id,
        bookingId: rental.bookingId,
        userId: rental.userId,
        vendorId: rental.vendorId,
        type: type,
        amount: amount,
      );
      if (mounted) await _openUpload(payment.id);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _card(String title, List<Widget> children) => Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(title, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              ...children,
            ],
          ),
        ),
      );

  Widget _row(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Expanded(child: Text(label)),
            const SizedBox(width: 12),
            Flexible(
              child: SelectableText(value, textAlign: TextAlign.end),
            ),
          ],
        ),
      );

  Widget _paymentTile(Payment p) {
    final hasProof = (p.proofUrl ?? '').isNotEmpty;
    final status = p.isVerified
        ? 'Terverifikasi'
        : p.isRejected
            ? 'Ditolak${(p.notes ?? '').isEmpty ? '' : ': ${p.notes}'}'
            : hasProof
                ? 'Menunggu verifikasi'
                : 'Belum upload bukti';

    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text('${p.type.toUpperCase()} • ${formatCurrency(p.amount)}'),
      subtitle: Text(status),
      trailing: p.isVerified
          ? TextButton(
              onPressed: () => context
                  .push('/payment/${widget.rentalId}/receipt/${p.id}'),
              child: const Text('Struk'),
            )
          : (p.isRejected || !hasProof)
              ? TextButton(
                  onPressed: () => _openUpload(p.id),
                  child: const Text('Upload'),
                )
              : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final payments = ref.watch(paymentsByRentalProvider(widget.rentalId));
    final rental = getRentalById(widget.rentalId);

    return Scaffold(
      appBar: AppBar(title: const Text('Pembayaran')),
      body: rental == null
          ? const Center(child: Text('Data sewa tidak ditemukan'))
          : payments.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Gagal memuat: $e')),
              data: (list) => _content(rental, list),
            ),
    );
  }

  Widget _content(Rental rental, List<Payment> list) {
    final vendor = ref.watch(_paymentVendorProvider(rental.vendorId)).value;
    final remaining = rental.remainingAmount;
    final dp = rental.depositAmount - rental.totalPaid;
    final canDp = dp > 0 && dp < remaining;
    final full = _payFull || !canDp;
    // Selama ada tagihan yang belum selesai, jangan buat tagihan baru.
    final hasOpen = list.any((p) =>
        (p.type == 'dp' || p.type == 'pelunasan') && !p.isVerified);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _card('Ringkasan Tagihan', [
          _row('Biaya sewa', formatCurrency(rental.subtotal)),
          if (rental.deliveryFee > 0)
            _row('Biaya antar', formatCurrency(rental.deliveryFee)),
          _row('DP (deposit)', formatCurrency(rental.depositAmount)),
          const Divider(),
          _row('Total', formatCurrency(rental.totalAmount)),
          _row('Sudah dibayar', formatCurrency(rental.totalPaid)),
          _row('Sisa', formatCurrency(remaining > 0 ? remaining : 0)),
        ]),
        _card('Rekening Tujuan', [
          if (vendor == null)
            const Text('Data rekening toko belum tersedia')
          else ...[
            _row('Toko', vendor.namaToko),
            _row('Bank', vendor.rekening.bank),
            _row('No. rekening', vendor.rekening.nomorRekening),
            _row('Atas nama', vendor.rekening.atasNama),
          ],
        ]),
        if (list.isNotEmpty)
          _card('Riwayat', [for (final p in list) _paymentTile(p)]),
        if (remaining > 0 && !hasOpen) ...[
          const SizedBox(height: 8),
          if (canDp)
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: false, label: Text('Bayar DP')),
                ButtonSegment(value: true, label: Text('Lunas')),
              ],
              selected: {_payFull},
              onSelectionChanged: (v) => setState(() => _payFull = v.first),
            ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: _busy || vendor == null
                ? null
                : () => _create(
                      rental,
                      full ? 'pelunasan' : 'dp',
                      full ? remaining : dp,
                    ),
            icon: Icon(AppIcons.creditCard),
            label: Text(
                'Upload Bukti • ${formatCurrency(full ? remaining : dp)}'),
          ),
        ],
      ],
    );
  }
}