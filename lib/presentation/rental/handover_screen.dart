// lib/presentation/rental/handover_screen.dart
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:rentory/core/theme/app_icons.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/format_utils.dart';
import '../../data/mock/booking_mock.dart';
import '../../data/providers/booking_providers.dart';
import '../../data/services/vendor_service.dart';
import '../../data/models/rental.dart';
import '../../data/models/vendor.dart';

final handoverRentalProvider = FutureProvider.family<Rental?, String>((ref, rentalId) async {
  await Future.delayed(const Duration(milliseconds: 200));
  return getRentalById(rentalId);
});

class HandoverScreen extends ConsumerStatefulWidget {
  final String rentalId;
  const HandoverScreen({super.key, required this.rentalId});

  @override
  ConsumerState<HandoverScreen> createState() => _HandoverScreenState();
}

class _HandoverScreenState extends ConsumerState<HandoverScreen> {
  final ImagePicker _picker = ImagePicker();
  XFile? _handoverPhoto;
  bool _isLoading = false;
  String? _notes;

  @override
  Widget build(BuildContext context) {
    final rentalAsync = ref.watch(handoverRentalProvider(widget.rentalId));

    return Scaffold(
      appBar: AppBar(title: const Text('Serah Terima Barang')),
      body: rentalAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (rental) {
          if (rental == null || !rental.canHandover) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(AppIcons.handshake, size: 64, color: Colors.grey.shade400),
                  const SizedBox(height: 16),
                  Text('Sewa tidak bisa diserahterimakan', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 8),
                  FilledButton(onPressed: () => context.pop(), child: const Text('Kembali')),
                ],
              ),
            );
          }
          return _buildHandoverForm(context, rental);
        },
      ),
    );
  }

  Widget _buildHandoverForm(BuildContext context, Rental rental) {
    final theme = Theme.of(context);
    final vendor = VendorService.vendorById(rental.vendorId);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Rental Info Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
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
                            Text('Sewa #${rental.id}', style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.6))),
                            Text('Barang Disewakan', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (vendor != null) ...[
                    Row(
                      children: [
                        Icon(AppIcons.storefront, size: 16, color: theme.colorScheme.primary),
                        const SizedBox(width: 8),
                        Text(vendor.namaToko, style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(AppIcons.mapPin, size: 16, color: theme.colorScheme.onSurface.withValues(alpha: 0.6)),
                        const SizedBox(width: 8),
                        Expanded(child: Text('${vendor.alamat}, ${vendor.kota}', style: theme.textTheme.bodySmall)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(AppIcons.phone, size: 16, color: theme.colorScheme.onSurface.withValues(alpha: 0.6)),
                        const SizedBox(width: 8),
                        Text(vendor.kontak, style: theme.textTheme.bodySmall),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const Divider(),
                    const SizedBox(height: 16),
                  ],
                  Text('Detail Pengambilan', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 12),
                  _DetailRow(icon: AppIcons.calendar, label: 'Tanggal Mulai', value: formatDate(DateTime.parse(rental.startDate))),
                  _DetailRow(icon: AppIcons.calendar, label: 'Tanggal Selesai', value: formatDate(DateTime.parse(rental.endDate))),
                  _DetailRow(icon: AppIcons.mapPin, label: 'Opsi', value: rental.pickupOption == AppConstants.opsiAmbilDiToko ? 'Ambil di Toko' : 'Diantar ke Alamat'),
                  if (rental.deliveryAddress != null)
                    _DetailRow(icon: AppIcons.mapPin, label: 'Alamat Kirim', value: rental.deliveryAddress!),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Photo Upload
          Text('Foto Bukti Serah Terima', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          Text('Ambil foto barang saat diserahterimakan ke penyewa', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.6))),
          const SizedBox(height: 16),
          GestureDetector(
            onTap: _pickImage,
            child: Container(
              height: 200,
              width: double.infinity,
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: theme.dividerColor, style: BorderStyle.solid, width: 2),
              ),
              child: _handoverPhoto != null
                                ? ClipRRect(
                                    borderRadius: BorderRadius.circular(10),
                                    child: Image.file(File(_handoverPhoto!.path), width: double.infinity, height: 200, fit: BoxFit.cover),
                                  )
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(AppIcons.image, size: 48, color: theme.colorScheme.onSurface.withValues(alpha: 0.4)),
                        const SizedBox(height: 8),
                        Text('Tap untuk ambil foto', style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.6))),
                        const SizedBox(height: 4),
                        Text('Atau pilih dari galeri', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.4))),
                      ],
                    ),
            ),
          ),
          const SizedBox(height: 24),

          // Notes
          Text('Catatan (Opsional)', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          TextField(
            onChanged: (v) => _notes = v,
            maxLines: 3,
            decoration: InputDecoration(
              hintText: 'Catatan kondisi barang, kelengkapan aksesoris, dll.',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
          const SizedBox(height: 24),

          // Submit Button
          FilledButton.icon(
            onPressed: _isLoading || _handoverPhoto == null ? null : _submitHandover,
            icon: _isLoading
                ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : const Icon(AppIcons.handshake),
            label: Text(_isLoading ? 'Menyimpan...' : 'Simpan Serah Terima'),
            style: FilledButton.styleFrom(minimumSize: const Size(double.infinity, 50)),
          ),
        ],
      ),
    );
  }

  Future<void> _pickImage() async {
    final picked = await _picker.pickImage(source: ImageSource.camera, imageQuality: 80);
    if (picked != null) {
      setState(() => _handoverPhoto = picked);
    }
  }

  Future<void> _submitHandover() async {
    if (_handoverPhoto == null) return;

    setState(() => _isLoading = true);

    try {
      // Simulate upload
      await Future.delayed(const Duration(milliseconds: 1000));

      // Update rental with handover info
      final rental = ref.read(handoverRentalProvider(widget.rentalId)).value;
      if (rental != null) {
        // In real app, upload photo to storage and get URL
        final photoUrl = 'https://example.com/handover_${rental.id}_${DateTime.now().millisecondsSinceEpoch}.jpg';
        
        final index = mockRentals.indexWhere((r) => r.id == rental.id);
        if (index != -1) {
          mockRentals[index] = rental.copyWith(
            actualStartDate: DateTime.now().toIso8601String(),
            handoverPhotoUrl: photoUrl,
            notes: _notes ?? rental.notes,
            updatedAt: DateTime.now().toIso8601String(),
          );
        }
      }

      invalidateBookingData(ref);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Serah terima berhasil disimpan!')),
      );
      context.pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal: $e')));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailRow({required this.icon, required this.label, required this.value});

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
          // Label & nilai sama-sama boleh turun baris: nilai panjang (tanggal, alamat)
          // dulu menjepit label sampai terpotong per huruf / overflow di HP kecil.
          Expanded(child: Text(label, style: theme.textTheme.bodyMedium)),
          const SizedBox(width: 12),
          Expanded(child: Text(value, textAlign: TextAlign.end, style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500))),
        ],
      ),
    );
  }
}