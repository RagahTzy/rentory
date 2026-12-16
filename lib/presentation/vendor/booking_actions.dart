// lib/presentation/vendor/booking_actions.dart
//
// Aksi pengusaha atas booking masuk: konfirmasi & tolak. Dipakai Dashboard
// Toko dan layar Kelola Booking supaya alurnya sama. Toko diambil dari
// currentVendorProvider (bukan vendor_id di UI); validasi kepemilikan
// dilakukan BookingService.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/booking.dart';
import '../../data/providers/booking_providers.dart';
import '../../data/providers/vendor_providers.dart';
import '../../data/services/booking_service.dart';
import '../../data/services/product_service.dart';

/// Konfirmasi booking → sewa dibuat. Mengembalikan true jika berhasil.
Future<bool> confirmBookingFlow(BuildContext context, WidgetRef ref, Booking booking) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Konfirmasi booking?'),
      content: const Text(
        'Barang akan dicatat sebagai disewa pada tanggal tersebut dan penyewa bisa '
        'melanjutkan pembayaran. Serah terima barang dicatat terpisah di menu Sewa Aktif.',
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
        FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Konfirmasi')),
      ],
    ),
  );
  if (ok != true || !context.mounted) return false;

  return _run(context, ref, 'Booking dikonfirmasi — sewa dibuat', (vendorId) async {
    // Stok dari katalog (jika sudah dimuat) untuk cek bentrok jadwal.
    final stok = ref.read(catalogProvider).value?.byId(booking.productId)?.stok;
    await BookingService.confirm(bookingId: booking.id, vendorId: vendorId, stok: stok);
  });
}

/// Tolak booking dengan alasan (wajib). Mengembalikan true jika berhasil.
Future<bool> rejectBookingFlow(BuildContext context, WidgetRef ref, Booking booking) async {
  final reason = await showDialog<String>(
    context: context,
    builder: (context) => const _RejectReasonDialog(),
  );
  if (reason == null || !context.mounted) return false;

  return _run(context, ref, 'Booking ditolak', (vendorId) async {
    await BookingService.reject(bookingId: booking.id, vendorId: vendorId, reason: reason);
  });
}

Future<bool> _run(
  BuildContext context,
  WidgetRef ref,
  String successMessage,
  Future<void> Function(String vendorId) action,
) async {
  final messenger = ScaffoldMessenger.of(context);
  try {
    final vendor = await ref.read(currentVendorProvider.future);
    if (vendor == null) throw const BookingException('Toko tidak ditemukan');
    await action(vendor.id);
    invalidateBookingData(ref);
    messenger.showSnackBar(SnackBar(content: Text(successMessage)));
    return true;
  } catch (e) {
    messenger.showSnackBar(SnackBar(content: Text('Gagal: $e')));
    return false;
  }
}

class _RejectReasonDialog extends StatefulWidget {
  const _RejectReasonDialog();

  @override
  State<_RejectReasonDialog> createState() => _RejectReasonDialogState();
}

class _RejectReasonDialogState extends State<_RejectReasonDialog> {
  final _formKey = GlobalKey<FormState>();
  final _reason = TextEditingController();

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Tolak booking'),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _reason,
          autofocus: true,
          maxLines: 3,
          decoration: const InputDecoration(
            labelText: 'Alasan penolakan',
            hintText: 'Contoh: barang sedang perawatan di tanggal tersebut',
          ),
          validator: (v) => (v == null || v.trim().isEmpty) ? 'Alasan wajib diisi' : null,
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.error),
          onPressed: () {
            if (_formKey.currentState!.validate()) Navigator.pop(context, _reason.text.trim());
          },
          child: const Text('Tolak'),
        ),
      ],
    );
  }
}
