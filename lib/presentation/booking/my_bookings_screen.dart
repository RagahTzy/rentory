// lib/presentation/booking/my_bookings_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rentory/core/theme/app_icons.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/format_utils.dart';
import '../../data/services/vendor_service.dart';
import '../../data/models/booking.dart';
import '../../data/models/vendor.dart';
import '../shared/product_image.dart';
import '../shared/product_name.dart';
import 'booking_providers.dart';

class MyBookingsScreen extends ConsumerWidget {
  const MyBookingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookingsAsync = ref.watch(myBookingsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Booking Saya')),
      body: bookingsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (bookings) {
          if (bookings.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(AppIcons.calendarBlank, size: 64, color: Colors.grey.shade400),
                  const SizedBox(height: 16),
                  Text('Belum ada booking', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 8),
                  Text('Booking pertama Anda akan muncul di sini', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.grey.shade600)),
                ],
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: bookings.length,
            itemBuilder: (context, index) {
              final booking = bookings[index];
              final vendor = VendorService.vendorById(booking.vendorId);
              return _BookingCard(booking: booking, vendor: vendor);
            },
          );
        },
      ),
    );
  }
}

class _BookingCard extends StatelessWidget {
  final Booking booking;
  final Vendor? vendor;
  const _BookingCard({required this.booking, this.vendor});

  @override
    Widget build(BuildContext context) {
      final theme = Theme.of(context);

      return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => context.push('/booking/${booking.id}'),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Booking #${booking.id}', style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.6))),
                        const SizedBox(height: 4),
                        if (vendor != null)
                                                  Text(vendor!.namaToko, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                  Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: _getStatusColor(booking.status, context).withValues(alpha: 0.1),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(_getStatusLabel(booking.status), style: TextStyle(color: _getStatusColor(booking.status, context), fontWeight: FontWeight.w600, fontSize: 12)),
                                    ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  ProductThumb(booking.productId),
                  const SizedBox(width: 12),
                  Expanded(child: ProductName(booking.productId, style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500))),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(AppIcons.calendar,size: 16, color: theme.colorScheme.onSurface.withValues(alpha: 0.6)),
                  const SizedBox(width: 8),
                  Flexible(child: Text('${formatDate(DateTime.parse(booking.startDate))} - ${formatDate(DateTime.parse(booking.endDate))}', style: theme.textTheme.bodySmall)),
                  const SizedBox(width: 16),
                  Icon(AppIcons.users, size: 16, color: theme.colorScheme.onSurface.withValues(alpha: 0.6)),
                  const SizedBox(width: 8),
                  Text('${booking.qty} unit', style: theme.textTheme.bodySmall),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(AppIcons.currencyCircleDollar, size: 16, color: theme.colorScheme.onSurface.withValues(alpha: 0.6)),
                  const SizedBox(width: 8),
                  Text('${formatCurrency(booking.subtotal)} (DP: ${formatCurrency(booking.depositAmount)})', style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w500)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getStatusLabel(String status) {
      switch (status) {
        case AppConstants.bookingMenunggu:
          return 'Menunggu';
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
}
