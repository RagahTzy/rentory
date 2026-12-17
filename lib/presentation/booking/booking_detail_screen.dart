// lib/presentation/booking/booking_detail_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rentory/core/theme/app_icons.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/format_utils.dart';
import '../../core/auth/auth_state.dart';
import '../../data/services/booking_service.dart';
import '../../data/services/vendor_service.dart';
import '../../data/models/booking.dart';
import '../../data/models/vendor.dart';
import 'booking_providers.dart';

class BookingDetailScreen extends ConsumerWidget {
  final String bookingId;
  const BookingDetailScreen({super.key, required this.bookingId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookingAsync = ref.watch(bookingDetailProvider(bookingId));

    return Scaffold(
      appBar: AppBar(title: Text('Detail Booking $bookingId')),
      body: bookingAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (booking) {
          if (booking == null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(AppIcons.info, size: 64, color: Colors.grey.shade400),
                  const SizedBox(height: 16),
                  Text('Booking tidak ditemukan', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 8),
                  FilledButton(onPressed: () => context.pop(), child: const Text('Kembali')),
                ],
              ),
            );
          }
          return _BookingDetailContent(booking: booking);
        },
      ),
    );
  }
}

class _BookingDetailContent extends StatelessWidget {
  final Booking booking;
  const _BookingDetailContent({required this.booking});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final vendor = VendorService.vendorById(booking.vendorId);
    final statusColor = _getStatusColor(booking.status, context);
    final statusLabel = _getStatusLabel(booking.status);
    final days = DateTime.parse(booking.endDate).difference(DateTime.parse(booking.startDate)).inDays + 1;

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
                        Text('Status Booking', style: theme.textTheme.labelMedium?.copyWith(color: statusColor)),
                        Text(statusLabel, style: theme.textTheme.titleMedium?.copyWith(color: statusColor, fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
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

          // Booking Details
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Detail Sewa', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 16),
                  _DetailRow(icon: AppIcons.calendar, label: 'Tanggal', value: '${formatDate(DateTime.parse(booking.startDate))} - ${formatDate(DateTime.parse(booking.endDate))} ($days hari)'),
                  _DetailRow(icon: AppIcons.users, label: 'Jumlah', value: '${booking.qty} unit'),
                  _DetailRow(icon: AppIcons.mapPin, label: 'Pengambilan', value: booking.pickupOption == AppConstants.opsiAmbilDiToko ? 'Ambil di Toko' : 'Diantar ke Alamat'),
                  if (booking.deliveryAddress != null)
                    _DetailRow(icon: AppIcons.mapPin, label: 'Alamat Kirim', value: booking.deliveryAddress!),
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
                  _DetailRow(icon: AppIcons.currencyCircleDollar, label: 'Harga Sewa ($days hari × ${booking.qty})', value: formatCurrency(booking.subtotal)),
                  if (booking.deliveryFee > 0)
                    _DetailRow(icon: AppIcons.truck, label: 'Biaya Antar', value: formatCurrency(booking.deliveryFee)),
                  _DetailRow(icon: AppIcons.percent, label: 'Deposit (${booking.depositPercent}%)', value: formatCurrency(booking.depositAmount)),
                  const Divider(),
                  _DetailRow(icon: AppIcons.currencyCircleDollar, label: 'Total Dibayar', value: formatCurrency(booking.totalPaid), isTotal: true),
                  if (booking.totalPaid < booking.subtotal + booking.deliveryFee)
                    _DetailRow(icon: AppIcons.currencyCircleDollar, label: 'Sisa Bayar', value: formatCurrency(booking.subtotal + booking.deliveryFee - booking.totalPaid), isTotal: true),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Actions
          _BookingActions(booking: booking),
        ],
      ),
    );
  }

  Color _getStatusColor(String status, BuildContext context) {
    final theme = Theme.of(context);
    switch (status) {
      case AppConstants.bookingMenunggu:
        return Colors.orange;
      case AppConstants.bookingDikonfirmasi:
        return Colors.green;
      case AppConstants.bookingDitolak:
        return Colors.red;
      case AppConstants.bookingDibatalkan:
        return Colors.grey;
      default:
        return theme.colorScheme.primary;
    }
  }

  String _getStatusLabel(String status) {
    switch (status) {
      case AppConstants.bookingMenunggu:
        return 'Menunggu Konfirmasi';
      case AppConstants.bookingDikonfirmasi:
        return 'Dikonfirmasi';
      case AppConstants.bookingDitolak:
        return 'Ditolak';
      case AppConstants.bookingDibatalkan:
        return 'Dibatalkan';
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

class _BookingActions extends ConsumerWidget {
  final Booking booking;
  const _BookingActions({required this.booking});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    // Batalkan & Bayar DP hanya untuk penyewa pemilik booking; pemilik toko
    // juga membuka layar ini dari Kelola Booking.
    final isRenter = ref.watch(authStateProvider).maybeWhen(
      authenticated: (user, _) => user.id == booking.userId,
      orElse: () => false,
    );
    final canCancel = isRenter && booking.canCancel;
    final canPayDP = isRenter && booking.canPayDP;

    if (!canCancel && !canPayDP) return const SizedBox.shrink();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Aksi', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: 12),
            if (canCancel)
              OutlinedButton.icon(
                onPressed: () => _cancelBooking(context, ref),
                icon: const Icon(AppIcons.x, size: 18),
                label: const Text('Batalkan Booking'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.red,
                  side: const BorderSide(color: Colors.red),
                  minimumSize: const Size(double.infinity, 48),
                ),
              ),
            if (canPayDP) ...[
              if (canCancel) const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: () => context.push('/payment/booking/${booking.id}'),
                icon: const Icon(AppIcons.currencyCircleDollar, size: 18),
                label: const Text('Bayar DP'),
                style: FilledButton.styleFrom(minimumSize: const Size(double.infinity, 48)),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _cancelBooking(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Batalkan Booking'),
        content: const Text('Yakin ingin membatalkan booking ini?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Ya, Batalkan'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      // Disimpan ke Hive (dulu hanya mengubah list mock di memori).
      await BookingService.cancelBooking(booking.id);
      invalidateBookingData(ref);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Booking ${booking.id} dibatalkan')),
      );
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal membatalkan booking: $e')),
        );
      }
    }
  }
}