// lib/presentation/payment/receipt_pdf.dart
//
// Struk pembayaran dalam PDF (A5) dari data receiptDataProvider.
import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../core/utils/format_utils.dart';
import '../../data/models/booking.dart';
import '../../data/models/payment.dart';
import '../../data/models/rental.dart';
import '../../data/models/vendor.dart';
import '../shared/pdf_export.dart';

const _typeLabel = {
  'dp': 'DP (Uang Muka)',
  'pelunasan': 'Pelunasan',
  'denda': 'Denda Keterlambatan',
  'deposit_kembali': 'Pengembalian Deposit',
  'biaya_antar': 'Biaya Antar',
};

const _statusLabel = {'pending': 'Menunggu Verifikasi', 'verified': 'Terverifikasi', 'rejected': 'Ditolak'};

Future<Uint8List> buildReceiptPdf(Map<String, dynamic> data, String? productName) async {
  final payment = Payment.fromJson(data['payment'] as Map<String, dynamic>);
  final rental = data['rental'] == null ? null : Rental.fromJson(data['rental'] as Map<String, dynamic>);
  final booking = data['booking'] == null ? null : Booking.fromJson(data['booking'] as Map<String, dynamic>);
  final vendor = data['vendor'] == null ? null : Vendor.fromJson(data['vendor'] as Map<String, dynamic>);
  final created = DateTime.tryParse(payment.createdAt);
  final verified = payment.verifiedAt == null ? null : DateTime.tryParse(payment.verifiedAt!);
  final verifiedOk = payment.status == 'verified';

  final doc = pw.Document(title: 'Struk ${payment.id}');
  doc.addPage(pw.Page(
    pageFormat: PdfPageFormat.a5,
    margin: const pw.EdgeInsets.all(28),
    build: (_) => pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pdfHeader('Struk Pembayaran', 'No. ${payment.id}'),
        pw.Container(
          width: double.infinity,
          padding: const pw.EdgeInsets.all(12),
          decoration: pw.BoxDecoration(
            color: verifiedOk ? const PdfColor.fromInt(0xFFECFDF5) : const PdfColor.fromInt(0xFFFFFBEB),
            borderRadius: pw.BorderRadius.circular(6),
          ),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(_typeLabel[payment.type] ?? payment.type, style: const pw.TextStyle(color: pdfMuted, fontSize: 10)),
              pw.SizedBox(height: 2),
              pw.Text(formatCurrency(payment.amount), style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 2),
              pw.Text(
                _statusLabel[payment.status] ?? payment.status,
                style: pw.TextStyle(
                  fontSize: 10,
                  fontWeight: pw.FontWeight.bold,
                  color: verifiedOk ? const PdfColor.fromInt(0xFF047857) : const PdfColor.fromInt(0xFFB45309),
                ),
              ),
            ],
          ),
        ),
        pw.SizedBox(height: 14),
        if (vendor != null) ...[
          pw.Text('Toko', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 11)),
          pdfRow('Nama toko', vendor.namaToko),
          pdfRow('Alamat', vendor.alamat),
          pdfRow('Rekening tujuan', '${vendor.rekening.bank} ${vendor.rekening.nomorRekening}'),
          pdfRow('Atas nama', vendor.rekening.atasNama),
          pw.SizedBox(height: 10),
        ],
        pw.Text('Transaksi', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 11)),
        if (productName != null) pdfRow('Barang', productName),
        if (booking != null) ...[
          pdfRow('No. booking', booking.id),
          pdfRow(
            'Periode sewa',
            '${formatDate(DateTime.parse(booking.startDate))} - ${formatDate(DateTime.parse(booking.endDate))}',
          ),
          pdfRow('Jumlah', '${booking.qty} unit'),
          pdfRow('Biaya sewa', formatCurrency(booking.subtotal)),
          if (booking.deliveryFee > 0) pdfRow('Biaya antar', formatCurrency(booking.deliveryFee)),
        ],
        if (rental != null) pdfRow('No. sewa', rental.id),
        if (created != null) pdfRow('Tanggal bayar', formatDateTime(created.toLocal())),
        if (verified != null) pdfRow('Diverifikasi', formatDateTime(verified.toLocal())),
        if (payment.notes?.isNotEmpty ?? false) pdfRow('Catatan', payment.notes!),
        pw.Spacer(),
        pw.Text(
          'Pembayaran langsung ke rekening toko. Rentory tidak memungut komisi.',
          style: const pw.TextStyle(color: pdfMuted, fontSize: 8),
        ),
        pdfFooter(),
      ],
    ),
  ));
  return doc.save();
}
