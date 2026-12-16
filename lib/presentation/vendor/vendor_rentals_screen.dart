// lib/presentation/vendor/vendor_rentals_screen.dart
//
// Transaksi Sewa toko (route /vendor/rentals): hanya sewa milik toko user
// yang login (filter vendor_id di BookingService).

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rentory/core/theme/app_icons.dart';

import '../../data/models/rental.dart';
import '../../data/providers/booking_providers.dart';
import '../shared/rental_widgets.dart';

class VendorRentalsScreen extends ConsumerWidget {
  const VendorRentalsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rentalsAsync = ref.watch(vendorRentalsProvider);
    final all = rentalsAsync.value ?? const <Rental>[];
    final perluDiserahkan = all.where((r) => rentalStage(r) == RentalStage.menungguSerahTerima).toList();
    final berjalan = all
        .where((r) => const {RentalStage.berjalan, RentalStage.terlambat}.contains(rentalStage(r)))
        .toList();
    final selesai = all
        .where((r) => const {RentalStage.selesai, RentalStage.dibatalkan}.contains(rentalStage(r)))
        .toList();

    Future<void> refresh() async {
      invalidateBookingData(ref);
      await ref.read(vendorRentalsProvider.future);
    }

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Transaksi Sewa'),
          bottom: TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: [
              countTab('Perlu Diserahkan', perluDiserahkan.length),
              countTab('Sedang Disewa', berjalan.length),
              const Tab(text: 'Selesai'),
            ],
          ),
        ),
        body: rentalsAsync.when(
          skipLoadingOnRefresh: true,
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Gagal memuat transaksi: $e')),
          data: (_) => TabBarView(
            children: [
              RentalList(
                rentals: perluDiserahkan,
                forVendor: true,
                onRefresh: refresh,
                empty: const EmptyState(
                  icon: AppIcons.handshake,
                  title: 'Tidak ada yang perlu diserahkan',
                  message: 'Booking yang kamu konfirmasi muncul di sini sampai barangnya diserahkan.',
                ),
              ),
              RentalList(
                rentals: berjalan,
                forVendor: true,
                onRefresh: refresh,
                empty: const EmptyState(
                  icon: AppIcons.package,
                  title: 'Belum ada barang yang disewa',
                  message: 'Sewa yang sudah diserahkan dan belum kembali muncul di sini.',
                ),
              ),
              RentalList(
                rentals: selesai,
                forVendor: true,
                onRefresh: refresh,
                empty: const EmptyState(
                  icon: AppIcons.receipt,
                  title: 'Belum ada riwayat sewa',
                  message: 'Sewa yang sudah dikembalikan akan muncul di sini.',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
