// lib/presentation/vendor/bookings/vendor_bookings_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rentory/core/theme/app_icons.dart';
import '../../../core/auth/auth_state.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/format_utils.dart';
import '../../../data/mock/booking_mock.dart';
import '../../../data/mock/vendor_mock.dart';
import '../../../data/models/booking.dart';

class VendorBookingsScreen extends ConsumerWidget {
  const VendorBookingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kelola Booking'),
        actions: [
          IconButton(
            icon: const Icon(AppIcons.filter),
            tooltip: 'Filter',
            onPressed: () => _showFilterDialog(context, ref),
          ),
        ],
      ),
      body: _buildBody(authState),
    );
  }
  
  Widget _buildBody(AuthState authState) {
    return authState.maybeWhen(
      authenticated: (user, profile) {
        final vendor = getVendorByUserId(user.id);
        if (vendor == null) {
          return const Center(child: Text('Toko tidak ditemukan'));
        }
        
        final allBookings = getBookingsByVendor(vendor.id);
        
        return DefaultTabController(
          length: 4,
          child: Column(
            children: [
              TabBar(
                isScrollable: true,
                tabs: const [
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
                    _BookingsList(bookings: allBookings.where((b) => b.status == AppConstants.bookingDibatalkan || b.status == AppConstants.bookingSelesai).toList()),
                  ],
                ),
              ),
            ],
          ),
        );
      },
      orElse: () => const Center(child: CircularProgressIndicator()),
    );
  }
  
  void _showFilterDialog(BuildContext context, WidgetRef ref) {
    // TODO: Implement filter dialog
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

class _BookingCard extends StatelessWidget {
  final Booking booking;
  
  const _BookingCard({required this.booking, super.key});

  @override
  Widget build(BuildContext context) {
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
                const Spacer(),
                Text('ID: ${booking.id}', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.6))),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: theme.colorScheme.primaryContainer,
                  child: Icon(AppIcons.package, color: theme.colorScheme.primary),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Produk ID: ${booking.productId}', style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500)),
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
            Row(
              children: [
                Icon(AppIcons.calendar, size: 16, color: theme.colorScheme.onSurface.withValues(alpha: 0.6)),
                const SizedBox(width: 8),
                Text('${formatDate(startDate)} - ${formatDate(endDate)}', style: theme.textTheme.bodyMedium),
                const SizedBox(width: 16),
                Icon(booking.pickupOption == AppConstants.opsiDiantar ? AppIcons.truck : AppIcons.package, size: 16, color: theme.colorScheme.onSurface.withValues(alpha: 0.6)),
                const SizedBox(width: 8),
                Text(booking.pickupOption == AppConstants.opsiDiantar ? 'Diantar' : 'Ambil di Toko', style: theme.textTheme.bodyMedium),
              ],
            ),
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
                      onPressed: () => _rejectBooking(context),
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
                      onPressed: () => _confirmBooking(context),
                      icon: const Icon(AppIcons.check, size: 18),
                      label: const Text('Konfirmasi'),
                    ),
                  ),
                ],
              ),
            ] else ...[
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => context.push('/vendor/bookings/${booking.id}'),
                      icon: const Icon(AppIcons.eye, size: 18),
                      label: const Text('Detail'),
                    ),
                  ),
                  if (booking.status == AppConstants.bookingDikonfirmasi) ...[
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () => context.push('/vendor/rentals/create?bookingId=${booking.id}'),
                        icon: const Icon(AppIcons.creditCard, size: 18),
                        label: const Text('Mulai Sewa'),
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
  
  void _confirmBooking(BuildContext context) {
    final bookingIndex = mockBookings.indexWhere((b) => b.id == booking.id);
    if (bookingIndex != -1) {
      final updatedBooking = mockBookings[bookingIndex].copyWith(
        status: AppConstants.bookingDikonfirmasi,
        updatedAt: DateTime.now().toIso8601String(),
      );
      mockBookings[bookingIndex] = updatedBooking;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Booking ${booking.id} dikonfirmasi')),
    );
  }

  void _rejectBooking(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => _RejectDialog(bookingId: booking.id),
    );
  }
}

class _RejectDialog extends ConsumerStatefulWidget {
  final String bookingId;
  const _RejectDialog({required this.bookingId});

  @override
  ConsumerState<_RejectDialog> createState() => _RejectDialogState();
}

class _RejectDialogState extends ConsumerState<_RejectDialog> {
  final _reasonController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AlertDialog(
      title: const Text('Tolak Booking'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('Masukkan alasan penolakan:'),
          const SizedBox(height: 16),
          TextField(
            controller: _reasonController,
            maxLines: 3,
            decoration: const InputDecoration(
              hintText: 'Alasan...',
              border: OutlineInputBorder(),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: _isLoading ? null : () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: _isLoading ? null : _submitRejection,
          style: FilledButton.styleFrom(backgroundColor: Colors.red),
          child: _isLoading
              ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
              : const Text('Tolak'),
        ),
      ],
    );
  }

  Future<void> _submitRejection() async {
    if (_reasonController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Alasan wajib diisi')),
      );
      return;
    }
    setState(() => _isLoading = true);
    try {
      await Future.delayed(const Duration(milliseconds: 500));
      final bookingIndex = mockBookings.indexWhere((b) => b.id == widget.bookingId);
      if (bookingIndex != -1) {
        final updatedBooking = mockBookings[bookingIndex].copyWith(
          status: AppConstants.bookingDitolak,
          notes: _reasonController.text.trim(),
          updatedAt: DateTime.now().toIso8601String(),
        );
        mockBookings[bookingIndex] = updatedBooking;
      }
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Booking ${widget.bookingId} ditolak')),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menolak booking: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }
}