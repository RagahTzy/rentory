// lib/presentation/vendor/bookings/booking_actions.dart
//
// Aksi pemilik toko atas booking & pembayaran, dipakai Kelola Booking dan
// Dashboard Toko. Semua tersimpan ke Hive lewat service, lalu provider
// disegarkan (dulu hanya mengubah list mock, atau tombolnya belum berfungsi).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../data/models/booking.dart';
import '../../../data/models/payment.dart';
import '../../../data/services/booking_service.dart';
import '../../../data/services/payment_service.dart';
import '../../../data/services/app_notify.dart';
import '../../booking/booking_providers.dart';

/// Konfirmasi booking: status → dikonfirmasi dan data sewa dibuat
/// (sewa dibuat saat toko mengonfirmasi; Serah Terima mengisi tanggal mulai).
Future<void> confirmBooking(BuildContext context, WidgetRef ref, Booking booking) async {
  final messenger = ScaffoldMessenger.of(context);
  try {
    final fresh = await BookingService.getBookingById(booking.id);
    if (fresh == null || fresh.status != AppConstants.bookingMenunggu) {
      messenger.showSnackBar(const SnackBar(content: Text('Booking ini sudah diproses')));
      invalidateBookingData(ref);
      return;
    }
    await BookingService.updateBookingStatus(booking.id, AppConstants.bookingDikonfirmasi);
    await BookingService.createRentalFromBooking(fresh.copyWith(status: AppConstants.bookingDikonfirmasi));
    await AppNotify.user(
      booking.userId,
      title: 'Booking dikonfirmasi',
      body: 'Booking ${booking.id} diterima toko. Silakan bayar DP agar barang disiapkan.',
      type: 'booking_confirmed',
      referenceId: booking.id,
      referenceType: 'booking',
    );
    invalidateBookingData(ref);
    messenger.showSnackBar(SnackBar(content: Text('Booking ${booking.id} dikonfirmasi')));
  } catch (e) {
    messenger.showSnackBar(SnackBar(content: Text('Gagal mengonfirmasi: $e')));
  }
}

/// Tolak booking dengan alasan wajib.
Future<void> rejectBooking(BuildContext context, WidgetRef ref, Booking booking) async {
  final reason = await _askReason(context, title: 'Tolak Booking', label: 'Alasan penolakan');
  if (reason == null || !context.mounted) return;
  final messenger = ScaffoldMessenger.of(context);
  try {
    await BookingService.updateBookingStatus(booking.id, AppConstants.bookingDitolak, notes: reason);
    await AppNotify.user(
      booking.userId,
      title: 'Booking ditolak',
      body: 'Booking ${booking.id} ditolak toko: $reason',
      type: 'booking_rejected',
      referenceId: booking.id,
      referenceType: 'booking',
    );
    invalidateBookingData(ref);
    messenger.showSnackBar(SnackBar(content: Text('Booking ${booking.id} ditolak')));
  } catch (e) {
    messenger.showSnackBar(SnackBar(content: Text('Gagal menolak: $e')));
  }
}

/// Verifikasi (approved = true) atau tolak bukti pembayaran oleh toko.
Future<void> verifyPayment(BuildContext context, WidgetRef ref, Payment payment, {required bool approved}) async {
  String? reason;
  if (!approved) {
    reason = await _askReason(context, title: 'Tolak Pembayaran', label: 'Alasan penolakan');
    if (reason == null || !context.mounted) return;
  }
  final messenger = ScaffoldMessenger.of(context);
  try {
    await PaymentService.verifyPayment(
      paymentId: payment.id,
      approved: approved,
      adminNotes: reason,
      verifiedBy: 'vendor',
    );
    invalidateBookingData(ref);
    messenger.showSnackBar(SnackBar(
      content: Text(approved ? 'Pembayaran diverifikasi' : 'Pembayaran ditolak'),
    ));
  } catch (e) {
    messenger.showSnackBar(SnackBar(content: Text('Gagal memproses pembayaran: $e')));
  }
}

/// Dialog alasan; null jika dibatalkan. Tombol kirim aktif setelah alasan diisi.
Future<String?> _askReason(BuildContext context, {required String title, required String label}) {
  final controller = TextEditingController();
  return showDialog<String>(
    context: context,
    builder: (dialogContext) => StatefulBuilder(
      builder: (dialogContext, setDialogState) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLines: 3,
          onChanged: (_) => setDialogState(() {}),
          decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Batal')),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(dialogContext).colorScheme.error,
              foregroundColor: Theme.of(dialogContext).colorScheme.onError,
            ),
            onPressed: controller.text.trim().isEmpty
                ? null
                : () => Navigator.pop(dialogContext, controller.text.trim()),
            child: const Text('Tolak'),
          ),
        ],
      ),
    ),
  );
}
