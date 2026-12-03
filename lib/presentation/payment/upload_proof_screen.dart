// lib/presentation/payment/upload_proof_screen.dart
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:rentory/core/theme/app_icons.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/format_utils.dart';
import '../../data/models/payment.dart';
import '../../data/providers/payment_providers.dart';
import '../../data/services/payment_service.dart';

final uploadProofProvider = FutureProvider.family<Payment, ({String paymentId, String proofUrl})>(
  (ref, params) async => PaymentService.uploadProof(paymentId: params.paymentId, proofUrl: params.proofUrl),
);

class UploadProofScreen extends ConsumerStatefulWidget {
  final String rentalId;
  final String paymentId;
  const UploadProofScreen({super.key, required this.rentalId, required this.paymentId});

  @override
  ConsumerState<UploadProofScreen> createState() => _UploadProofScreenState();
}

class _UploadProofScreenState extends ConsumerState<UploadProofScreen> {
  final ImagePicker _picker = ImagePicker();
  XFile? _proofPhoto;
  bool _isLoading = false;
  String? _notes;

  @override
  Widget build(BuildContext context) {
    final paymentAsync = ref.watch(paymentDetailProvider(widget.paymentId));
    final uploadAsync = ref.watch(uploadProofProvider((
      paymentId: widget.paymentId,
      proofUrl: _proofPhoto?.path ?? '',
    )));

    return Scaffold(
      appBar: AppBar(title: const Text('Upload Bukti Pembayaran')),
      body: paymentAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (payment) {
          if (payment == null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(AppIcons.info, size: 64, color: Colors.grey.shade400),
                  const SizedBox(height: 16),
                  Text('Payment tidak ditemukan', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 8),
                  FilledButton(onPressed: () => context.pop(), child: const Text('Kembali')),
                ],
              ),
            );
          }
          return _buildUploadForm(context, payment, uploadAsync);
        },
      ),
    );
  }

  Widget _buildUploadForm(BuildContext context, Payment payment, AsyncValue<Payment> uploadAsync) {
    final theme = Theme.of(context);
    final isDP = payment.type == AppConstants.paymentDP;
    final isPelunasan = payment.type == AppConstants.paymentPelunasan;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Payment Info Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 24,
                        backgroundColor: theme.colorScheme.primaryContainer,
                        child: Icon(AppIcons.creditCard, color: theme.colorScheme.primary),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isDP ? 'DP Booking' : isPelunasan ? 'Pelunasan' : 'Pembayaran',
                              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                            ),
                            Text('ID: ${payment.id}', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.6))),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: _getStatusColor(payment.status).withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          _getStatusLabel(payment.status),
                          style: TextStyle(color: _getStatusColor(payment.status), fontWeight: FontWeight.w600, fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _DetailRow(icon: AppIcons.currencyCircleDollar, label: 'Jumlah', value: formatCurrency(payment.amount)),
                  _DetailRow(icon: AppIcons.calendar, label: 'Tanggal', value: formatDateTime(DateTime.parse(payment.createdAt))),
                  if (payment.proofUrl != null) ...[
                    const SizedBox(height: 12),
                    _DetailRow(icon: AppIcons.checkCircle, label: 'Bukti Sudah Diupload', value: 'Ya'),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Photo Upload
          Text('Foto Bukti Transfer', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          Text('Upload bukti transfer (screenshot/bukti transfer bank)', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.6))),
          const SizedBox(height: 16),
          GestureDetector(
            onTap: _pickImage,
            child: Container(
              height: 200,
              width: double.infinity,
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: theme.dividerColor, style: BorderStyle.solid, width: 2),
              ),
              child: _proofPhoto != null
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.file(File(_proofPhoto!.path), width: double.infinity, height: 200, fit: BoxFit.cover),
                    )
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(AppIcons.upload, size: 48, color: theme.colorScheme.onSurface.withValues(alpha: 0.4)),
                        const SizedBox(height: 8),
                        Text('Tap untuk ambil foto', style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.6))),
                        const SizedBox(height: 4),
                        Text('Atau pilih dari galeri', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.4))),
                      ],
                    ),
            ),
          ),
          const SizedBox(height: 24),

          // Notes
          Text('Catatan (Opsional)', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          TextField(
            onChanged: (v) => _notes = v,
            maxLines: 3,
            decoration: InputDecoration(
              hintText: 'Catatan tambahan (misal: nomor rekening tujuan, nama pengirim, dll.)',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
          const SizedBox(height: 24),

          // Upload Button / Status
          uploadAsync.when(
            loading: () => FilledButton.icon(
              onPressed: null,
              icon: const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)),
              label: const Text('Mengupload...'),
              style: FilledButton.styleFrom(minimumSize: const Size(double.infinity, 50)),
            ),
            error: (e, _) => Column(
              children: [
                Text('Error: $e', style: TextStyle(color: Theme.of(context).colorScheme.error)),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: _isLoading || _proofPhoto == null ? null : _submitProof,
                  icon: const Icon(AppIcons.upload),
                  label: const Text('Coba Lagi'),
                  style: FilledButton.styleFrom(minimumSize: const Size(double.infinity, 50)),
                ),
              ],
            ),
            data: (result) {
              if (result != null && result.status == 'pending') {
                return Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.green.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.green.withValues(alpha: 0.3)),
                      ),
                      child: Row(
                        children: [
                          Icon(AppIcons.checkCircle, color: Colors.green),
                          const SizedBox(width: 12),
                          Expanded(child: Text('Bukti berhasil diupload! Menunggu verifikasi admin.', style: TextStyle(color: Colors.green.shade700, fontWeight: FontWeight.w500))),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    OutlinedButton.icon(
                      onPressed: () => context.pop(),
                      icon: const Icon(AppIcons.checkCircle),
                      label: const Text('Kembali ke Detail'),
                    ),
                  ],
                );
              }
              return FilledButton.icon(
                onPressed: _isLoading || _proofPhoto == null ? null : _submitProof,
                icon: _isLoading
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Icon(AppIcons.upload),
                label: Text(_isLoading ? 'Mengupload...' : 'Upload Bukti'),
                style: FilledButton.styleFrom(minimumSize: const Size(double.infinity, 50)),
              );
            },
          ),
        ],
      ),
    );
  }

  Future<void> _pickImage() async {
    final picked = await _picker.pickImage(source: ImageSource.camera, imageQuality: 80);
    if (picked != null) {
      setState(() => _proofPhoto = picked);
    }
  }

  Future<void> _submitProof() async {
    if (_proofPhoto == null) return;

    setState(() => _isLoading = true);

    try {
      // Simulate upload to storage
      await Future.delayed(const Duration(milliseconds: 1000));
      final photoUrl = 'https://example.com/proof_${widget.paymentId}_${DateTime.now().millisecondsSinceEpoch}.jpg';
      
      await ref.read(uploadProofProvider((
        paymentId: widget.paymentId,
        proofUrl: photoUrl,
      )).future);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Bukti berhasil diupload! Menunggu verifikasi admin.')),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal: $e')));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'pending':
        return Colors.orange;
      case 'verified':
        return Colors.green;
      case 'rejected':
        return Colors.red;
      default:
        return Theme.of(context).colorScheme.primary;
    }
  }

  String _getStatusLabel(String status) {
    switch (status) {
      case 'pending':
        return 'Menunggu Verifikasi';
      case 'verified':
        return 'Terverifikasi';
      case 'rejected':
        return 'Ditolak';
      default:
        return status;
    }
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailRow({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 20, color: theme.colorScheme.onSurface.withValues(alpha: 0.6)),
          const SizedBox(width: 12),
          Expanded(child: Text(label, style: theme.textTheme.bodyMedium)),
          Text(value, style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}