// lib/presentation/vendor/vendor_reports_screen.dart
//
// Laporan toko (DESIGN.md §B.9): pendapatan per periode, grafik, status
// booking, barang paling laku, dan ekspor PDF.
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_icons.dart';
import '../../core/utils/format_utils.dart';
import '../../data/models/vendor.dart';
import '../../data/providers/payment_providers.dart';
import '../../data/services/product_service.dart';
import '../booking/booking_providers.dart';
import '../rental/rental_providers.dart';
import '../shared/pdf_export.dart';
import '../shared/product_image.dart';
import '../shared/product_name.dart';
import '../shared/ui_kit.dart';
import 'vendor_gate.dart';
import 'vendor_report_data.dart';
import 'vendor_reviews_screen.dart';

class VendorReportsScreen extends StatelessWidget {
  const VendorReportsScreen({super.key});

  @override
  Widget build(BuildContext context) => VendorGate(
        title: 'Laporan',
        builder: (context, vendor) => _ReportsBody(vendor: vendor),
      );
}

class _ReportsBody extends ConsumerStatefulWidget {
  final Vendor vendor;
  const _ReportsBody({required this.vendor});

  @override
  ConsumerState<_ReportsBody> createState() => _ReportsBodyState();
}

class _ReportsBodyState extends ConsumerState<_ReportsBody> {
  ReportPeriod _period = ReportPeriod.month;

  static const _statusLabel = {
    AppConstants.bookingMenunggu: 'Menunggu',
    AppConstants.bookingDikonfirmasi: 'Dikonfirmasi',
    AppConstants.bookingDitolak: 'Ditolak',
    AppConstants.bookingDibatalkan: 'Dibatalkan',
    AppConstants.bookingSelesai: 'Selesai',
  };

  Color _statusColor(String status, ColorScheme scheme) => switch (status) {
        AppConstants.bookingMenunggu => Colors.orange,
        AppConstants.bookingDikonfirmasi => scheme.primary,
        AppConstants.bookingSelesai => Colors.green,
        _ => scheme.error,
      };

  Future<Uint8List> _buildPdf(VendorReport r) async {
    final catalog = ref.read(catalogProvider).value;
    String name(String id) => catalog?.byId(id)?.nama ?? 'Produk #$id';
    final doc = pw.Document(title: 'Laporan ${widget.vendor.namaToko}');
    doc.addPage(pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(32),
      build: (_) => [
        pdfHeader(
          'Laporan Toko - ${widget.vendor.namaToko}',
          'Periode ${_period.label}: ${formatDate(r.from)} s.d. ${formatDate(r.to.subtract(const Duration(days: 1)))}',
        ),
        pdfRow('Pendapatan terverifikasi', formatCurrency(r.revenue), bold: true),
        pdfRow('Menunggu verifikasi', formatCurrency(r.pendingRevenue)),
        pdfRow('Denda keterlambatan', formatCurrency(r.lateFees)),
        pdfRow('Booking masuk', '${r.bookingCount}'),
        pdfRow('Sewa selesai', '${r.rentalsFinished}'),
        pdfRow('Sewa aktif saat ini', '${r.activeRentals}'),
        pdfRow('Rating rata-rata', r.reviewCount == 0 ? '-' : '${r.avgRating.toStringAsFixed(1)} dari ${r.reviewCount} ulasan'),
        pw.SizedBox(height: 16),
        pw.Text('Pendapatan per periode', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 12)),
        pw.SizedBox(height: 6),
        pw.TableHelper.fromTextArray(
          headers: ['Periode', 'Booking', 'Pendapatan'],
          data: [for (final b in r.buckets) [b.label, '${b.bookings}', formatCurrency(b.revenue)]],
          headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10, color: PdfColors.white),
          headerDecoration: const pw.BoxDecoration(color: pdfPrimary),
          cellStyle: const pw.TextStyle(fontSize: 10),
          cellAlignments: {1: pw.Alignment.centerRight, 2: pw.Alignment.centerRight},
        ),
        pw.SizedBox(height: 16),
        pw.Text('Barang paling laku', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 12)),
        pw.SizedBox(height: 6),
        if (r.topProducts.isEmpty)
          pw.Text('Belum ada booking pada periode ini.', style: const pw.TextStyle(color: pdfMuted, fontSize: 10))
        else
          pw.TableHelper.fromTextArray(
            headers: ['#', 'Barang', 'Booking', 'Nilai sewa'],
            data: [
              for (var i = 0; i < r.topProducts.length; i++)
                ['${i + 1}', name(r.topProducts[i].productId), '${r.topProducts[i].bookings}', formatCurrency(r.topProducts[i].revenue)],
            ],
            headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10, color: PdfColors.white),
            headerDecoration: const pw.BoxDecoration(color: pdfPrimary),
            cellStyle: const pw.TextStyle(fontSize: 10),
            cellAlignments: {2: pw.Alignment.centerRight, 3: pw.Alignment.centerRight},
          ),
        pw.SizedBox(height: 24),
        pdfFooter(),
      ],
    ));
    return doc.save();
  }

  @override
  Widget build(BuildContext context) {
    final id = widget.vendor.id;
    final bookings = ref.watch(vendorBookingsProvider(id));
    final payments = ref.watch(vendorPaymentsProvider(id));
    final rentals = ref.watch(vendorRentalsProvider(id));
    final reviews = ref.watch(vendorReviewsProvider(id));
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    final all = [bookings, payments, rentals, reviews];
    final error = all.where((a) => a.hasError).map((a) => a.error).firstOrNull;
    final ready = all.every((a) => a.hasValue);
    final report = ready
        ? VendorReport.build(
            period: _period,
            bookings: bookings.value!,
            payments: payments.value!,
            rentals: rentals.value!,
            reviews: reviews.value!,
          )
        : null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Laporan'),
        actions: [
          if (report != null)
            IconButton(
              tooltip: 'Ekspor PDF',
              icon: const Icon(AppIcons.filePdf),
              onPressed: () => sharePdf(
                context,
                () => _buildPdf(report),
                'laporan-${widget.vendor.id}-${_period.name}.pdf',
              ),
            ),
        ],
      ),
      body: error != null
          ? Center(child: Text('Gagal memuat laporan: $error'))
          : report == null
              ? const Center(child: CircularProgressIndicator())
              : RefreshIndicator(
                  onRefresh: () async {
                    invalidateBookingData(ref);
                    ref.invalidate(vendorReviewsProvider(id));
                  },
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      SegmentedButton<ReportPeriod>(
                        showSelectedIcon: false,
                        segments: [
                          for (final p in ReportPeriod.values) ButtonSegment(value: p, label: Text(p.label)),
                        ],
                        selected: {_period},
                        onSelectionChanged: (s) => setState(() => _period = s.first),
                      ),
                      const SizedBox(height: 16),
                      _RevenueCard(report: report),
                      const SizedBox(height: 12),
                      TwoColumn(children: [
                        StatTile(icon: AppIcons.calendar, label: 'Booking masuk', value: '${report.bookingCount}', color: Colors.orange),
                        StatTile(icon: AppIcons.checkCircle, label: 'Sewa selesai', value: '${report.rentalsFinished}', color: Colors.green),
                        StatTile(icon: AppIcons.truck, label: 'Sewa aktif', value: '${report.activeRentals}', color: scheme.primary),
                        StatTile(
                          icon: AppIcons.star,
                          label: report.reviewCount == 0 ? 'Belum ada ulasan' : '${report.reviewCount} ulasan',
                          value: report.reviewCount == 0 ? '-' : report.avgRating.toStringAsFixed(1),
                          color: Colors.amber.shade800,
                        ),
                      ]),
                      const SizedBox(height: 20),
                      const SectionTitle('Status booking'),
                      Card(
                        margin: EdgeInsets.zero,
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: report.bookingCount == 0
                              ? Text('Belum ada booking pada periode ini.', style: TextStyle(color: scheme.onSurfaceVariant))
                              : Column(
                                  children: [
                                    for (final e in report.bookingByStatus.entries)
                                      Padding(
                                        padding: const EdgeInsets.symmetric(vertical: 5),
                                        child: Row(
                                          children: [
                                            SizedBox(width: 96, child: Text(_statusLabel[e.key] ?? e.key, style: theme.textTheme.bodySmall)),
                                            Expanded(
                                              child: ClipRRect(
                                                borderRadius: BorderRadius.circular(4),
                                                child: LinearProgressIndicator(
                                                  value: e.value / report.bookingCount,
                                                  minHeight: 10,
                                                  color: _statusColor(e.key, scheme),
                                                  backgroundColor: scheme.surfaceContainerHighest,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            SizedBox(width: 24, child: Text('${e.value}', textAlign: TextAlign.end, style: theme.textTheme.labelMedium)),
                                          ],
                                        ),
                                      ),
                                  ],
                                ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      const SectionTitle('Barang paling laku'),
                      if (report.topProducts.isEmpty)
                        Text('Belum ada booking pada periode ini.', style: TextStyle(color: scheme.onSurfaceVariant))
                      else
                        Card(
                          margin: EdgeInsets.zero,
                          child: Column(
                            children: [
                              for (var i = 0; i < report.topProducts.length; i++)
                                ListTile(
                                  leading: Stack(
                                    clipBehavior: Clip.none,
                                    children: [
                                      ProductThumb(report.topProducts[i].productId, size: 44),
                                      Positioned(
                                        left: -6,
                                        top: -6,
                                        child: CircleAvatar(
                                          radius: 10,
                                          backgroundColor: i == 0 ? Colors.amber : scheme.primary,
                                          child: Text('${i + 1}', style: const TextStyle(fontSize: 11, color: Colors.white, fontWeight: FontWeight.bold)),
                                        ),
                                      ),
                                    ],
                                  ),
                                  title: ProductName(report.topProducts[i].productId, style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500)),
                                  subtitle: Text('${report.topProducts[i].bookings} booking • ${formatCurrency(report.topProducts[i].revenue)}'),
                                ),
                            ],
                          ),
                        ),
                      const SizedBox(height: 20),
                      OutlinedButton.icon(
                        onPressed: () => printPdf(context, () => _buildPdf(report), 'Laporan ${widget.vendor.namaToko}'),
                        icon: const Icon(AppIcons.printer, size: 18),
                        label: const Text('Cetak / Simpan PDF'),
                      ),
                    ],
                  ),
                ),
    );
  }
}

class _RevenueCard extends StatelessWidget {
  final VendorReport report;
  const _RevenueCard({required this.report});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final max = report.maxBucketRevenue;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(AppIcons.trendUp, size: 18, color: scheme.primary),
                const SizedBox(width: 6),
                Expanded(child: Text('Pendapatan terverifikasi', style: theme.textTheme.labelLarge)),
              ],
            ),
            const SizedBox(height: 6),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                formatCurrency(report.revenue),
                style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold, color: scheme.primary),
              ),
            ),
            if (report.pendingRevenue > 0)
              Text(
                '+ ${formatCurrency(report.pendingRevenue)} menunggu verifikasi',
                style: theme.textTheme.bodySmall?.copyWith(color: Colors.orange.shade800),
              ),
            const SizedBox(height: 16),
            SizedBox(
              height: 150,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (final b in report.buckets)
                    Expanded(
                      child: Tooltip(
                        message: '${b.label}: ${formatCurrency(b.revenue)} • ${b.bookings} booking',
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 3),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              if (b.revenue > 0)
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(formatCurrencyShort(b.revenue), style: theme.textTheme.labelSmall),
                                ),
                              const SizedBox(height: 2),
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 300),
                                height: max == 0 ? 4 : 4 + 96 * (b.revenue.clamp(0, max) / max),
                                decoration: BoxDecoration(
                                  color: b.revenue > 0 ? scheme.primary : scheme.surfaceContainerHighest,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                              ),
                              const SizedBox(height: 4),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(b.label, style: theme.textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant)),
                              ),
                            ],
                          ),
                        ),
                      ),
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
