// lib/presentation/vendor/vendor_rentals_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rentory/core/theme/app_icons.dart';
import '../../core/auth/auth_state.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/format_utils.dart';
import '../../data/providers/vendor_providers.dart';
import '../../data/models/rental.dart';
import '../rental/rental_providers.dart';
import '../shared/product_name.dart';
import '../shared/product_image.dart';

class VendorRentalsScreen extends ConsumerWidget {
  const VendorRentalsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Transaksi Sewa'),
      ),
      body: _buildBody(authState, ref),
    );
  }

  Widget _buildBody(AuthState authState, WidgetRef ref) {
    return authState.maybeWhen(
      authenticated: (user, profile) {
        // Toko milik user login (Hive dulu, lalu vendor_mock), bukan mock langsung.
        final vendorAsync = ref.watch(currentVendorProvider);
        if (!vendorAsync.hasValue) return const Center(child: CircularProgressIndicator());
        final vendor = vendorAsync.value;
        if (vendor == null) {
          return const Center(child: Text('Toko tidak ditemukan'));
        }

        final rentalsAsync = ref.watch(vendorRentalsProvider(vendor.id));

        return rentalsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Error: $e')),
          data: (allRentals) {
            return DefaultTabController(
              length: 4,
              child: Column(
                children: [
                  TabBar(
                    isScrollable: true,
                    tabs: const [
                      Tab(text: 'Semua'),
                      Tab(text: 'Aktif'),
                      Tab(text: 'Selesai'),
                      Tab(text: 'Dibatalkan/Sengketa'),
                    ],
                  ),
                  Expanded(
                    child: TabBarView(
                      children: [
                        _RentalsList(rentals: allRentals),
                        _RentalsList(rentals: allRentals.where((r) => r.status == AppConstants.rentalAktif).toList()),
                        _RentalsList(rentals: allRentals.where((r) => r.status == AppConstants.rentalSelesai).toList()),
                        _RentalsList(rentals: allRentals.where((r) => r.status == AppConstants.rentalDibatalkan || r.status == AppConstants.rentalSengketa).toList()),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
      orElse: () => const Center(child: CircularProgressIndicator()),
    );
  }

}

class _RentalsList extends StatelessWidget {
  final List<Rental> rentals;

  const _RentalsList({required this.rentals});

  @override
  Widget build(BuildContext context) {
    if (rentals.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(AppIcons.bag, size: 64, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            Text('Tidak ada sewa', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text('Sewa akan muncul di sini', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.grey.shade600)),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: rentals.length,
      itemBuilder: (context, index) {
        final rental = rentals[index];
        return _RentalCard(rental: rental);
      },
    );
  }
}

class _RentalCard extends StatelessWidget {
  final Rental rental;

  const _RentalCard({required this.rental, super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final startDate = DateTime.parse(rental.startDate);
    final endDate = DateTime.parse(rental.endDate);
    final days = endDate.difference(startDate).inDays;

    Color statusColor;
    IconData statusIcon;
    String statusLabel;

    switch (rental.status) {
      case AppConstants.rentalAktif:
        statusColor = Colors.blue;
        statusIcon = AppIcons.clock;
        statusLabel = 'Aktif';
        break;
      case AppConstants.rentalSelesai:
        statusColor = Colors.green;
        statusIcon = AppIcons.checkCircle;
        statusLabel = 'Selesai';
        break;
      case AppConstants.rentalDibatalkan:
        statusColor = Colors.red;
        statusIcon = AppIcons.x;
        statusLabel = 'Dibatalkan';
        break;
      case AppConstants.rentalSengketa:
        statusColor = Colors.orange;
        statusIcon = AppIcons.warningCircle;
        statusLabel = 'Sengketa';
        break;
      default:
        statusColor = Colors.grey;
        statusIcon = AppIcons.info;
        statusLabel = rental.status;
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
                Text('ID: ${rental.id}', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.6))),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                ProductThumb(rental.productId),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ProductName(rental.productId, style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500)),
                      Text('Qty: ${rental.qty} • ${days} hari', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.6))),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(formatCurrency(rental.subtotal), style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                    Text('DP: ${formatCurrency(rental.depositAmount)}', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.primary)),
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
                  Icon(rental.pickupOption == AppConstants.opsiDiantar ? AppIcons.truck : AppIcons.package, size: 16, color: theme.colorScheme.onSurface.withValues(alpha: 0.6)),
                  const SizedBox(width: 8),
                  Text(rental.pickupOption == AppConstants.opsiDiantar ? 'Diantar' : 'Ambil di Toko', style: theme.textTheme.bodyMedium),
                ]),
              ],
            ),
            if (rental.notes != null && rental.notes!.isNotEmpty) ...[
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
                    Expanded(child: Text(rental.notes ?? '', style: theme.textTheme.bodySmall)),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 16),
            if (rental.status == AppConstants.rentalAktif) ...[
              if (rental.canHandover) ...[
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () => context.push('/vendor/rentals/${rental.id}/handover'),
                        icon: const Icon(AppIcons.handshake, size: 18),
                        label: const Text('Serah Terima'),
                      ),
                    ),
                  ],
                ),
              ] else if (rental.canReturn) ...[
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => context.push('/vendor/rentals/${rental.id}'),
                        icon: const Icon(AppIcons.eye, size: 18),
                        label: const Text('Detail'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () => context.push('/vendor/rentals/${rental.id}/return'),
                        icon: const Icon(AppIcons.arrowUUpLeft, size: 18),
                        label: const Text('Terima Kembali'),
                      ),
                    ),
                  ],
                ),
              ],
            ] else ...[
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => context.push('/vendor/rentals/${rental.id}'),
                      icon: const Icon(AppIcons.eye, size: 18),
                      label: const Text('Detail'),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}