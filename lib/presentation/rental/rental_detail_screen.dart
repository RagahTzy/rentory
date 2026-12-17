// lib/presentation/rental/rental_detail_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rentory/core/theme/app_icons.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/format_utils.dart';
import '../../data/services/payment_service.dart';
import '../../data/services/vendor_service.dart';
import '../../data/models/rental.dart';
import '../../data/models/vendor.dart';
import 'rental_providers.dart';
import '../shared/photo_view.dart';
import '../shared/button_label.dart';
import 'rental_support_section.dart';

class RentalDetailScreen extends ConsumerWidget {
  final String rentalId;
  const RentalDetailScreen({super.key, required this.rentalId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rentalAsync = ref.watch(rentalDetailProvider(rentalId));

    return Scaffold(
      appBar: AppBar(title: Text('Detail Sewa $rentalId')),
      body: rentalAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (rental) {
          if (rental == null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(AppIcons.info, size: 64, color: Colors.grey.shade400),
                  const SizedBox(height: 16),
                  Text('Sewa tidak ditemukan', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 8),
                  FilledButton(onPressed: () => context.pop(), child: const Text('Kembali')),
                ],
              ),
            );
          }
          return _RentalDetailContent(rental: rental);
        },
      ),
    );
  }
}

class _RentalDetailContent extends StatelessWidget {
  final Rental rental;
  const _RentalDetailContent({required this.rental});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final vendor = VendorService.vendorById(rental.vendorId);
    final statusColor = _getStatusColor(rental.status, context);
    final statusLabel = _getStatusLabel(rental.status);
    final days = DateTime.parse(rental.endDate).difference(DateTime.parse(rental.startDate)).inDays + 1;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Status Header
          Card(
            color: statusColor.withValues(alpha: 0.1),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(AppIcons.info, color: statusColor),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Status Sewa', style: theme.textTheme.labelMedium?.copyWith(color: statusColor)),
                        Text(statusLabel, style: theme.textTheme.titleMedium?.copyWith(color: statusColor, fontWeight: FontWeight.w600)),
                        if (rental.isOverdue)
                          Text('TERLAMBAT ${rental.daysOverdue} HARI', style: theme.textTheme.labelSmall?.copyWith(color: Colors.red, fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Action Buttons based on status
          _buildActionButtons(context, rental),
          const SizedBox(height: 16),

          // Vendor Info
          if (vendor != null) ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Info Toko', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 24,
                          backgroundColor: theme.colorScheme.primaryContainer,
                          child: Icon(AppIcons.storefront, color: theme.colorScheme.primary),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(vendor.namaToko, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                              Text('${vendor.kota} • ${vendor.alamat}', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.6))),
                            ],
                          ),
                        ),
                        Column(
                          children: [
                            Icon(AppIcons.star, color: Colors.amber),
                            Text('${vendor.ratingRata}', style: const TextStyle(fontWeight: FontWeight.w600)),
                            Text('(${vendor.totalReview})', style: theme.textTheme.bodySmall),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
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

          // Rental Details
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Detail Sewa', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 16),
                  _DetailRow(icon: AppIcons.calendar, label: 'Periode', value: '${formatDate(DateTime.parse(rental.startDate))} - ${formatDate(DateTime.parse(rental.endDate))} ($days hari)'),
                  _DetailRow(icon: AppIcons.users, label: 'Jumlah', value: '${rental.qty} unit'),
                  _DetailRow(icon: AppIcons.mapPin, label: 'Pengambilan', value: rental.pickupOption == AppConstants.opsiAmbilDiToko ? 'Ambil di Toko' : 'Diantar ke Alamat'),
                  if (rental.deliveryAddress != null)
                    _DetailRow(icon: AppIcons.mapPin, label: 'Alamat Kirim', value: rental.deliveryAddress!),
                  if (rental.actualStartDate != null)
                    _DetailRow(icon: AppIcons.checkCircle, label: 'Serah Terima', value: formatDateTime(DateTime.parse(rental.actualStartDate!))),
                  if (rental.actualEndDate != null)
                                      _DetailRow(icon: AppIcons.arrowsClockwise, label: 'Pengembalian', value: formatDateTime(DateTime.parse(rental.actualEndDate!))),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Price Breakdown
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Rincian Biaya', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 16),
                  _DetailRow(icon: AppIcons.currencyCircleDollar, label: 'Harga Sewa ($days hari × ${rental.qty})', value: formatCurrency(rental.subtotal)),
                  if (rental.deliveryFee > 0)
                    _DetailRow(icon: AppIcons.truck, label: 'Biaya Antar', value: formatCurrency(rental.deliveryFee)),
                  _DetailRow(icon: AppIcons.percent, label: 'Deposit', value: formatCurrency(rental.depositAmount)),
                  if (rental.lateFee > 0)
                                      _DetailRow(icon: AppIcons.warningCircle, label: 'Denda Keterlambatan', value: formatCurrency(rental.lateFee)),
                                    if (rental.damageFee > 0)
                                      _DetailRow(icon: AppIcons.warning, label: 'Biaya Kerusakan', value: formatCurrency(rental.damageFee)),
                  const Divider(),
                  _DetailRow(icon: AppIcons.currencyCircleDollar, label: 'Total', value: formatCurrency(rental.totalAmount), isTotal: true),
                  _DetailRow(icon: AppIcons.currencyCircleDollar, label: 'Total Dibayar', value: formatCurrency(rental.totalPaid), isTotal: true),
                  if (rental.remainingAmount > 0)
                    _DetailRow(icon: AppIcons.currencyCircleDollar, label: 'Sisa Bayar', value: formatCurrency(rental.remainingAmount), isTotal: true),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Photos
          if (rental.handoverPhotoUrl != null || rental.returnPhotoUrl != null) ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Foto Bukti', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 12),
                    if (rental.handoverPhotoUrl != null) ...[
                      Text('Serah Terima', style: theme.textTheme.labelMedium),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: PhotoView(rental.handoverPhotoUrl!, height: 200),
                      ),
                      const SizedBox(height: 16),
                    ],
                    if (rental.returnPhotoUrl != null) ...[
                      Text('Pengembalian', style: theme.textTheme.labelMedium),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: PhotoView(rental.returnPhotoUrl!, height: 200),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],

          // Chat, ulasan, laporkan masalah (sengketa)
          RentalSupportSection(rental: rental),
        ],
      ),
    );
  }

  /// Buat tagihan denda (tarif denda toko × hari terlambat) lalu buka layar
  /// upload bukti. Dulu tombol "Bayar Denda" tidak melakukan apa-apa.
  Future<void> _payLateFee(BuildContext context, Rental rental) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final tarif = VendorService.vendorById(rental.vendorId)?.tarifDendaPerHari ?? 50000;
      final existing = (await PaymentService.getPaymentsByRental(rental.id))
          .where((p) => p.type == AppConstants.paymentDenda && p.status == AppConstants.payPending)
          .toList();
      final payment = existing.isNotEmpty
          ? existing.first
          : await PaymentService.createPayment(
              rentalId: rental.id,
              bookingId: rental.bookingId,
              userId: rental.userId,
              vendorId: rental.vendorId,
              type: AppConstants.paymentDenda,
              amount: rental.daysOverdue * tarif,
            );
      if (!context.mounted) return;
      context.push('/payment/${rental.id}/upload-proof/${payment.id}');
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Gagal membuat tagihan denda: $e')));
    }
  }

  Widget _buildActionButtons(BuildContext context, Rental rental) {
    final theme = Theme.of(context);
    final actions = <Widget>[];

    if (rental.canHandover) {
      actions.add(
        Expanded(
          child: FilledButton.icon(
            onPressed: () => context.push('/rental/${rental.id}/handover'),
            icon: const Icon(AppIcons.handshake),
            label: const ButtonLabel('Serah Terima'),
          ),
        ),
      );
    }
    if (rental.canReturn) {
            if (actions.isNotEmpty) actions.add(const SizedBox(width: 12));
            actions.add(
              Expanded(
                child: FilledButton.icon(
                  onPressed: () => context.push('/rental/${rental.id}/return'),
                  icon: const Icon(AppIcons.arrowsClockwise),
                  label: const ButtonLabel('Pengembalian'),
                ),
              ),
            );
          }
    if (rental.canExtend) {
      if (actions.isNotEmpty) actions.add(const SizedBox(width: 12));
      actions.add(
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => context.push('/rental/${rental.id}/extend'),
            icon: const Icon(AppIcons.plus),
            label: const ButtonLabel('Perpanjang'),
          ),
        ),
      );
    }
    if (rental.isOverdue) {
      if (actions.isNotEmpty) actions.add(const SizedBox(width: 12));
            actions.add(
              Expanded(
                child: FilledButton.icon(
                  onPressed: () => _payLateFee(context, rental),
                  style: FilledButton.styleFrom(backgroundColor: Colors.red),
                  icon: const Icon(AppIcons.warningCircle),
                  label: const ButtonLabel('Bayar Denda'),
                ),
              ),
            );
    }

    if (actions.isEmpty) return const SizedBox.shrink();
    return Row(children: actions);
  }

  Color _getStatusColor(String status, BuildContext context) {
    final theme = Theme.of(context);
    switch (status) {
      case AppConstants.rentalAktif:
        return Colors.blue;
      case AppConstants.rentalSelesai:
        return Colors.green;
      case AppConstants.rentalDibatalkan:
        return Colors.grey;
      case AppConstants.rentalSengketa:
        return Colors.red;
      default:
        return theme.colorScheme.primary;
    }
  }

  String _getStatusLabel(String status) {
    switch (status) {
      case AppConstants.rentalAktif:
        return 'Aktif';
      case AppConstants.rentalSelesai:
        return 'Selesai';
      case AppConstants.rentalDibatalkan:
        return 'Dibatalkan';
      case AppConstants.rentalSengketa:
        return 'Sengketa';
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: theme.colorScheme.onSurface.withValues(alpha: 0.6)),
          const SizedBox(width: 12),
          Expanded(child: Text(label, style: isTotal ? theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600) : theme.textTheme.bodyMedium)),
          const SizedBox(width: 12),
          // Nilai panjang (mis. periode tanggal) turun baris, tidak overflow.
          Expanded(child: Text(value, textAlign: TextAlign.end, style: isTotal ? theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700, color: theme.colorScheme.primary) : theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500))),
        ],
      ),
    );
  }
}

class _InfoItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoItem({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Icon(icon, size: 20, color: theme.colorScheme.primary),
        const SizedBox(height: 4),
        Text(label, style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.6))),
        // Nilai satu kata (jam "07:00-23:00", no. HP) dikecilkan agar muat satu
        // baris; dulu dipotong di tengah ("23:0│0"). Yang berspasi boleh turun baris.
        if (value.contains(' '))
          Text(value, style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w500), textAlign: TextAlign.center)
        else
          FittedBox(fit: BoxFit.scaleDown, child: Text(value, maxLines: 1, softWrap: false, style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w500))),
      ],
    );
  }
}

String formatDateTime(DateTime dt) => '${formatDate(dt)} ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';