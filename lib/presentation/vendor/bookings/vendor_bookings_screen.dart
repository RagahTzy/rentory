// lib/presentation/vendor/bookings/vendor_bookings_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rentory/core/theme/app_icons.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/format_utils.dart';
import '../../../data/providers/vendor_providers.dart';
import '../../../data/services/product_service.dart';
import '../../../data/models/booking.dart';
import '../../booking/booking_providers.dart';
import 'booking_actions.dart';
import '../../shared/button_label.dart';
import '../../shared/product_image.dart';
import '../../../data/services/platform_service.dart';
import '../../../data/services/vendor_service.dart';
import '../../chat/chat_providers.dart';
import '../../shared/ui_kit.dart';

class VendorBookingsScreen extends ConsumerWidget {
  const VendorBookingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // vendor_id selalu dari toko milik user login (bukan ditulis di UI).
    final vendorAsync = ref.watch(currentVendorProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Kelola Booking')),
      body: vendorAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Gagal memuat toko: $e')),
        data: (vendor) {
          if (vendor == null) return const Center(child: Text('Toko tidak ditemukan'));
          final bookingsAsync = ref.watch(vendorBookingsProvider(vendor.id));
          return bookingsAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text('Gagal memuat booking: $e')),
            data: (allBookings) => DefaultTabController(
              length: 4,
              child: Column(
                children: [
                  const TabBar(
                    isScrollable: true,
                    tabAlignment: TabAlignment.start,
                    tabs: [
                      Tab(text: 'Semua'),
                      Tab(text: 'Menunggu'),
                      Tab(text: 'Dikonfirmasi'),
                      Tab(text: 'Selesai/Batal'),
                    ],
                  ),
                  Expanded(
                    child: TabBarView(
                      children: [
                        _BookingsList(bookings: allBookings),
                        _BookingsList(bookings: allBookings.where((b) => b.status == AppConstants.bookingMenunggu).toList()),
                        _BookingsList(bookings: allBookings.where((b) => b.status == AppConstants.bookingDikonfirmasi).toList()),
                        _BookingsList(
                          bookings: allBookings
                              .where((b) =>
                                  b.status == AppConstants.bookingDibatalkan ||
                                  b.status == AppConstants.bookingDitolak ||
                                  b.status == AppConstants.bookingSelesai)
                              .toList(),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _BookingsList extends StatelessWidget {
  final List<Booking> bookings;
  
  const _BookingsList({required this.bookings});

  @override
  Widget build(BuildContext context) {
    if (bookings.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(AppIcons.calendar, size: 64, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            Text('Tidak ada booking', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text('Booking akan muncul di sini', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.grey.shade600)),
          ],
        ),
      );
    }
    
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: bookings.length,
      itemBuilder: (context, index) {
        final booking = bookings[index];
        return _BookingCard(booking: booking);
      },
    );
  }
}

class _BookingCard extends ConsumerWidget {
  final Booking booking;

  const _BookingCard({required this.booking});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final startDate = DateTime.parse(booking.startDate);
    final endDate = DateTime.parse(booking.endDate);
    final days = endDate.difference(startDate).inDays;
    
    Color statusColor;
    IconData statusIcon;
    String statusLabel;
    
    switch (booking.status) {
      case AppConstants.bookingMenunggu:
        statusColor = Colors.orange;
        statusIcon = AppIcons.clock;
        statusLabel = 'Menunggu Konfirmasi';
        break;
      case AppConstants.bookingDikonfirmasi:
        statusColor = Colors.blue;
        statusIcon = AppIcons.checkCircle;
        statusLabel = 'Dikonfirmasi';
        break;
      case AppConstants.bookingDibatalkan:
        statusColor = Colors.red;
        statusIcon = AppIcons.x;
        statusLabel = 'Dibatalkan';
        break;
      case AppConstants.bookingDitolak:
        statusColor = Colors.red;
        statusIcon = AppIcons.x;
        statusLabel = 'Ditolak';
        break;
      case AppConstants.bookingSelesai:
        statusColor = Colors.green;
        statusIcon = AppIcons.checkCircle;
        statusLabel = 'Selesai';
        break;
      default:
        statusColor = Colors.grey;
        statusIcon = AppIcons.info;
        statusLabel = booking.status;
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
                    color: statusColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(statusIcon, size: 14, color: statusColor),
                      const SizedBox(width: 4),
                      Text(statusLabel, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: statusColor)),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(child: Text('ID: ${booking.id}', textAlign: TextAlign.end, overflow: TextOverflow.ellipsis, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.6)))),
              ],
            ),
            const SizedBox(height: 10),
            // Penyewa (dari buku kontak) + catatan blacklist toko + chat.
            Row(
              children: [
                InitialAvatar(PlatformService.displayName(booking.userId), radius: 16),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    PlatformService.displayName(booking.userId),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                  ),
                ),
                if (PlatformService.isBlacklistedNow(booking.vendorId, booking.userId))
                  StatusPill(label: 'Blacklist', color: theme.colorScheme.error, icon: AppIcons.prohibit),
                IconButton(
                  tooltip: 'Chat penyewa',
                  visualDensity: VisualDensity.compact,
                  icon: Icon(AppIcons.chatCircle, color: theme.colorScheme.primary),
                  onPressed: () {
                    final store = VendorService.vendorById(booking.vendorId);
                    if (store != null) openChatWithRenter(context, ref, store, booking.userId);
                  },
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                ProductThumb(booking.productId),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        ref.watch(productDetailProvider(booking.productId)).value?.nama ?? 'Produk #${booking.productId}',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
                      ),
                      Text('Qty: ${booking.qty} • ${days} hari', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.6))),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(formatCurrency(booking.subtotal), style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                    Text('DP: ${formatCurrency(booking.depositAmount)}', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.primary)),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Wrap: info pengambilan turun baris di HP kecil (dulu overflow 29–104 px).
            Wrap(
              spacing: 16,
              runSpacing: 4,
              children: [
                Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(AppIcons.calendar, size: 16, color: theme.colorScheme.onSurface.withValues(alpha: 0.6)),
                  const SizedBox(width: 8),
                  Flexible(child: Text('${formatDate(startDate)} - ${formatDate(endDate)}', style: theme.textTheme.bodyMedium)),
                ]),
                Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(booking.pickupOption == AppConstants.opsiDiantar ? AppIcons.truck : AppIcons.package, size: 16, color: theme.colorScheme.onSurface.withValues(alpha: 0.6)),
                  const SizedBox(width: 8),
                  Text(booking.pickupOption == AppConstants.opsiDiantar ? 'Diantar' : 'Ambil di Toko', style: theme.textTheme.bodyMedium),
                ]),
              ],
            ),
            if (booking.deliveryAddress != null) ...[
              const SizedBox(height: 6),
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Icon(AppIcons.mapPin, size: 16, color: theme.colorScheme.onSurface.withValues(alpha: 0.6)),
                const SizedBox(width: 8),
                Expanded(child: Text(booking.deliveryAddress!, style: theme.textTheme.bodySmall)),
              ]),
            ],
            if (booking.notes != null && booking.notes!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(AppIcons.note, size: 16, color: theme.colorScheme.onSurface.withValues(alpha: 0.6)),
                    const SizedBox(width: 8),
                    Expanded(child: Text(booking.notes ?? '', style: theme.textTheme.bodySmall)),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 16),
            if (booking.status == AppConstants.bookingMenunggu) ...[
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => rejectBooking(context, ref, booking),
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
                      onPressed: () => confirmBooking(context, ref, booking),
                      icon: const Icon(AppIcons.check, size: 18),
                      label: const ButtonLabel('Konfirmasi'),
                    ),
                  ),
                ],
              ),
            ] else ...[
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => context.push('/booking/${booking.id}'),
                      icon: const Icon(AppIcons.eye, size: 18),
                      label: const ButtonLabel('Detail'),
                    ),
                  ),
                  if (booking.status == AppConstants.bookingDikonfirmasi) ...[
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton.icon(
                        // Sewa sudah dibuat saat konfirmasi → lanjut di Transaksi Sewa.
                        onPressed: () => context.push('/vendor/rentals'),
                        icon: const Icon(AppIcons.handshake, size: 18),
                        label: const ButtonLabel('Lihat Sewa'),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
