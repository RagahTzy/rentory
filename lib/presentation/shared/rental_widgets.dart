// lib/presentation/shared/rental_widgets.dart
//
// Komponen bersama layar booking & sewa (Kelola Booking, Sewa Aktif toko,
// Sewa Saya penyewa).

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rentory/core/theme/app_icons.dart';

import '../../core/constants/app_constants.dart';
import '../../core/utils/format_utils.dart';
import '../../data/models/booking.dart';
import '../../data/models/rental.dart';
import '../../data/services/product_service.dart';
import 'product_image.dart';

/// Lama sewa (hari), dihitung inklusif — sama dengan rumus harga di Buat Booking.
int rentalDays(String startIso, String endIso) =>
    DateTime.parse(endIso).difference(DateTime.parse(startIso)).inDays + 1;

String dateRange(String startIso, String endIso) =>
    '${formatDate(DateTime.parse(startIso))} – ${formatDate(DateTime.parse(endIso))}';

/// Label + warna status booking.
(String, Color, IconData) bookingStatusStyle(Booking b) => switch (b.status) {
      AppConstants.bookingMenunggu => ('Menunggu Konfirmasi', Colors.orange, AppIcons.clock),
      AppConstants.bookingDikonfirmasi => ('Dikonfirmasi', Colors.blue, AppIcons.checkCircle),
      AppConstants.bookingDitolak => ('Ditolak', Colors.red, AppIcons.x),
      AppConstants.bookingDibatalkan => ('Dibatalkan', Colors.red, AppIcons.x),
      AppConstants.bookingSelesai => ('Selesai', Colors.green, AppIcons.checkCircle),
      _ => (b.status, Colors.grey, AppIcons.info),
    };

/// Tahap sewa: belum diserahkan → sedang disewa (→ terlambat) → selesai.
enum RentalStage { menungguSerahTerima, berjalan, terlambat, selesai, dibatalkan }

RentalStage rentalStage(Rental r, {DateTime? now}) {
  if (r.status == AppConstants.rentalSelesai) return RentalStage.selesai;
  if (r.status == AppConstants.rentalDibatalkan || r.status == AppConstants.rentalSengketa) {
    return RentalStage.dibatalkan;
  }
  if (r.actualStartDate == null) return RentalStage.menungguSerahTerima;
  final end = DateTime.parse(r.endDate);
  return (now ?? DateTime.now()).isAfter(end) ? RentalStage.terlambat : RentalStage.berjalan;
}

(String, Color, IconData) rentalStageStyle(RentalStage s) => switch (s) {
      RentalStage.menungguSerahTerima => ('Menunggu Serah Terima', Colors.orange, AppIcons.handshake),
      RentalStage.berjalan => ('Sedang Disewa', Colors.blue, AppIcons.package),
      RentalStage.terlambat => ('Terlambat Kembali', Colors.red, AppIcons.warning),
      RentalStage.selesai => ('Selesai', Colors.green, AppIcons.checkCircle),
      RentalStage.dibatalkan => ('Dibatalkan', Colors.grey, AppIcons.x),
    };

class StatusChip extends StatelessWidget {
  final (String, Color, IconData) style;
  const StatusChip(this.style, {super.key});

  @override
  Widget build(BuildContext context) {
    final (label, color, icon) = style;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Flexible(
            child: Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: color)),
          ),
        ],
      ),
    );
  }
}

/// Foto + nama produk (dari katalog API) + baris keterangan.
class ProductSummaryRow extends ConsumerWidget {
  final String productId;
  final String subtitle;
  final Widget? trailing;

  const ProductSummaryRow({super.key, required this.productId, required this.subtitle, this.trailing});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final product = ref.watch(catalogProvider).value?.byId(productId);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: SizedBox(
            width: 52,
            height: 52,
            child: ProductImage(url: product?.foto.firstOrNull, iconSize: 22),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                product?.nama ?? 'Produk #$productId',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 2),
              Text(subtitle, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
            ],
          ),
        ),
        if (trailing != null) ...[const SizedBox(width: 8), trailing!],
      ],
    );
  }
}

/// Baris ikon + teks kecil (tanggal, pengambilan, penyewa, ...).
class InfoLine extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color? color;
  const InfoLine(this.icon, this.text, {super.key, this.color});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = color ?? theme.colorScheme.onSurfaceVariant;
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: c),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: theme.textTheme.bodySmall?.copyWith(color: color))),
        ],
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  const EmptyState({super.key, required this.icon, required this.title, required this.message});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 64, color: theme.colorScheme.outline),
            const SizedBox(height: 16),
            Text(title, style: theme.textTheme.titleMedium, textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(message, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant), textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

/// Label tombol satu baris: di tombol sempit (2 tombol sejajar, huruf HP
/// diperbesar) teks MENGECIL sedikit, bukan terpotong per huruf ("Tola|k").
class ButtonLabel extends StatelessWidget {
  final String text;
  const ButtonLabel(this.text, {super.key});

  @override
  Widget build(BuildContext context) =>
      FittedBox(fit: BoxFit.scaleDown, child: Text(text, maxLines: 1, softWrap: false));
}

/// Tab dengan angka jumlah, mis. "Menunggu (2)".
Tab countTab(String label, int count) => Tab(text: count > 0 ? '$label ($count)' : label);

/// Kartu satu transaksi sewa; ketuk → /rental/:id.
/// [forVendor] menampilkan penyewa; tanpa itu menampilkan sisa hari.
class RentalCard extends StatelessWidget {
  final Rental rental;
  final bool forVendor;
  const RentalCard({super.key, required this.rental, this.forVendor = false});

  @override
  Widget build(BuildContext context) {
    final r = rental;
    final theme = Theme.of(context);
    final stage = rentalStage(r);
    final days = rentalDays(r.startDate, r.endDate);

    String? timing;
    Color? timingColor;
    switch (stage) {
      case RentalStage.menungguSerahTerima:
        timing = forVendor ? 'Serahkan barang ke penyewa' : 'Ambil barang mulai ${formatDate(DateTime.parse(r.startDate))}';
      case RentalStage.berjalan:
        final left = DateTime.parse(r.endDate).difference(DateTime.now()).inDays + 1;
        timing = 'Kembali dalam $left hari';
      case RentalStage.terlambat:
        timing = 'Terlambat ${r.daysOverdue} hari';
        timingColor = theme.colorScheme.error;
      case RentalStage.selesai:
        if (r.actualEndDate != null) timing = 'Dikembalikan ${formatDate(DateTime.parse(r.actualEndDate!))}';
      case RentalStage.dibatalkan:
        break;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => GoRouter.of(context).push('/rental/${r.id}'),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  // Expanded+Align (bukan Flexible+Spacer yang membagi ruang 50:50
                  // dan menjepit chip) → chip memakai semua ruang yang tersisa.
                  Expanded(child: Align(alignment: Alignment.centerLeft, child: StatusChip(rentalStageStyle(stage)))),
                  Icon(AppIcons.caretRight, size: 16, color: theme.colorScheme.onSurfaceVariant),
                ],
              ),
              const SizedBox(height: 12),
              ProductSummaryRow(
                productId: r.productId,
                subtitle: '${r.qty} unit • $days hari',
                trailing: Text(
                  formatCurrency(r.subtotal + r.deliveryFee),
                  style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              const SizedBox(height: 6),
              InfoLine(AppIcons.calendar, dateRange(r.startDate, r.endDate)),
              if (forVendor) InfoLine(AppIcons.user, 'Penyewa #${r.userId}'),
              if (timing != null) InfoLine(AppIcons.clock, timing, color: timingColor),
            ],
          ),
        ),
      ),
    );
  }
}

/// Daftar sewa dengan tarik-untuk-muat-ulang dan tampilan kosong.
class RentalList extends StatelessWidget {
  final List<Rental> rentals;
  final bool forVendor;
  final Widget empty;
  final Future<void> Function() onRefresh;
  const RentalList({
    super.key,
    required this.rentals,
    required this.empty,
    required this.onRefresh,
    this.forVendor = false,
  });

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: rentals.isEmpty
          ? ListView(physics: const AlwaysScrollableScrollPhysics(), children: [SizedBox(height: 420, child: empty)])
          : ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              itemCount: rentals.length,
              itemBuilder: (context, i) => RentalCard(rental: rentals[i], forVendor: forVendor),
            ),
    );
  }
}
