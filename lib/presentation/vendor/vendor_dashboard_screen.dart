// lib/presentation/vendor/vendor_dashboard_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rentory/core/theme/app_icons.dart';
import '../../core/auth/auth_state.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/format_utils.dart';
import '../../data/mock/booking_mock.dart';
import '../../data/models/booking.dart';
import '../../data/models/payment.dart';
import '../../data/models/rental.dart';
import '../../data/models/vendor.dart';
import '../../data/models/product.dart';
import '../../data/providers/booking_providers.dart';
import '../../data/providers/vendor_providers.dart';
import '../../data/services/product_service.dart';
import '../shared/rental_widgets.dart';
import 'booking_actions.dart';

class VendorDashboardScreen extends ConsumerWidget {
  const VendorDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);
    
    final vendorAsync = ref.watch(currentVendorProvider);

    return authState.maybeWhen(
      authenticated: (user, profile) {
        if (vendorAsync.isLoading && !vendorAsync.hasValue) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        final vendor = vendorAsync.value;

        if (vendor == null) {
          return const Scaffold(
            body: Center(child: Text('Toko tidak ditemukan')),
          );
        }
        
        // Dari provider (bukan baca mock langsung) supaya dashboard ikut
        // diperbarui setelah booking dikonfirmasi/ditolak.
        final bookings = ref.watch(vendorBookingsProvider).value ?? const <Booking>[];
        final activeRentals = (ref.watch(vendorRentalsProvider).value ?? const <Rental>[])
            .where((r) => r.status == AppConstants.rentalAktif)
            .toList();
        final pendingBookings = bookings.where((b) => b.status == AppConstants.bookingMenunggu).toList();
        final confirmedBookings = bookings.where((b) => b.status == AppConstants.bookingDikonfirmasi).toList();
        
        final payments = getPaymentsByVendor(vendor.id);
        final pendingPayments = payments.where((p) => p.status == AppConstants.payPending).toList();
        final verifiedPayments = payments.where((p) => p.status == AppConstants.payVerified).toList();
        
        final totalRevenue = verifiedPayments.fold<int>(0, (sum, p) => sum + p.amount);
        final pendingRevenue = pendingPayments.fold<int>(0, (sum, p) => sum + p.amount);

        return Scaffold(
          appBar: AppBar(
            title: const Text('Dashboard Toko'),
            actions: [
              IconButton(
                icon: const Icon(AppIcons.user),
                tooltip: 'Profil',
                onPressed: () => context.push('/profile'),
              ),
              IconButton(
                icon: const Icon(AppIcons.gear),
                tooltip: 'Pengaturan Toko',
                onPressed: () => context.push('/vendor/store-profile'),
              ),
            ],
          ),
          body: RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(currentVendorProvider);
              invalidateBookingData(ref);
              await ref.read(currentVendorProvider.future);
            },
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _StoreHeaderCard(vendor: vendor),
                  const SizedBox(height: 20),
                  _QuickStatsGrid(
                    totalBookings: bookings.length,
                    pendingBookings: pendingBookings.length,
                    activeRentals: activeRentals.length,
                    totalRevenue: totalRevenue,
                    pendingRevenue: pendingRevenue,
                  ),
                  const SizedBox(height: 20),
                  _ActionCardsGrid(vendor: vendor),
                  const SizedBox(height: 20),
                  if (pendingBookings.isNotEmpty) ...[
                    _SectionHeader(
                      title: 'Booking Menunggu Konfirmasi',
                      count: pendingBookings.length,
                      onTap: () => context.push('/vendor/bookings'),
                    ),
                    const SizedBox(height: 12),
                    _PendingBookingsList(
                      bookings: pendingBookings.take(3).toList(),
                      vendor: vendor,
                    ),
                    const SizedBox(height: 20),
                  ],
                  if (activeRentals.isNotEmpty) ...[
                    _SectionHeader(
                      title: 'Sewa Aktif',
                      count: activeRentals.length,
                      onTap: () => context.push('/vendor/rentals'),
                    ),
                    const SizedBox(height: 12),
                    _ActiveRentalsList(
                      rentals: activeRentals.take(3).toList(),
                      vendor: vendor,
                    ),
                    const SizedBox(height: 20),
                  ],
                  if (pendingPayments.isNotEmpty) ...[
                    _SectionHeader(
                      title: 'Pembayaran Menunggu Verifikasi',
                      count: pendingPayments.length,
                      onTap: () => context.push('/vendor/payments'),
                    ),
                    const SizedBox(height: 12),
                    _PendingPaymentsList(
                      payments: pendingPayments.take(3).toList(),
                    ),
                    const SizedBox(height: 20),
                  ],
                  if (bookings.isNotEmpty || activeRentals.isNotEmpty) ...[
                    _SectionHeader(
                      title: 'Aktivitas Terbaru',
                      onTap: () => context.push('/vendor/bookings'),
                    ),
                    const SizedBox(height: 12),
                    _RecentActivityList(
                      bookings: bookings.take(5).toList(),
                      rentals: activeRentals.take(3).toList(),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
      orElse: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
    );
  }
}

class _StoreHeaderCard extends StatelessWidget {
  final Vendor vendor;
  const _StoreHeaderCard({required this.vendor});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isActive = vendor.statusVerifikasi == AppConstants.statusAktif;
    
    return Card(
      margin: EdgeInsets.zero,
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            CircleAvatar(
              radius: 36,
              backgroundColor: theme.colorScheme.primaryContainer,
              backgroundImage: vendor.logo.startsWith('http') ? NetworkImage(vendor.logo) : null,
              child: vendor.logo.startsWith('http')
                  ? null
                  : Icon(AppIcons.storefront, size: 36, color: theme.colorScheme.primary),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          vendor.namaToko,
                          style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: isActive ? Colors.green.withValues(alpha: 0.1) : Colors.orange.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          isActive ? 'AKTIF' : 'MENUNGGU',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: isActive ? Colors.green : Colors.orange,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(AppIcons.star, size: 16, color: Colors.amber),
                      const SizedBox(width: 4),
                      Text('${vendor.ratingRata}', style: const TextStyle(fontWeight: FontWeight.w600)),
                      const SizedBox(width: 4),
                      Text('(${vendor.totalReview} review)', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.6))),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(AppIcons.mapPin, size: 16, color: theme.colorScheme.onSurface.withValues(alpha: 0.6)),
                      const SizedBox(width: 4),
                      Expanded(child: Text('${vendor.alamat}, ${vendor.kota}', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.6)))),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickStatsGrid extends StatelessWidget {
  final int totalBookings;
  final int pendingBookings;
  final int activeRentals;
  final int totalRevenue;
  final int pendingRevenue;
  
  const _QuickStatsGrid({
    required this.totalBookings,
    required this.pendingBookings,
    required this.activeRentals,
    required this.totalRevenue,
    required this.pendingRevenue,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return LayoutBuilder(builder: (context, constraints) {
      final contentWidth = (constraints.maxWidth - 12) / 2 - 32;
      return _EqualHeightGrid(
      columns: 2,
      spacing: 12,
      children: [
        _StatCard(
          icon: AppIcons.calendar,
          label: 'Total Booking',
          value: '$totalBookings',
          color: theme.colorScheme.primary,
        ),
        _StatCard(
          icon: AppIcons.clock,
          label: 'Menunggu Konfirmasi',
          value: '$pendingBookings',
          color: Colors.orange,
        ),
        _StatCard(
          icon: AppIcons.package,
          label: 'Sewa Aktif',
          value: '$activeRentals',
          color: Colors.blue,
        ),
        _StatCard(
          icon: AppIcons.currencyCircleDollar,
          label: 'Total Pendapatan',
          value: formatCurrency(totalRevenue),
          color: Colors.green,
        ),
      ].map((c) => c.withContentWidth(contentWidth)).toList(),
    );
    });
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  final double? contentWidth;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
    this.contentWidth,
  });

  _StatCard withContentWidth(double width) =>
      _StatCard(icon: icon, label: label, value: value, color: color, contentWidth: width);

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
            Builder(builder: (context) {
              final labelStyle = theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.7));
              final avatar = CircleAvatar(
                radius: 16,
                backgroundColor: color.withValues(alpha: 0.1),
                child: Icon(icon, size: 18, color: color),
              );
              final scaler = MediaQuery.textScalerOf(context);
              final longestWord = label.split(' ').map((w) {
                final tp = TextPainter(text: TextSpan(text: w, style: labelStyle), textScaler: scaler, textDirection: TextDirection.ltr)..layout();
                final width = tp.width;
                tp.dispose();
                return width;
              }).reduce((a, b) => a > b ? a : b);
              final stacked = contentWidth != null && longestWord > contentWidth! - 40;
              final text = Text(label, style: labelStyle);
              if (stacked) {
                return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [avatar, const SizedBox(height: 8), text]);
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: text),
                  const SizedBox(width: 8),
                  avatar,
                ],
              );
            }),
            const SizedBox(height: 16),
            const Spacer(),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(value, style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionCardsGrid extends StatelessWidget {
  final Vendor vendor;
  const _ActionCardsGrid({required this.vendor});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isActive = vendor.statusVerifikasi == AppConstants.statusAktif;
    
    final actions = [
      _ActionItem(
        icon: AppIcons.package,
        label: 'Kelola Produk',
        subtitle: 'Tambah, edit, stok',
        color: theme.colorScheme.primary,
        onTap: () => context.push('/vendor/products'),
      ),
      _ActionItem(
        icon: AppIcons.calendar,
        label: 'Kelola Booking',
        subtitle: 'Konfirmasi & tolak',
        color: Colors.orange,
        onTap: () => context.push('/vendor/bookings'),
      ),
      _ActionItem(
        icon: AppIcons.truck,
        label: 'Sewa Aktif',
        subtitle: 'Serahkan & terima kembali',
        color: Colors.blue,
        onTap: () => context.push('/vendor/rentals'),
      ),
      _ActionItem(
        icon: AppIcons.creditCard,
        label: 'Pembayaran',
        subtitle: 'Verifikasi bukti transfer',
        color: Colors.green,
        onTap: () => context.push('/vendor/payments'),
      ),
      _ActionItem(
        icon: AppIcons.storefront,
        label: 'Profil Toko',
        subtitle: 'Edit info, rekening, jam',
        color: Colors.purple,
        onTap: () => context.push('/vendor/store-profile'),
      ),
      _ActionItem(
        icon: AppIcons.chartBar,
        label: 'Laporan',
        subtitle: 'Statistik & ekspor',
        color: Colors.indigo,
        onTap: () => context.push('/vendor/reports'),
      ),
    ];
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Menu Cepat', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            const spacing = 12.0;
            final minCell = MediaQuery.textScalerOf(context).scale(96);
            final fit = ((constraints.maxWidth + spacing) / (minCell + spacing)).floor();
            return _EqualHeightGrid(
              columns: fit.clamp(2, 3),
              spacing: spacing,
              children: actions.map((a) => _ActionCard(action: a, enabled: isActive)).toList(),
            );
          },
        ),
      ],
    );
  }
}

class _ActionItem {
  final IconData icon;
  final String label;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;
  
  _ActionItem({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });
}

class _ActionCard extends StatelessWidget {
  final _ActionItem action;
  final bool enabled;
  
  const _ActionCard({required this.action, required this.enabled, super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Card(
      margin: EdgeInsets.zero,
      color: enabled ? theme.colorScheme.surface : theme.colorScheme.surfaceContainerHighest,
      child: InkWell(
        onTap: enabled ? action.onTap : null,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: action.color.withValues(alpha: enabled ? 0.1 : 0.05),
                child: Icon(action.icon, size: 24, color: enabled ? action.color : theme.colorScheme.onSurface.withValues(alpha: 0.4)),
              ),
              const SizedBox(height: 12),
              Text(
                action.label,
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: enabled ? theme.colorScheme.onSurface : theme.colorScheme.onSurface.withValues(alpha: 0.4),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Text(
                action.subtitle,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: enabled ? theme.colorScheme.onSurface.withValues(alpha: 0.6) : theme.colorScheme.onSurface.withValues(alpha: 0.3),
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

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
    
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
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

class _PendingBookingsList extends StatelessWidget {
  final List<Booking> bookings;
  final Vendor vendor;
  
  const _PendingBookingsList({required this.bookings, required this.vendor});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: bookings.map((booking) => _PendingBookingCard(booking: booking, vendor: vendor)).toList(),
    );
  }
}

class _PendingBookingCard extends ConsumerWidget {
  final Booking booking;
  final Vendor vendor;
  
  const _PendingBookingCard({required this.booking, required this.vendor});

  Future<Product?> _getProduct(WidgetRef ref, String productId) async {
    final catalog = await ref.read(catalogProvider.future);
    try {
      return catalog.byId(productId);
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final startDate = DateTime.parse(booking.startDate);
    final endDate = DateTime.parse(booking.endDate);
    final days = endDate.difference(startDate).inDays;
    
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
                    color: Colors.orange.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text('MENUNGGU', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.orange)),
                ),
                const Spacer(),
                Text('DP: ${formatCurrency(booking.depositAmount)}', style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600, color: theme.colorScheme.primary)),
              ],
            ),
            const SizedBox(height: 12),
            Text('ID: ${booking.id}', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.6))),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(AppIcons.calendar, size: 16, color: theme.colorScheme.onSurface.withValues(alpha: 0.6)),
                const SizedBox(width: 8),
                Expanded(child: Text('${formatDate(startDate)} - ${formatDate(endDate)} ($days hari)', style: theme.textTheme.bodyMedium)),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(AppIcons.package, size: 16, color: theme.colorScheme.onSurface.withValues(alpha: 0.6)),
                const SizedBox(width: 8),
                Expanded(
                  child: FutureBuilder<Product?>(
                    future: _getProduct(ref, booking.productId),
                    builder: (context, snapshot) {
                      if (snapshot.hasData && snapshot.data != null) {
                        final product = snapshot.data!;
                        return Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: product.foto.isNotEmpty
                                  ? Image.network(
                                      product.foto.first,
                                      width: 32,
                                      height: 32,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) => Container(
                                        width: 32,
                                        height: 32,
                                        color: theme.colorScheme.surfaceContainerHighest,
                                        child: Icon(AppIcons.package, size: 16, color: theme.colorScheme.onSurface.withValues(alpha: 0.4)),
                                      ),
                                    )
                                  : Container(
                                      width: 32,
                                      height: 32,
                                      color: theme.colorScheme.surfaceContainerHighest,
                                      child: Icon(AppIcons.package, size: 16, color: theme.colorScheme.onSurface.withValues(alpha: 0.4)),
                                    ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                '${product.nama} x${booking.qty}',
                                style: theme.textTheme.bodyMedium,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        );
                      }
                      return Text('Produk ID: ${booking.productId} x${booking.qty}', style: theme.textTheme.bodyMedium);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(booking.pickupOption == AppConstants.opsiDiantar ? AppIcons.truck : AppIcons.package, size: 16, color: theme.colorScheme.onSurface.withValues(alpha: 0.6)),
                const SizedBox(width: 8),
                Text(booking.pickupOption == AppConstants.opsiDiantar ? 'Diantar' : 'Ambil di Toko', style: theme.textTheme.bodyMedium),
                if (booking.deliveryFee > 0) ...[
                                  const SizedBox(width: 8),
                                  Text('(+ ${formatCurrency(booking.deliveryFee)})', style: theme.textTheme.bodySmall?.copyWith(color: Colors.green)),
                                ],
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
                                    Expanded(child: Text(booking.notes!, style: theme.textTheme.bodySmall)),
                                  ],
                                ),
                              ),
                            ],
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _rejectBooking(context, ref),
                    icon: const Icon(AppIcons.x, size: 18),
                    label: const ButtonLabel('Tolak'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red,
                      side: BorderSide(color: Colors.red),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () => _confirmBooking(context, ref),
                    icon: const Icon(AppIcons.check, size: 18),
                    label: const ButtonLabel('Konfirmasi'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
  
  Future<void> _confirmBooking(BuildContext context, WidgetRef ref) =>
      confirmBookingFlow(context, ref, booking);

  Future<void> _rejectBooking(BuildContext context, WidgetRef ref) =>
      rejectBookingFlow(context, ref, booking);

  Future<Product?> _getProductForBooking(WidgetRef ref, String productId) async {
    final catalog = await ref.read(catalogProvider.future);
    try {
      return catalog.byId(productId);
    } catch (_) {
      return null;
    }
  }
}

class _ActiveRentalsList extends StatelessWidget {
  final List<Rental> rentals;
  final Vendor vendor;
  
  const _ActiveRentalsList({required this.rentals, required this.vendor});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: rentals.map((rental) => _ActiveRentalCard(rental: rental, vendor: vendor)).toList(),
    );
  }
}

class _ActiveRentalCard extends ConsumerWidget {
  final Rental rental;
  final Vendor vendor;
  
  const _ActiveRentalCard({required this.rental, required this.vendor});

  Future<Product?> _getProductForRental(WidgetRef ref, String productId) async {
    final catalog = await ref.read(catalogProvider.future);
    try {
      return catalog.byId(productId);
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final startDate = DateTime.parse(rental.startDate);
    final endDate = DateTime.parse(rental.endDate);
    final isEndingSoon = endDate.difference(DateTime.now()).inDays <= 1;
    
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
                    color: isEndingSoon ? Colors.red.withValues(alpha: 0.1) : Colors.green.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    isEndingSoon ? 'SEGERA KEMBALI' : 'AKTIF',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: isEndingSoon ? Colors.red : Colors.green),
                  ),
                ),
                const Spacer(),
                Text('Total: ${formatCurrency(rental.totalAmount)}', style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
              ],
            ),
            const SizedBox(height: 12),
            Text('ID Sewa: ${rental.id}', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.6))),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(AppIcons.calendar, size: 16, color: theme.colorScheme.onSurface.withValues(alpha: 0.6)),
                const SizedBox(width: 8),
                Expanded(child: Text('${formatDate(startDate)} - ${formatDate(endDate)}', style: theme.textTheme.bodyMedium)),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(AppIcons.package, size: 16, color: theme.colorScheme.onSurface.withValues(alpha: 0.6)),
                const SizedBox(width: 8),
                Expanded(
                  child: FutureBuilder<Product?>(
                    future: _getProductForRental(ref, rental.productId),
                    builder: (context, snapshot) {
                      if (snapshot.hasData && snapshot.data != null) {
                        final product = snapshot.data!;
                        return Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: product.foto.isNotEmpty
                                  ? Image.network(
                                      product.foto.first,
                                      width: 32,
                                      height: 32,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) => Container(
                                        width: 32,
                                        height: 32,
                                        color: theme.colorScheme.surfaceContainerHighest,
                                        child: Icon(AppIcons.package, size: 16, color: theme.colorScheme.onSurface.withValues(alpha: 0.4)),
                                      ),
                                    )
                                  : Container(
                                      width: 32,
                                      height: 32,
                                      color: theme.colorScheme.surfaceContainerHighest,
                                      child: Icon(AppIcons.package, size: 16, color: theme.colorScheme.onSurface.withValues(alpha: 0.4)),
                                    ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                '${product.nama} x${rental.qty}',
                                style: theme.textTheme.bodyMedium,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        );
                      }
                      return Text('Produk ID: ${rental.productId} x${rental.qty}', style: theme.textTheme.bodyMedium);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => context.push('/rental/${rental.id}'),
                    icon: const Icon(AppIcons.eye, size: 18),
                    label: const ButtonLabel('Detail'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: rentalStage(rental) == RentalStage.menungguSerahTerima
                      ? FilledButton.icon(
                          onPressed: () => context.push('/rental/${rental.id}/handover'),
                          icon: const Icon(AppIcons.handshake, size: 18),
                          label: const ButtonLabel('Serah Terima'),
                        )
                      : FilledButton.icon(
                          onPressed: () => context.push('/rental/${rental.id}/return'),
                          icon: const Icon(AppIcons.arrowsClockwise, size: 18),
                          label: const ButtonLabel('Pengembalian'),
                        ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PendingPaymentsList extends StatelessWidget {
  final List<Payment> payments;
  
  const _PendingPaymentsList({required this.payments});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: payments.map((payment) => _PendingPaymentCard(payment: payment)).toList(),
    );
  }
}

class _PendingPaymentCard extends ConsumerWidget {
  final Payment payment;
  
  const _PendingPaymentCard({required this.payment});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isDP = payment.type == AppConstants.paymentDP;
    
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
                    color: Colors.orange.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    isDP ? 'DP' : 'PELUNASAN',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.orange),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text('MENUNGGU', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: theme.colorScheme.onPrimaryContainer)),
                ),
                const Spacer(),
                Text(formatCurrency(payment.amount), style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700, color: theme.colorScheme.primary)),
              ],
            ),
            const SizedBox(height: 12),
            Text('ID: ${payment.id}', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.6))),
            const SizedBox(height: 8),
            Text('Tanggal: ${formatDateTime(DateTime.parse(payment.createdAt))}', style: theme.textTheme.bodySmall),
            if (payment.notes != null && payment.notes!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text('Catatan: ${payment.notes}', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.7))),
            ],
            if (payment.proofUrl != null) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _rejectPayment(context, ref),
                      icon: const Icon(AppIcons.x, size: 18),
                      label: const ButtonLabel('Tolak'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red,
                        side: BorderSide(color: Colors.red),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () => _verifyPayment(context, ref),
                      icon: const Icon(AppIcons.check, size: 18),
                      label: const ButtonLabel('Verifikasi'),
                    ),
                  ),
                ],
              ),
            ] else ...[
              const SizedBox(height: 12),
              Text('Belum ada bukti transfer', style: theme.textTheme.bodySmall?.copyWith(color: Colors.orange)),
            ],
          ],
        ),
      ),
    );
  }
  
  Future<void> _verifyPayment(BuildContext context, WidgetRef ref) async {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Pembayaran ${payment.id} diverifikasi')),
      );
    }
  }
  
  Future<void> _rejectPayment(BuildContext context, WidgetRef ref) async {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Pembayaran ${payment.id} ditolak')),
      );
    }
  }
}

class _RecentActivityList extends StatelessWidget {
  final List<Booking> bookings;
  final List<Rental> rentals;
  
  const _RecentActivityList({required this.bookings, required this.rentals});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Card(
      margin: EdgeInsets.zero,
      child: Column(
        children: [
          ...bookings.take(3).map((b) => ListTile(
            leading: CircleAvatar(
              radius: 20,
              backgroundColor: _getStatusColor(b.status).withValues(alpha: 0.1),
              child: Icon(_getStatusIcon(b.status), size: 20, color: _getStatusColor(b.status)),
            ),
            title: Text('Booking ${b.id}'),
            subtitle: Text('${_getStatusLabel(b.status)} • ${formatDateTime(DateTime.parse(b.createdAt))}'),
            trailing: Text(formatCurrency(b.depositAmount), style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
          )),
          ...rentals.take(3).map((r) => ListTile(
            leading: CircleAvatar(
              radius: 20,
              backgroundColor: Colors.green.withValues(alpha: 0.1),
              child: Icon(AppIcons.package, size: 20, color: Colors.green),
            ),
            title: Text('Sewa ${r.id}'),
            subtitle: Text('Aktif • ${formatDateTime(DateTime.parse(r.createdAt))}'),
            trailing: Text(formatCurrency(r.totalAmount), style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
          )),
        ],
      ),
    );
  }
  
  Color _getStatusColor(String status) {
    switch (status) {
      case 'menunggu': return Colors.orange;
      case 'dikonfirmasi': return Colors.blue;
      case 'ditolak': return Colors.red;
      case 'dibatalkan': return Colors.grey;
      default: return Colors.grey;
    }
  }
  
  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'menunggu': return AppIcons.clock;
      case 'dikonfirmasi': return AppIcons.checkCircle;
      case 'ditolak': return AppIcons.xCircle;
      case 'dibatalkan': return AppIcons.x;
      default: return AppIcons.package;
    }
  }
  
  String _getStatusLabel(String status) {
    switch (status) {
      case 'menunggu': return 'Menunggu';
      case 'dikonfirmasi': return 'Dikonfirmasi';
      case 'ditolak': return 'Ditolak';
      case 'dibatalkan': return 'Dibatalkan';
      default: return status;
    }
  }
}

class ButtonLabel extends StatelessWidget {
  final String text;
  const ButtonLabel(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Text(text, style: const TextStyle(fontWeight: FontWeight.w600));
  }
}