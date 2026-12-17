// lib/presentation/payment/receipt_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rentory/core/theme/app_icons.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/format_utils.dart';
import '../../data/models/payment.dart';
import '../../data/models/rental.dart';
import '../../data/models/booking.dart';
import '../../data/models/vendor.dart';
import '../../data/providers/payment_providers.dart';
import '../../data/services/product_service.dart';
import '../shared/pdf_export.dart';
import 'receipt_pdf.dart';

class ReceiptScreen extends ConsumerWidget {
  final String rentalId;
  final String paymentId;
  const ReceiptScreen({super.key, required this.rentalId, required this.paymentId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final receiptAsync = ref.watch(receiptDataProvider(paymentId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Struk Pembayaran'),
        actions: [
          IconButton(
            icon: const Icon(AppIcons.download),
            onPressed: () => _downloadPDF(context, ref),
            tooltip: 'Download PDF',
          ),
          IconButton(
            icon: const Icon(AppIcons.share),
            onPressed: () => _shareReceipt(context, ref),
            tooltip: 'Bagikan',
          ),
        ],
      ),
      body: receiptAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (data) => _buildReceipt(context, data),
      ),
    );
  }

  Widget _buildReceipt(BuildContext context, Map<String, dynamic> data) {
    final payment = Payment.fromJson(data['payment'] as Map<String, dynamic>);
    final rental = data['rental'] != null ? Rental.fromJson(data['rental'] as Map<String, dynamic>) : null;
    final booking = data['booking'] != null ? Booking.fromJson(data['booking'] as Map<String, dynamic>) : null;
    final vendor = data['vendor'] != null ? Vendor.fromJson(data['vendor'] as Map<String, dynamic>) : null;
    final generatedAt = data['generatedAt'] as String? ?? DateTime.now().toIso8601String();

    final theme = Theme.of(context);
    final isDP = payment.type == AppConstants.paymentDP;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: theme.colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('STRUK PEMBAYARAN', style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.onPrimaryContainer, letterSpacing: 1.2)),
                        const SizedBox(height: 4),
                        Text('Rentory Marketplace', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700, color: theme.colorScheme.onPrimaryContainer)),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        payment.type == AppConstants.paymentDP ? 'DP' : 'PELUNASAN',
                        style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.onPrimary, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(child: _InfoItem(label: 'No. Struk', value: payment.id)),
                    Expanded(child: _InfoItem(label: 'Tanggal', value: formatDateTime(DateTime.now()))),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Vendor Info
          if (vendor != null) ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('INFO TOKO', style: Theme.of(context).textTheme.labelLarge?.copyWith(color: Theme.of(context).colorScheme.primary)),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 24,
                          backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                          child: Icon(AppIcons.storefront, color: Theme.of(context).colorScheme.primary),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(vendor.namaToko, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                              Text('${vendor.alamat}, ${vendor.kota}', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6))),
                            ],
                          ),
                        ),
                        Column(
                          children: [
                            Icon(AppIcons.star, color: Colors.amber),
                            Text('${vendor.ratingRata}', style: const TextStyle(fontWeight: FontWeight.w600)),
                            Text('(${vendor.totalReview})', style: Theme.of(context).textTheme.bodySmall),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(child: _InfoItem(icon: AppIcons.clock, label: 'Buka', value: vendor.jamOperasional)),
                        Expanded(child: _InfoItem(icon: AppIcons.phone, label: 'Kontak', value: vendor.kontak)),
                        Expanded(child: _InfoItem(icon: vendor.canAntar ? AppIcons.truck : AppIcons.package, label: 'Ambil', value: vendor.canAntar ? 'Diantar & Ambil' : 'Hanya Ambil')),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],

          // Payment Details
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('DETAIL PEMBAYARAN', style: Theme.of(context).textTheme.labelLarge?.copyWith(color: Theme.of(context).colorScheme.primary)),
                  const SizedBox(height: 16),
                  _DetailRow(icon: AppIcons.creditCard, label: 'Tipe', value: payment.type == AppConstants.paymentDP ? 'DP' : 'Pelunasan'),
                  _DetailRow(icon: AppIcons.currencyCircleDollar, label: 'Jumlah', value: formatCurrency(payment.amount), isTotal: true),
                  _DetailRow(icon: AppIcons.calendar, label: 'Tanggal Bayar', value: formatDateTime(DateTime.parse(payment.createdAt))),
                  if (payment.proofUrl != null)
                    _DetailRow(icon: AppIcons.image, label: 'Bukti Transfer', value: 'Tersedia'),
                  _DetailRow(icon: AppIcons.info, label: 'Status', value: _getStatusLabel(payment.status)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Rental/Booking Info
          if (rental != null) ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('DETAIL SEWA', style: Theme.of(context).textTheme.labelLarge?.copyWith(color: Theme.of(context).colorScheme.primary)),
                    const SizedBox(height: 16),
                    _DetailRow(icon: AppIcons.package, label: 'ID Sewa', value: rental.id),
                    _DetailRow(icon: AppIcons.calendar, label: 'Periode', value: '${formatDate(DateTime.parse(rental.startDate))} - ${formatDate(DateTime.parse(rental.endDate))}'),
                    _DetailRow(icon: AppIcons.currencyCircleDollar, label: 'Total Sewa', value: formatCurrency(rental.totalAmount)),
                    _DetailRow(icon: AppIcons.currencyCircleDollar, label: 'Total Dibayar', value: formatCurrency(rental.totalPaid)),
                    if (rental.totalPaid < rental.totalAmount)
                      _DetailRow(icon: AppIcons.warningCircle, label: 'Sisa Tagihan', value: formatCurrency(rental.totalAmount - rental.totalPaid), isTotal: true),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],

          // Footer
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
                          children: [
                            Text(
                              'Terima kasih telah bertransaksi di Rentory!',
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Struk ini dibuat otomatis pada $generatedAt',
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6)),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Simpan struk ini sebagai bukti pembayaran.',
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6)),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
          ),
        ],
      ),
    );
  }

  /// Data struk yang sudah dimuat (null jika masih memuat / gagal).
  Map<String, dynamic>? _data(BuildContext context, WidgetRef ref) {
    final data = ref.read(receiptDataProvider(paymentId)).value;
    if (data == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Struk masih dimuat')));
    }
    return data;
  }

  Future<void> _downloadPDF(BuildContext context, WidgetRef ref) async {
    final data = _data(context, ref);
    if (data == null) return;
    await printPdf(context, () => buildReceiptPdf(data, _productName(ref, data)), 'Struk $paymentId');
  }

  Future<void> _shareReceipt(BuildContext context, WidgetRef ref) async {
    final data = _data(context, ref);
    if (data == null) return;
    await sharePdf(context, () => buildReceiptPdf(data, _productName(ref, data)), 'struk-$paymentId.pdf');
  }

  String? _productName(WidgetRef ref, Map<String, dynamic> data) {
    final booking = data['booking'] as Map<String, dynamic>?;
    final productId = booking?['product_id'] as String?;
    return productId == null ? null : ref.read(catalogProvider).value?.byId(productId)?.nama;
  }

  String _getStatusLabel(String status) {
    switch (status) {
      case 'pending':
        return 'Menunggu Verifikasi';
      case 'verified':
        return 'Terverifikasi';
      case 'rejected':
        return 'Ditolak';
      default:
        return status;
    }
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool isTotal;

  const _DetailRow({required this.icon, required this.label, required this.value, this.isTotal = false});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 20, color: theme.colorScheme.onSurface.withValues(alpha: 0.6)),
          const SizedBox(width: 12),
          Expanded(child: Text(label, style: isTotal ? theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600) : theme.textTheme.bodyMedium)),
          Text(value, style: isTotal ? theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700, color: theme.colorScheme.primary) : theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}

class _InfoItem extends StatelessWidget {
  final String label;
  final String value;
  final IconData? icon;

  const _InfoItem({required this.label, required this.value, this.icon});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 20, color: theme.colorScheme.onSurface.withValues(alpha: 0.6)),
          const SizedBox(height: 4),
        ],
        Text(label, style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.6))),
        const SizedBox(height: 2),
        Text(value, style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500)),
      ],
    );
  }
}
