// lib/presentation/vendor/vendor_report_data.dart
//
// Perhitungan laporan toko (dipisah dari UI supaya bisa dites & dipakai PDF).
import '../../core/constants/app_constants.dart';
import '../../data/models/booking.dart';
import '../../data/models/payment.dart';
import '../../data/models/rental.dart';
import '../../data/models/review.dart';

enum ReportPeriod {
  week('7 Hari', 7),
  month('30 Hari', 30),
  year('12 Bulan', 365);

  final String label;
  final int days;
  const ReportPeriod(this.label, this.days);
}

class ReportBucket {
  final String label;
  final DateTime start;
  final DateTime end; // eksklusif
  int revenue = 0;
  int bookings = 0;
  ReportBucket(this.label, this.start, this.end);
}

class TopProduct {
  final String productId;
  int bookings = 0;
  int revenue = 0;
  TopProduct(this.productId);
}

class VendorReport {
  final ReportPeriod period;
  final DateTime from;
  final DateTime to;
  final List<ReportBucket> buckets;
  final int revenue;
  final int pendingRevenue;
  final int bookingCount;
  final Map<String, int> bookingByStatus;
  final int rentalsFinished;
  final int activeRentals;
  final int lateFees;
  final double avgRating;
  final int reviewCount;
  final List<TopProduct> topProducts;

  const VendorReport({
    required this.period,
    required this.from,
    required this.to,
    required this.buckets,
    required this.revenue,
    required this.pendingRevenue,
    required this.bookingCount,
    required this.bookingByStatus,
    required this.rentalsFinished,
    required this.activeRentals,
    required this.lateFees,
    required this.avgRating,
    required this.reviewCount,
    required this.topProducts,
  });

  int get maxBucketRevenue => buckets.fold(0, (m, b) => b.revenue > m ? b.revenue : m);

  static const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];

  /// Pendapatan = pembayaran terverifikasi (DP, pelunasan, denda, antar),
  /// dikurangi deposit yang dikembalikan; dihitung per tanggal verifikasi.
  static VendorReport build({
    required ReportPeriod period,
    required List<Booking> bookings,
    required List<Payment> payments,
    required List<Rental> rentals,
    required List<Review> reviews,
    DateTime? now,
  }) {
    final today = DateTime((now ?? DateTime.now()).year, (now ?? DateTime.now()).month, (now ?? DateTime.now()).day);
    final buckets = <ReportBucket>[];
    if (period == ReportPeriod.year) {
      for (var i = 11; i >= 0; i--) {
        final start = DateTime(today.year, today.month - i, 1);
        buckets.add(ReportBucket(_months[start.month - 1], start, DateTime(start.year, start.month + 1, 1)));
      }
    } else if (period == ReportPeriod.month) {
      // 30 hari → 5 kelompok @6 hari.
      for (var i = 4; i >= 0; i--) {
        final end = today.add(Duration(days: 1 - i * 6));
        final start = end.subtract(const Duration(days: 6));
        buckets.add(ReportBucket('${start.day}/${start.month}', start, end));
      }
    } else {
      for (var i = 6; i >= 0; i--) {
        final start = today.subtract(Duration(days: i));
        const days = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
        buckets.add(ReportBucket(days[start.weekday - 1], start, start.add(const Duration(days: 1))));
      }
    }
    final from = buckets.first.start;
    final to = buckets.last.end;
    bool inRange(DateTime? d) => d != null && !d.isBefore(from) && d.isBefore(to);
    ReportBucket? bucketOf(DateTime d) {
      for (final b in buckets) {
        if (!d.isBefore(b.start) && d.isBefore(b.end)) return b;
      }
      return null;
    }

    var revenue = 0;
    var pending = 0;
    var lateFees = 0;
    for (final p in payments) {
      final at = DateTime.tryParse(p.verifiedAt ?? p.createdAt)?.toLocal();
      if (!inRange(at)) continue;
      if (p.status == AppConstants.payPending) {
        pending += p.amount;
        continue;
      }
      if (p.status != AppConstants.payVerified) continue;
      final signed = p.type == AppConstants.paymentDepositKembali ? -p.amount : p.amount;
      revenue += signed;
      if (p.type == AppConstants.paymentDenda) lateFees += p.amount;
      bucketOf(at!)?.revenue += signed;
    }

    final statusCount = <String, int>{};
    final top = <String, TopProduct>{};
    var bookingCount = 0;
    for (final b in bookings) {
      final at = DateTime.tryParse(b.createdAt)?.toLocal();
      if (!inRange(at)) continue;
      bookingCount++;
      statusCount[b.status] = (statusCount[b.status] ?? 0) + 1;
      bucketOf(at!)?.bookings += 1;
      if (b.status == AppConstants.bookingDibatalkan || b.status == AppConstants.bookingDitolak) continue;
      final t = top.putIfAbsent(b.productId, () => TopProduct(b.productId));
      t.bookings++;
      t.revenue += b.subtotal;
    }

    final finished = rentals
        .where((r) => r.status == AppConstants.rentalSelesai && inRange(DateTime.tryParse(r.actualEndDate ?? r.updatedAt)?.toLocal()))
        .length;
    final active = rentals.where((r) => r.status == AppConstants.rentalAktif).length;
    final avg = reviews.isEmpty ? 0.0 : reviews.fold<int>(0, (s, r) => s + r.rating) / reviews.length;

    return VendorReport(
      period: period,
      from: from,
      to: to,
      buckets: buckets,
      revenue: revenue,
      pendingRevenue: pending,
      bookingCount: bookingCount,
      bookingByStatus: statusCount,
      rentalsFinished: finished,
      activeRentals: active,
      lateFees: lateFees,
      avgRating: avg,
      reviewCount: reviews.length,
      topProducts: (top.values.toList()..sort((a, b) => b.bookings != a.bookings ? b.bookings - a.bookings : b.revenue - a.revenue))
          .take(5)
          .toList(),
    );
  }
}
