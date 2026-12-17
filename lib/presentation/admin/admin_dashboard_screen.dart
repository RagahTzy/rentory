// lib/presentation/admin/admin_dashboard_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rentory/core/theme/app_icons.dart';
import '../../core/auth/auth_state.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/format_utils.dart';
import '../../data/mock/vendor_mock.dart';
import '../../data/models/booking.dart';
import '../../data/models/rental.dart';
import '../../data/models/payment.dart';
import '../../data/models/vendor.dart';
import '../../data/services/rental_hive_service.dart';

class AdminDashboardScreen extends ConsumerWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);
    
    // Mock data for admin stats
    final vendors = getAllVendors();
    final bookings = getAllBookings();
    final rentals = getAllRentals();
    final payments = getAllPayments();

    final totalVendors = vendors.length;
    final activeVendors = vendors.where((v) => v.statusVerifikasi == AppConstants.statusAktif).length;
    final pendingVendors = vendors.where((v) => v.statusVerifikasi == AppConstants.statusMenunggu).length;
    final rejectedVendors = vendors.where((v) => v.statusVerifikasi == AppConstants.statusDitolak).length;

    final totalBookings = bookings.length;
    final pendingBookings = bookings.where((b) => b.status == AppConstants.bookingMenunggu).length;
    final confirmedBookings = bookings.where((b) => b.status == AppConstants.bookingDikonfirmasi).length;
    final cancelledBookings = bookings.where((b) => b.status == AppConstants.bookingDibatalkan).length;

    final activeRentals = rentals.where((r) => r.status == AppConstants.rentalAktif).length;
    final completedRentals = rentals.where((r) => r.status == AppConstants.rentalSelesai).length;

    final totalRevenue = payments.where((p) => p.status == AppConstants.payVerified).fold<int>(0, (sum, p) => sum + p.amount);
    final pendingRevenue = payments.where((p) => p.status == AppConstants.payPending).fold<int>(0, (sum, p) => sum + p.amount);
    final thisMonthRevenue = _calculateThisMonthRevenue(payments);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(AppIcons.user),
            tooltip: 'Profil',
            onPressed: () => context.push('/profile'),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          // Refresh data
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Stats Overview
              Text('Ringkasan Platform', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 16),
              _AdminStatsGrid(
                stats: [
                  _AdminStatItem('Total Pengusaha', '$totalVendors', AppIcons.buildings, Colors.blue),
                  _AdminStatItem('Aktif', '$activeVendors', AppIcons.userCheck, Colors.green),
                  _AdminStatItem('Menunggu Verifikasi', '$pendingVendors', AppIcons.clock, Colors.orange),
                  _AdminStatItem('Ditolak', '$rejectedVendors', AppIcons.x, Colors.red),
                  _AdminStatItem('Total Booking', '$totalBookings', AppIcons.calendar, Theme.of(context).colorScheme.primary),
                  _AdminStatItem('Sewa Aktif', '$activeRentals', AppIcons.package, Colors.blue),
                  _AdminStatItem('Pendapatan Bulan Ini', formatCurrency(thisMonthRevenue), AppIcons.currencyCircleDollar, Colors.green),
                  _AdminStatItem('Total Pendapatan', formatCurrency(totalRevenue), AppIcons.currencyCircleDollar, Colors.green.shade700),
                ],
              ),
              const SizedBox(height: 24),

              // Quick Actions
              Text('Aksi Cepat', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 16),
              _AdminActionGrid(
                actions: [
                  _AdminActionItem('Verifikasi Pengusaha', AppIcons.userCheck, Colors.orange, () => context.push('/admin/vendor-verification')),
                  _AdminActionItem('Moderasi Produk', AppIcons.shield, Colors.blue, () => context.push('/admin/moderation')),
                  _AdminActionItem('Kelola Kategori', AppIcons.tag, Colors.purple, () => context.push('/admin/categories')),
                  _AdminActionItem('Sengketa', AppIcons.warning, Colors.red, () => context.push('/admin/disputes')),
                  _AdminActionItem('Laporan Platform', AppIcons.chartBar, Colors.indigo, () {}),
                  _AdminActionItem('Pengaturan', AppIcons.gear, Colors.grey, () {}),
                ],
              ),
              const SizedBox(height: 24),

              // Recent Activity
              Text('Aktivitas Terbaru', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 16),
              _RecentAdminActivity(
                recentBookings: bookings.take(5).toList(),
                recentPayments: payments.where((p) => p.status == AppConstants.payPending).take(5).toList(),
                recentVendors: vendors.where((v) => v.statusVerifikasi == AppConstants.statusMenunggu).take(3).toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  int _calculateThisMonthRevenue(List<Payment> payments) {
    final now = DateTime.now();
    final thisMonth = payments.where((p) {
      final createdAt = DateTime.parse(p.createdAt);
      return p.status == AppConstants.payVerified && 
             createdAt.month == now.month && 
             createdAt.year == now.year;
    }).fold<int>(0, (sum, p) => sum + p.amount);
    return thisMonth;
  }
}

class _AdminStatItem {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  _AdminStatItem(this.label, this.value, this.icon, this.color);
}

class _AdminStatsGrid extends StatelessWidget {
  final List<_AdminStatItem> stats;
  const _AdminStatsGrid({required this.stats});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return _EqualHeightGrid(
      columns: 2,
      spacing: 12,
      children: stats.map((stat) => _AdminStatCard(stat: stat)).toList(),
    );
  }
}

class _AdminStatCard extends StatelessWidget {
  final _AdminStatItem stat;
  const _AdminStatCard({required this.stat});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(stat.label, style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.7))),
                ),
                const SizedBox(width: 8),
                CircleAvatar(
                  radius: 16,
                  backgroundColor: stat.color.withValues(alpha: 0.1),
                  child: Icon(stat.icon, size: 18, color: stat.color),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Spacer(),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(stat.value, style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700, color: stat.color)),
            ),
          ],
        ),
      ),
    );
  }
}

class _AdminActionItem {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  _AdminActionItem(this.label, this.icon, this.color, this.onTap);
}

class _AdminActionGrid extends StatelessWidget {
  final List<_AdminActionItem> actions;
  const _AdminActionGrid({required this.actions});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        const spacing = 12.0;
        final minCell = MediaQuery.textScalerOf(context).scale(100);
        final fit = ((constraints.maxWidth + spacing) / (minCell + spacing)).floor().clamp(2, 3);
        return _EqualHeightGrid(
          columns: fit,
          spacing: spacing,
          children: actions.map((a) => _AdminActionCard(action: a)).toList(),
        );
      },
    );
  }
}

class _AdminActionCard extends StatelessWidget {
  final _AdminActionItem action;
  const _AdminActionCard({required this.action});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: action.onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: action.color.withValues(alpha: 0.1),
                child: Icon(action.icon, size: 28, color: action.color),
              ),
              const SizedBox(height: 12),
              Text(
                action.label,
                style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RecentAdminActivity extends StatelessWidget {
  final List<Booking> recentBookings;
  final List<Payment> recentPayments;
  final List<Vendor> recentVendors;

  const _RecentAdminActivity({
    required this.recentBookings,
    required this.recentPayments,
    required this.recentVendors,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Build lists first to avoid spread operator parsing issues
    final vendorCards = recentVendors.map((v) => Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          radius: 20,
          backgroundColor: Colors.orange.withValues(alpha: 0.1),
          child: Icon(AppIcons.userCheck, size: 20, color: Colors.orange),
        ),
        title: Text(v.namaToko),
        subtitle: Text('${v.alamat}, ${v.kota} • ${formatDateTime(DateTime.parse(v.createdAt))}'),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextButton.icon(
              onPressed: () {},
              icon: Icon(AppIcons.x, size: 16, color: Colors.red),
              label: Text('Tolak', style: TextStyle(color: Colors.red)),
              style: TextButton.styleFrom(foregroundColor: Colors.red),
            ),
            FilledButton.icon(
              onPressed: () {},
              icon: Icon(AppIcons.check, size: 16),
              label: const Text('Setujui'),
            ),
          ],
        ),
      ),
    )).toList();

    final bookingCards = recentBookings.map((b) => Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          radius: 20,
          backgroundColor: _getStatusColor(b.status).withValues(alpha: 0.1),
          child: Icon(_getStatusIcon(b.status), size: 20, color: _getStatusColor(b.status)),
        ),
        title: Text('Booking ${b.id}'),
        subtitle: Text('${_getStatusLabel(b.status)} • ${formatDateTime(DateTime.parse(b.createdAt))}'),
        trailing: Text(formatCurrency(b.depositAmount), style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
        onTap: () {},
      ),
    )).toList();

    final paymentCards = recentPayments.map((p) => Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          radius: 20,
          backgroundColor: Colors.orange.withValues(alpha: 0.1),
          child: Icon(AppIcons.currencyCircleDollar, size: 20, color: Colors.orange),
        ),
        title: Text('Pembayaran ${p.id}'),
        subtitle: Text('${p.type == AppConstants.paymentDP ? 'DP' : 'Pelunasan'} • ${formatDateTime(DateTime.parse(p.createdAt))}'),
        trailing: Text(formatCurrency(p.amount), style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600, color: theme.colorScheme.primary)),
        onTap: () {},
      ),
    )).toList();

    return Column(
      children: [
        if (recentVendors.isNotEmpty) ...[
          _SectionHeader(title: 'Pengusaha Menunggu Verifikasi', count: recentVendors.length, onTap: () {}),
          const SizedBox(height: 12),
          ...vendorCards,
          const SizedBox(height: 16),
        ],
        if (recentBookings.isNotEmpty) ...[
          _SectionHeader(title: 'Booking Terbaru', count: recentBookings.length, onTap: () {}),
          const SizedBox(height: 12),
          ...bookingCards,
          const SizedBox(height: 16),
        ],
        if (recentPayments.isNotEmpty) ...[
          _SectionHeader(title: 'Pembayaran Menunggu Verifikasi', count: recentPayments.length, onTap: () {}),
          const SizedBox(height: 12),
          ...paymentCards,
        ],
      ],
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case AppConstants.bookingMenunggu: return Colors.orange;
      case AppConstants.bookingDikonfirmasi: return Colors.blue;
      case AppConstants.bookingDibatalkan: return Colors.red;
      default: return Colors.grey;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status) {
      case AppConstants.bookingMenunggu: return AppIcons.clock;
      case AppConstants.bookingDikonfirmasi: return AppIcons.checkCircle;
      case AppConstants.bookingDibatalkan: return AppIcons.x;
      default: return AppIcons.info;
    }
  }

  String _getStatusLabel(String status) {
    switch (status) {
      case AppConstants.bookingMenunggu: return 'Menunggu';
      case AppConstants.bookingDikonfirmasi: return 'Dikonfirmasi';
      case AppConstants.bookingDibatalkan: return 'Dibatalkan';
      default: return status;
    }
  }
}

// Helper: Grid with equal height rows
class _EqualHeightGrid extends StatelessWidget {
  final int columns;
  final double spacing;
  final List<Widget> children;

  const _EqualHeightGrid({required this.columns, required this.spacing, required this.children});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var start = 0; start < children.length; start += columns) ...[
          if (start > 0) SizedBox(height: spacing),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = start; i < start + columns; i++) ...[
                  if (i > start) SizedBox(width: spacing),
                  Expanded(child: i < children.length ? children[i] : const SizedBox.shrink()),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final int? count;
  final VoidCallback? onTap;

  const _SectionHeader({
    required this.title,
    this.count,
    this.onTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Row(
            children: [
              Flexible(
                child: Text(title, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
              ),
              if (count != null) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text('$count', style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onPrimaryContainer, fontWeight: FontWeight.w600)),
                ),
              ],
            ],
          ),
        ),
        if (onTap != null)
          TextButton.icon(
            onPressed: onTap,
            icon: Icon(AppIcons.caretRight, size: 16),
            label: const Text('Lihat Semua'),
          ),
      ],
    );
  }
}

// Helper: Mock data getters (replace with real API calls later)
List<Vendor> getAllVendors() => getAllVendorsMock();
List<Booking> getAllBookings() => getAllBookingsMock();
List<Rental> getAllRentals() => getAllRentalsMock();
List<Payment> getAllPayments() => getAllPaymentsMock();

List<Vendor> getAllVendorsMock() {
  // Return from vendor_mock.dart
  return getAllVendorsFromMock();
}

List<Booking> getAllBookingsMock() {
  // Return from rental_hive_service or booking_mock
  return [];
}

List<Rental> getAllRentalsMock() {
  return [];
}

List<Payment> getAllPaymentsMock() {
  return [];
}

List<Vendor> getAllVendorsFromMock() {
  // Import from vendor_mock.dart
  return [];
}