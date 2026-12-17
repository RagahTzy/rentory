// lib/presentation/shared/pdf_export.dart
//
// Bantuan PDF (paket pdf + printing): tema dokumen Rentory, lalu
// bagikan/unduh (web: file diunduh browser) atau cetak.
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

const pdfPrimary = PdfColor.fromInt(0xFF2563EB);
const pdfMuted = PdfColor.fromInt(0xFF64748B);
const pdfLine = PdfColor.fromInt(0xFFE2E8F0);

/// Kop dokumen: nama aplikasi + judul + subjudul.
pw.Widget pdfHeader(String title, String subtitle) => pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text('RENTORY', style: pw.TextStyle(color: pdfPrimary, fontWeight: pw.FontWeight.bold, fontSize: 18)),
            pw.Text('Marketplace Sewa Barang', style: const pw.TextStyle(color: pdfMuted, fontSize: 9)),
          ],
        ),
        pw.SizedBox(height: 12),
        pw.Text(title, style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
        pw.SizedBox(height: 2),
        pw.Text(subtitle, style: const pw.TextStyle(color: pdfMuted, fontSize: 10)),
        pw.SizedBox(height: 8),
        pw.Divider(color: pdfLine),
      ],
    );

/// Baris label–nilai.
pw.Widget pdfRow(String label, String value, {bool bold = false}) => pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 3),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.SizedBox(width: 150, child: pw.Text(label, style: const pw.TextStyle(color: pdfMuted, fontSize: 10))),
          pw.Expanded(
            child: pw.Text(
              value,
              textAlign: pw.TextAlign.right,
              style: pw.TextStyle(fontSize: 10, fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal),
            ),
          ),
        ],
      ),
    );

pw.Widget pdfFooter() => pw.Column(children: [
      pw.Divider(color: pdfLine),
      pw.Text(
        'Dokumen dibuat otomatis oleh aplikasi Rentory | ${DateTime.now().toString().substring(0, 16)}',
        style: const pw.TextStyle(color: pdfMuted, fontSize: 8),
      ),
    ]);

/// Bagikan / unduh PDF. Menampilkan SnackBar bila gagal.
Future<void> sharePdf(BuildContext context, Future<Uint8List> Function() build, String filename) async {
  final messenger = ScaffoldMessenger.of(context);
  try {
    final bytes = await build();
    await Printing.sharePdf(bytes: bytes, filename: filename);
  } catch (e) {
    messenger.showSnackBar(SnackBar(content: Text('Gagal membuat PDF: $e')));
  }
}

/// Buka dialog cetak / simpan PDF.
Future<void> printPdf(BuildContext context, Future<Uint8List> Function() build, String name) async {
  final messenger = ScaffoldMessenger.of(context);
  try {
    final bytes = await build();
    await Printing.layoutPdf(onLayout: (_) async => bytes, name: name, format: PdfPageFormat.a4);
  } catch (e) {
    messenger.showSnackBar(SnackBar(content: Text('Gagal membuka PDF: $e')));
  }
}
