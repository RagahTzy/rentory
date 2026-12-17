// lib/presentation/vendor/vendor_pending_screen.dart
//
// Toko belum aktif: menunggu verifikasi admin, atau ditolak (dengan alasan).
// "Cek Status" memuat ulang profil → jika sudah disetujui, guard router
// langsung membawa ke Dashboard Toko (dulu harus logout–login).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/auth/auth_state.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_icons.dart';
import '../../data/providers/vendor_providers.dart';

class VendorPendingScreen extends ConsumerStatefulWidget {
  const VendorPendingScreen({super.key});

  @override
  ConsumerState<VendorPendingScreen> createState() => _VendorPendingScreenState();
}

class _VendorPendingScreenState extends ConsumerState<VendorPendingScreen> {
  bool _checking = false;

  Future<void> _checkStatus() async {
    setState(() => _checking = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      ref.invalidate(currentVendorProvider);
      await ref.read(authStateProvider.notifier).refreshProfile();
      final auth = ref.read(authStateProvider);
      if (auth is Authenticated && auth.user.status != AppConstants.statusAktif) {
        messenger.showSnackBar(const SnackBar(content: Text('Toko belum disetujui admin')));
      }
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Gagal memeriksa status: $e')));
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final vendor = ref.watch(currentVendorProvider).value;
    final rejected = vendor?.statusVerifikasi == AppConstants.statusDitolak;
    final accent = rejected ? theme.colorScheme.error : Colors.orange;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Verifikasi Toko'),
        actions: [
          IconButton(
            icon: const Icon(AppIcons.user),
            tooltip: 'Profil',
            onPressed: () => context.push('/profile'),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(color: accent.withValues(alpha: 0.1), shape: BoxShape.circle),
                child: Icon(rejected ? AppIcons.warningCircle : AppIcons.clock, size: 56, color: accent),
              ),
              const SizedBox(height: 20),
              Text(
                rejected ? 'Pendaftaran Ditolak' : 'Menunggu Verifikasi',
                style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
                textAlign: TextAlign.center,
              ),
              if (vendor != null) ...[
                const SizedBox(height: 4),
                Text(vendor.namaToko, style: theme.textTheme.titleMedium?.copyWith(color: theme.colorScheme.primary)),
              ],
              const SizedBox(height: 12),
              Text(
                rejected
                    ? 'Admin menolak pengajuan tokomu. Perbaiki data sesuai alasan di bawah, lalu hubungi admin.'
                    : 'Pengajuan toko sedang ditinjau admin. Proses biasanya 1–2 hari kerja.',
                style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                textAlign: TextAlign.center,
              ),
              if (rejected && (vendor?.alasanTolak?.isNotEmpty ?? false)) ...[
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.errorContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'Alasan: ${vendor!.alasanTolak}',
                    style: TextStyle(color: theme.colorScheme.onErrorContainer),
                  ),
                ),
              ],
              if (!rejected) ...[
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      _step(theme, 'Pengajuan diterima', true, 'Data toko & rekening sudah tersimpan'),
                      _step(theme, 'Verifikasi admin', false, 'Admin mengecek data toko'),
                      _step(theme, 'Aktif & siap menyewakan', false, 'Barang toko tampil di katalog'),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _checking ? null : _checkStatus,
                  icon: _checking
                      ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Icon(AppIcons.arrowsClockwise, size: 18),
                  label: const Text('Cek Status'),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => context.go('/home'),
                  icon: const Icon(AppIcons.bag, size: 18),
                  label: const Text('Jelajahi sebagai Penyewa'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _step(ThemeData theme, String title, bool done, String desc) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Container(
            width: 26,
            height: 26,
            decoration: BoxDecoration(
              color: done ? Colors.green : theme.colorScheme.outlineVariant,
              shape: BoxShape.circle,
            ),
            child: done ? const Icon(AppIcons.check, size: 15, color: Colors.white) : null,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
                Text(desc, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
