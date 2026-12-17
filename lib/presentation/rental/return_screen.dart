// lib/presentation/rental/return_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:rentory/core/theme/app_icons.dart';
import '../../core/utils/format_utils.dart';
import '../../data/services/vendor_service.dart';
import '../../data/models/rental.dart';
import '../../data/services/booking_service.dart';
import 'rental_providers.dart';
import '../booking/booking_providers.dart';
import '../shared/photo_view.dart';
import '../shared/product_image.dart';
import '../shared/product_name.dart';

class ReturnScreen extends ConsumerStatefulWidget {
  final String rentalId;
  const ReturnScreen({super.key, required this.rentalId});

  @override
  ConsumerState<ReturnScreen> createState() => _ReturnScreenState();
}

class _ReturnScreenState extends ConsumerState<ReturnScreen> {
  final ImagePicker _picker = ImagePicker();
  XFile? _returnPhoto;
  bool _isLoading = false;
  String? _notes;
  String _condition = 'baik'; // 'baik', 'rusak_ringan', 'rusak_berat'

  @override
  Widget build(BuildContext context) {
    final rentalAsync = ref.watch(rentalDetailProvider(widget.rentalId));

    return Scaffold(
      appBar: AppBar(title: const Text('Pengembalian Barang')),
      body: rentalAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (rental) {
          if (rental == null || !rental.canReturn) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(AppIcons.arrowsClockwise, size: 64, color: Colors.grey.shade400),
                  const SizedBox(height: 16),
                  Text('Sewa tidak bisa dikembalikan', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 8),
                  FilledButton(onPressed: () => context.pop(), child: const Text('Kembali')),
                ],
              ),
            );
          }
          return _buildReturnForm(context, rental);
        },
      ),
    );
  }

  Widget _buildReturnForm(BuildContext context, Rental rental) {
    final theme = Theme.of(context);
    final vendor = VendorService.vendorById(rental.vendorId);
    final isOverdue = rental.isOverdue;
    // Denda per hari mengikuti aturan toko (Profil Toko), bukan angka tetap.
    final tarifDenda = vendor?.tarifDendaPerHari ?? 50000;
    final lateFee = isOverdue ? rental.daysOverdue * tarifDenda : 0;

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
                      ProductThumb(rental.productId),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Sewa #${rental.id}', style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.6))),
                            ProductName(rental.productId, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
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
                  Text('Detail Sewa', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 12),
                  _DetailRow(icon: AppIcons.calendar, label: 'Periode', value: '${formatDate(DateTime.parse(rental.startDate))} - ${formatDate(DateTime.parse(rental.endDate))}'),
                  _DetailRow(icon: AppIcons.checkCircle, label: 'Serah Terima', value: rental.actualStartDate != null ? formatDateTime(DateTime.parse(rental.actualStartDate!)) : 'Belum'),
                  if (isOverdue)
                    Container(
                      padding: const EdgeInsets.all(12),
                      margin: const EdgeInsets.only(top: 12),
                      decoration: BoxDecoration(
                        color: Colors.red.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.red.withValues(alpha: 0.3)),
                      ),
                      child: Row(
                        children: [
                          Icon(AppIcons.warningCircle, color: Colors.red),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'TERLAMBAT ${rental.daysOverdue} HARI • Denda: ${formatCurrency(lateFee)}',
                              style: TextStyle(color: Colors.red.shade700, fontWeight: FontWeight.w600),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Condition Selection
          Text('Kondisi Barang', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'baik', label: Text('Baik'), icon: Icon(AppIcons.checkCircle)),
              ButtonSegment(value: 'rusak_ringan', label: Text('Rusak Ringan'), icon: Icon(AppIcons.warning)),
              ButtonSegment(value: 'rusak_berat', label: Text('Rusak Berat'), icon: Icon(AppIcons.warningCircle)),
            ],
            selected: {_condition},
            onSelectionChanged: (s) => setState(() => _condition = s.first),
          ),
          const SizedBox(height: 24),

          // Photo Upload
          Text('Foto Bukti Pengembalian', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          Text('Ambil foto barang saat dikembalikan', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.6))),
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
              child: _returnPhoto != null
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: PhotoView(_returnPhoto!.path, height: 200),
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
              hintText: 'Catatan kerusakan, kelengkapan, dll.',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
          const SizedBox(height: 24),

          // Price Summary
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Rincian Biaya Akhir', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 16),
                  _DetailRow(icon: AppIcons.currencyCircleDollar, label: 'Total Sewa', value: formatCurrency(rental.totalAmount)),
                  _DetailRow(icon: AppIcons.currencyCircleDollar, label: 'Sudah Dibayar', value: formatCurrency(rental.totalPaid)),
                  if (isOverdue)
                    _DetailRow(icon: AppIcons.warningCircle, label: 'Denda Keterlambatan (${rental.daysOverdue} hari × ${formatCurrency(tarifDenda)})', value: formatCurrency(lateFee), isTotal: true),
                  if (_condition == 'rusak_ringan')
                    _DetailRow(icon: AppIcons.warning, label: 'Biaya Kerusakan Ringan (estimasi)', value: formatCurrency(rental.totalAmount ~/ 10), isTotal: true),
                  if (_condition == 'rusak_berat')
                    _DetailRow(icon: AppIcons.warningCircle, label: 'Biaya Kerusakan Berat (estimasi)', value: formatCurrency(rental.totalAmount ~/ 3), isTotal: true),
                  if (_condition != 'baik')
                    _DetailRow(icon: AppIcons.percent, label: 'Deposit Diambil Sebagian', value: formatCurrency(rental.depositAmount ~/ 2), isTotal: true),
                  const Divider(),
                  _DetailRow(icon: AppIcons.currencyCircleDollar, label: 'Total Tagihan Akhir', value: formatCurrency(
                    rental.totalAmount +
                    lateFee +
                    (_condition == 'rusak_ringan' ? rental.totalAmount ~/ 10 : 0) +
                    (_condition == 'rusak_berat' ? rental.totalAmount ~/ 3 : 0) -
                    (rental.totalPaid) -
                    (_condition != 'baik' ? rental.depositAmount ~/ 2 : 0)
                  ), isTotal: true),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Submit Button
          FilledButton.icon(
            onPressed: _isLoading || _returnPhoto == null ? null : _submitReturn,
            icon: _isLoading
                ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : const Icon(AppIcons.arrowsClockwise),
            label: Text(_isLoading ? 'Menyimpan...' : 'Simpan Pengembalian'),
            style: FilledButton.styleFrom(minimumSize: const Size(double.infinity, 50)),
          ),
        ],
      ),
    );
  }

  Future<void> _pickImage() async {
    final picked = await _picker.pickImage(source: ImageSource.camera, imageQuality: 80);
    if (picked != null) {
      setState(() => _returnPhoto = picked);
    }
  }

  Future<void> _submitReturn() async {
    if (_returnPhoto == null) return;

    final currentRental = ref.read(rentalDetailProvider(widget.rentalId)).value;
    if (currentRental == null) return;

    setState(() => _isLoading = true);

    try {
      await Future.delayed(const Duration(milliseconds: 1000));

      // Simpan foto yang dipilih (path file / blob web), bukan URL palsu.
      final photoUrl = _returnPhoto!.path;
      final isOverdue = currentRental.isOverdue;
      final tarifDenda = VendorService.vendorById(currentRental.vendorId)?.tarifDendaPerHari ?? 50000;
      final lateFee = isOverdue ? currentRental.daysOverdue * tarifDenda : 0;
      int damageFee = 0;
      if (_condition == 'rusak_ringan') damageFee = currentRental.totalAmount ~/ 10;
      if (_condition == 'rusak_berat') damageFee = currentRental.totalAmount ~/ 3;

      await BookingService.updateRentalReturn(
        rentalId: currentRental.id,
        actualEndDate: DateTime.now(),
        returnPhotoUrl: photoUrl,
        lateFee: lateFee,
        damageFee: damageFee,
        notes: _notes ?? currentRental.notes,
      );

    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal: $e')));
      }
      return;
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
    // Navigasi di luar try: kegagalan pop tidak boleh tampil sebagai "Gagal".
    invalidateBookingData(ref);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Pengembalian berhasil disimpan!')),
    );
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/rental/${widget.rentalId}');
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
        children: [
          Icon(icon, size: 20, color: theme.colorScheme.onSurface.withValues(alpha: 0.6)),
          const SizedBox(width: 12),
          Expanded(child: Text(label, style: isTotal ? theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600) : theme.textTheme.bodyMedium)),
          Text(value, style: isTotal ? theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700, color: theme.colorScheme.primary) : theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}