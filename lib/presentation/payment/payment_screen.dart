import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rentory/core/theme/app_icons.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/format_utils.dart';
import '../../data/mock/booking_mock.dart';
import '../../data/models/booking.dart';
import '../../data/models/payment.dart';
import '../../data/providers/payment_providers.dart';
import '../booking/booking_providers.dart';
import '../rental/rental_providers.dart';

class PaymentScreen extends ConsumerWidget {
  final String? rentalId;
  final String? bookingId;
  const PaymentScreen({super.key, this.rentalId, this.bookingId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isBooking = bookingId != null;
    final id = isBooking ? bookingId! : rentalId!;

    if (isBooking) {
      final paymentsAsync = ref.watch(paymentsByBookingProvider(id));
      return paymentsAsync.when(
        loading: () => Scaffold(appBar: AppBar(title: Text('Pembayaran Booking $id')), body: const Center(child: CircularProgressIndicator())),
        error: (e, _) => Scaffold(appBar: AppBar(title: Text('Pembayaran Booking $id')), body: Center(child: Text('Error: $e'))),
        data: (payments) => _BookingPaymentContent(bookingId: id, payments: payments),
      );
    } else {
      final paymentsAsync = ref.watch(paymentsByRentalProvider(id));
      return paymentsAsync.when(
        loading: () => Scaffold(appBar: AppBar(title: Text('Pembayaran Rental $id')), body: const Center(child: CircularProgressIndicator())),
        error: (e, _) => Scaffold(appBar: AppBar(title: Text('Pembayaran Rental $id')), body: Center(child: Text('Error: $e'))),
        data: (payments) => _RentalPaymentContent(rentalId: id, payments: payments),
      );
    }
  }
}

class _BookingPaymentContent extends ConsumerWidget {
  final String bookingId;
  final List<Payment> payments;
  const _BookingPaymentContent({required this.bookingId, required this.payments});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final bookingAsync = ref.watch(bookingDetailProvider(bookingId));

    return Scaffold(
      appBar: AppBar(title: Text('Pembayaran Booking $bookingId')),
      body: bookingAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (booking) {
          if (booking == null) return Center(child: Text('Booking tidak ditemukan'));
          final remaining = booking.subtotal + booking.deliveryFee - booking.totalPaid;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Booking #$bookingId', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                        const SizedBox(height: 8),
                        Text('Total Sewa: ${formatCurrency(booking.subtotal)}', style: theme.textTheme.bodyMedium),
                        Text('Biaya Antar: ${formatCurrency(booking.deliveryFee)}', style: theme.textTheme.bodyMedium),
                        Text('Deposit: ${formatCurrency(booking.depositAmount)}', style: theme.textTheme.bodyMedium),
                        const Divider(),
                        Text('Total Dibayar: ${formatCurrency(booking.totalPaid)}', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700, color: theme.colorScheme.primary)),
                        if (remaining > 0)
                          Text('Sisa Bayar: ${formatCurrency(remaining)}', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700, color: Colors.orange)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text('Riwayat Pembayaran', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                const SizedBox(height: 12),
                if (payments.isEmpty)
                  Center(child: Text('Belum ada pembayaran', style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey.shade600)))
                else
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: payments.length,
                    itemBuilder: (context, index) {
                      final payment = payments[index];
                      return _PaymentListItem(payment: payment, isBooking: true);
                    },
                  ),
                const SizedBox(height: 24),
                if (booking.canPayDP)
                  FilledButton.icon(
                    onPressed: () => context.push('/payment/booking/$bookingId/upload-proof/${generatePaymentId()}'),
                    icon: const Icon(AppIcons.currencyCircleDollar),
                    label: const Text('Bayar DP Sekarang'),
                    style: FilledButton.styleFrom(minimumSize: const Size(double.infinity, 48)),
                  ),
                if (booking.canPayFull) ...[
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: () => context.push('/payment/booking/$bookingId/upload-proof/${generatePaymentId()}?type=pelunasan'),
                    icon: const Icon(AppIcons.currencyCircleDollar),
                    label: const Text('Bayar Pelunasan'),
                    style: FilledButton.styleFrom(minimumSize: const Size(double.infinity, 48)),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class _RentalPaymentContent extends ConsumerWidget {
  final String rentalId;
  final List<Payment> payments;
  const _RentalPaymentContent({required this.rentalId, required this.payments});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final rentalAsync = ref.watch(rentalDetailProvider(rentalId));

    return Scaffold(
      appBar: AppBar(title: Text('Pembayaran Rental $rentalId')),
      body: rentalAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (rental) {
          if (rental == null) return Center(child: Text('Rental tidak ditemukan'));

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Rental #$rentalId', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                        const SizedBox(height: 8),
                        Text('Total Sewa: ${formatCurrency(rental.subtotal)}', style: theme.textTheme.bodyMedium),
                        Text('Biaya Antar: ${formatCurrency(rental.deliveryFee)}', style: theme.textTheme.bodyMedium),
                        Text('Deposit: ${formatCurrency(rental.depositAmount)}', style: theme.textTheme.bodyMedium),
                        const Divider(),
                        Text('Total Dibayar: ${formatCurrency(rental.totalPaid)}', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700, color: theme.colorScheme.primary)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text('Riwayat Pembayaran', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                const SizedBox(height: 12),
                if (payments.isEmpty)
                  Center(child: Text('Belum ada pembayaran', style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey.shade600)))
                else
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: payments.length,
                    itemBuilder: (context, index) {
                      final payment = payments[index];
                      return _PaymentListItem(payment: payment, isBooking: false);
                    },
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _PaymentListItem extends ConsumerWidget {
  final Payment payment;
  final bool isBooking;
  const _PaymentListItem({required this.payment, required this.isBooking});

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
            if (payment.notes != null && payment.notes!.isNotEmpty) ...[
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
          ],
        ),
      ),
    );
  }
}
