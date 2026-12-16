// lib/presentation/rental/my_rentals_screen.dart
//
// Sewa Saya (route /my-rentals): sewa milik penyewa yang login. Sewa dibuat
// otomatis saat toko mengonfirmasi booking.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rentory/core/theme/app_icons.dart';

import '../../data/models/rental.dart';
import '../../data/providers/booking_providers.dart';
import '../shared/rental_widgets.dart';

class MyRentalsScreen extends ConsumerWidget {
  const MyRentalsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rentalsAsync = ref.watch(myRentalsProvider);
    final all = rentalsAsync.value ?? const <Rental>[];
    bool done(Rental r) {
      final s = rentalStage(r);
      return s == RentalStage.selesai || s == RentalStage.dibatalkan;
    }

    final aktif = all.where((r) => !done(r)).toList();
    final selesai = all.where(done).toList();

    Future<void> refresh() async {
      invalidateBookingData(ref);
      await ref.read(myRentalsProvider.future);
    }

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Sewa Saya'),
          bottom: TabBar(tabs: [countTab('Aktif', aktif.length), const Tab(text: 'Selesai')]),
        ),
        body: rentalsAsync.when(
          skipLoadingOnRefresh: true,
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Gagal memuat sewa: $e')),
          data: (_) => TabBarView(
            children: [
              RentalList(
                rentals: aktif,
                onRefresh: refresh,
                empty: const EmptyState(
                  icon: AppIcons.bag,
                  title: 'Belum ada sewa aktif',
                  message: 'Booking yang sudah dikonfirmasi toko akan muncul di sini.',
                ),
              ),
              RentalList(
                rentals: selesai,
                onRefresh: refresh,
                empty: const EmptyState(
                  icon: AppIcons.receipt,
                  title: 'Belum ada sewa selesai',
                  message: 'Riwayat sewa yang sudah dikembalikan akan muncul di sini.',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
