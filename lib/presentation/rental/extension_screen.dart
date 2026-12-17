// lib/presentation/rental/extension_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rentory/core/theme/app_icons.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/format_utils.dart';
import '../../data/services/booking_hive_service.dart';
import '../../data/services/vendor_service.dart';
import '../../data/models/rental.dart';
import '../../data/models/vendor.dart';

final extensionRentalProvider = FutureProvider.family<Rental?, String>((ref, rentalId) async {
  await Future.delayed(const Duration(milliseconds: 200));
  return BookingHiveService.getRental(rentalId);
});

class ExtensionScreen extends ConsumerStatefulWidget {
  final String rentalId;
  const ExtensionScreen({super.key, required this.rentalId});

  @override
  ConsumerState<ExtensionScreen> createState() => _ExtensionScreenState();
}

class _ExtensionScreenState extends ConsumerState<ExtensionScreen> {
  DateTime? _newEndDate;
  bool _isLoading = false;
  String? _notes;

  @override
  Widget build(BuildContext context) {
    final rentalAsync = ref.watch(extensionRentalProvider(widget.rentalId));

    return Scaffold(
      appBar: AppBar(title: const Text('Perpanjangan Sewa')),
      body: rentalAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (rental) {
          if (rental == null || !rental.canExtend) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(AppIcons.plus, size: 64, color: Colors.grey.shade400),
                  const SizedBox(height: 16),
                  Text('Sewa tidak bisa diperpanjang', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 8),
                  FilledButton(onPressed: () => context.pop(), child: const Text('Kembali')),
                ],
              ),
            );
          }
          return _buildExtensionForm(context, rental);
        },
      ),
    );
  }

  Widget _buildExtensionForm(BuildContext context, Rental rental) {
    final theme = Theme.of(context);
    final vendor = VendorService.vendorById(rental.vendorId);
    final currentEndDate = DateTime.parse(rental.endDate);
    final additionalDays = _newEndDate != null ? _newEndDate!.difference(currentEndDate).inDays : 0;
    final dailyRate = rental.subtotal ~/ rental.durationDays ~/ rental.qty;
    final extensionCost = additionalDays * dailyRate * rental.qty;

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
                            Text('Perpanjangan Sewa', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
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
                  Text('Periode Saat Ini', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 12),
                  _DetailRow(icon: AppIcons.calendar, label: 'Mulai', value: formatDate(DateTime.parse(rental.startDate))),
                  _DetailRow(icon: AppIcons.calendar, label: 'Selesai (Saat Ini)', value: formatDate(currentEndDate)),
                  _DetailRow(icon: AppIcons.currencyCircleDollar, label: 'Harga/Hari', value: '${formatCurrency(dailyRate)} × ${rental.qty} unit'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // New End Date
          Text('Tanggal Selesai Baru', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          InkWell(
            onTap: _pickNewEndDate,
            child: InputDecorator(
              decoration: InputDecoration(
                labelText: 'Tanggal Selesai Baru',
                prefixIcon: const Icon(AppIcons.calendar),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                helperText: 'Minimal besok, maksimal 30 hari dari sekarang',
              ),
              child: Text(_newEndDate != null ? formatDate(_newEndDate!) : 'Pilih tanggal'),
            ),
          ),
          const SizedBox(height: 12),
          if (_newEndDate != null) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(AppIcons.clock, color: theme.colorScheme.primary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Tambahan $additionalDays hari', style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
                        Text('Estimasi biaya: ${formatCurrency(extensionCost)}', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.7))),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],
          if (_newEndDate != null && _newEndDate!.isBefore(currentEndDate.add(const Duration(days: 1))))
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.red.withValues(alpha: 0.3)),
              ),
              child: Row(
                children: [
                  Icon(AppIcons.warningCircle, color: Colors.red),
                  const SizedBox(width: 8),
                  Expanded(child: Text('Tanggal harus minimal besok dari tanggal selesai saat ini', style: TextStyle(color: Colors.red.shade700))),
                ],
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
              hintText: 'Alasan perpanjangan, catatan tambahan...',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
          const SizedBox(height: 24),

          // Cost Summary
          if (_newEndDate != null && _newEndDate!.isAfter(currentEndDate))
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Rincian Biaya Perpanjangan', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 16),
                    _DetailRow(icon: AppIcons.calendar, label: 'Tambahan hari', value: '$additionalDays hari'),
                    _DetailRow(icon: AppIcons.currencyCircleDollar, label: 'Harga per hari', value: formatCurrency(dailyRate)),
                    _DetailRow(icon: AppIcons.users, label: 'Jumlah unit', value: '${rental.qty} unit'),
                    const Divider(),
                    _DetailRow(icon: AppIcons.currencyCircleDollar, label: 'Total Biaya Perpanjangan', value: formatCurrency(extensionCost), isTotal: true),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 24),

          // Submit Button
          FilledButton.icon(
            onPressed: _isLoading || _newEndDate == null || _newEndDate!.isBefore(currentEndDate.add(const Duration(days: 1))) ? null : _submitExtension,
            icon: _isLoading
                ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : const Icon(AppIcons.plus),
            label: Text(_isLoading ? 'Mengajukan...' : 'Ajukan Perpanjangan'),
            style: FilledButton.styleFrom(minimumSize: const Size(double.infinity, 50)),
          ),
        ],
      ),
    );
  }

  Future<void> _pickNewEndDate() async {
    final currentEndDate = DateTime.parse(rental.endDate);
    final picked = await showDatePicker(
      context: context,
      initialDate: _newEndDate ?? currentEndDate.add(const Duration(days: 1)),
      firstDate: currentEndDate.add(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );
    if (picked != null) {
      setState(() => _newEndDate = picked);
    }
  }

  Rental get rental {
    final rentalAsync = ref.read(extensionRentalProvider(widget.rentalId));
    return rentalAsync.maybeWhen(
      data: (r) => r!,
      orElse: () => throw Exception('Rental not found'),
    );
  }

  Future<void> _submitExtension() async {
    if (_newEndDate == null || _newEndDate!.isBefore(DateTime.parse(rental.endDate).add(const Duration(days: 1)))) return;

    setState(() => _isLoading = true);

    try {
      await Future.delayed(const Duration(milliseconds: 800));

      final currentRental = ref.read(extensionRentalProvider(widget.rentalId)).value;
      if (currentRental != null) {
        final additionalDays = _newEndDate!.difference(DateTime.parse(currentRental.endDate)).inDays;
        final dailyRate = currentRental.subtotal ~/ currentRental.durationDays ~/ currentRental.qty;
        final extensionCost = additionalDays * dailyRate * currentRental.qty;

        // Update rental via Hive
        final updatedRental = currentRental.copyWith(
          endDate: _newEndDate!.toIso8601String(),
          subtotal: currentRental.subtotal + extensionCost,
          notes: _notes ?? currentRental.notes,
          updatedAt: DateTime.now().toIso8601String(),
        );
        await BookingHiveService.saveRental(updatedRental);

        // Invalidate provider to refresh
        ref.invalidate(extensionRentalProvider(widget.rentalId));
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Perpanjangan diajukan! Menunggu konfirmasi.')),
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
          // Label & nilai sama-sama boleh turun baris: nilai panjang (tanggal, alamat)
          // dulu menjepit label sampai terpotong per huruf / overflow di HP kecil.
          Expanded(child: Text(label, style: isTotal ? theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600) : theme.textTheme.bodyMedium)),
          const SizedBox(width: 12),
          Expanded(child: Text(value, textAlign: TextAlign.end, style: isTotal ? theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700, color: theme.colorScheme.primary) : theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500))),
        ],
      ),
    );
  }
}