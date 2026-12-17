// lib/presentation/vendor/vendor_bookings_screen.dart
//
// Kelola Booking (route /vendor/bookings): booking masuk ke toko milik user
// yang login. Konfirmasi → sewa dibuat; Tolak → wajib alasan.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rentory/core/theme/app_icons.dart';

import '../../core/constants/app_constants.dart';
import '../../core/utils/format_utils.dart';
import '../../data/models/booking.dart';
import '../../data/providers/booking_providers.dart';
import '../../data/services/booking_service.dart';
import '../shared/rental_widgets.dart';
import 'booking_actions.dart';

class VendorBookingsScreen extends ConsumerWidget {
  const VendorBookingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookingsAsync = ref.watch(vendorBookingsProvider);
    final all = bookingsAsync.value ?? const <Booking>[];
    final menunggu = all.where((b) => b.status == AppConstants.bookingMenunggu).toList();
    final dikonfirmasi = all.where((b) => b.status == AppConstants.bookingDikonfirmasi).toList();
    final riwayat = all
        .where((b) => b.status != AppConstants.bookingMenunggu && b.status != AppConstants.bookingDikonfirmasi)
        .toList();

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Kelola Booking'),
          bottom: TabBar(
            // Bisa digeser: 3 tab tetap di HP 360 dp hanya ±88 dp per tab →
            // "Dikonfirmasi (1)" terpotong per huruf.
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: [
              countTab('Menunggu', menunggu.length),
              countTab('Dikonfirmasi', dikonfirmasi.length),
              const Tab(text: 'Riwayat'),
            ],
          ),
        ),
        body: bookingsAsync.when(
          skipLoadingOnRefresh: true,
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Gagal memuat booking: $e')),
          data: (_) => TabBarView(
            children: [
              _BookingList(
                bookings: menunggu,
                empty: const EmptyState(
                  icon: AppIcons.calendarBlank,
                  title: 'Tidak ada booking baru',
                  message: 'Booking dari penyewa yang perlu kamu konfirmasi akan muncul di sini.',
                ),
              ),
              _BookingList(
                bookings: dikonfirmasi,
                empty: const EmptyState(
                  icon: AppIcons.checkCircle,
                  title: 'Belum ada booking dikonfirmasi',
                  message: 'Booking yang kamu konfirmasi otomatis menjadi sewa di menu Sewa Aktif.',
                ),
              ),
              _BookingList(
                bookings: riwayat,
                empty: const EmptyState(
                  icon: AppIcons.receipt,
                  title: 'Belum ada riwayat',
                  message: 'Booking yang ditolak, dibatalkan, atau selesai akan muncul di sini.',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BookingList extends ConsumerWidget {
  final List<Booking> bookings;
  final Widget empty;
  const _BookingList({required this.bookings, required this.empty});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return RefreshIndicator(
      onRefresh: () async {
        invalidateBookingData(ref);
        await ref.read(vendorBookingsProvider.future);
      },
      child: bookings.isEmpty
          ? ListView(physics: const AlwaysScrollableScrollPhysics(), children: [SizedBox(height: 420, child: empty)])
          : ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              itemCount: bookings.length,
              itemBuilder: (context, i) => _VendorBookingCard(booking: bookings[i]),
            ),
    );
  }
}

class _VendorBookingCard extends ConsumerStatefulWidget {
  final Booking booking;
  const _VendorBookingCard({required this.booking});

  @override
  ConsumerState<_VendorBookingCard> createState() => _VendorBookingCardState();
}

class _VendorBookingCardState extends ConsumerState<_VendorBookingCard> {
  bool _busy = false;

  Future<void> _act(Future<bool> Function(BuildContext, WidgetRef, Booking) flow) async {
    setState(() => _busy = true);
    await flow(context, ref, widget.booking);
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final b = widget.booking;
    final theme = Theme.of(context);
    final days = rentalDays(b.startDate, b.endDate);
    final rental = b.status == AppConstants.bookingDikonfirmasi ? BookingService.rentalForBooking(b.id) : null;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Align(alignment: Alignment.centerLeft, child: StatusChip(bookingStatusStyle(b)))),
                const SizedBox(width: 8),
                Text(
                  formatRelativeTime(DateTime.parse(b.createdAt)),
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ProductSummaryRow(
              productId: b.productId,
              subtitle: '${b.qty} unit • $days hari',
              trailing: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(formatCurrency(b.subtotal), style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                  Text('DP ${formatCurrency(b.depositAmount)}', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.primary)),
                ],
              ),
            ),
            const SizedBox(height: 6),
            InfoLine(AppIcons.calendar, dateRange(b.startDate, b.endDate)),
            InfoLine(AppIcons.user, 'Penyewa #${b.userId}'),
            InfoLine(
              b.pickupOption == AppConstants.opsiDiantar ? AppIcons.truck : AppIcons.storefront,
              b.pickupOption == AppConstants.opsiDiantar
                  ? 'Diantar${b.deliveryFee > 0 ? ' (+${formatCurrency(b.deliveryFee)})' : ''}'
                  : 'Ambil di toko',
            ),
            if (b.notes?.isNotEmpty == true)
              InfoLine(
                AppIcons.note,
                b.notes!,
                color: b.status == AppConstants.bookingDitolak ? theme.colorScheme.error : null,
              ),
            if (b.status == AppConstants.bookingMenunggu) ...[
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _busy ? null : () => _act(rejectBookingFlow),
                      icon: const Icon(AppIcons.x, size: 18),
                      label: const ButtonLabel('Tolak'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: theme.colorScheme.error,
                        side: BorderSide(color: theme.colorScheme.error),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _busy ? null : () => _act(confirmBookingFlow),
                      icon: _busy
                          ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                          : const Icon(AppIcons.check, size: 18),
                      label: const ButtonLabel('Konfirmasi'),
                    ),
                  ),
                ],
              ),
            ] else if (rental != null) ...[
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => context.push('/rental/${rental.id}'),
                  icon: const Icon(AppIcons.package, size: 18),
                  label: const ButtonLabel('Lihat Sewa'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
