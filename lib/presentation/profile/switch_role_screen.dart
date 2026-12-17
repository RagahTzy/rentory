// lib/presentation/profile/switch_role_screen.dart
//
// "Satu akun, dua peran" (DESIGN.md §4): pemilik toko bisa pindah antara
// mode Penyewa (Beranda) dan mode Toko (Dashboard) tanpa ganti akun.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/auth/auth_state.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_icons.dart';
import '../../data/models/vendor.dart';
import '../../data/providers/vendor_providers.dart';

class SwitchRoleScreen extends ConsumerWidget {
  const SwitchRoleScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authStateProvider);
    final vendorAsync = ref.watch(currentVendorProvider);
    final theme = Theme.of(context);

    if (auth is! Authenticated) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final user = auth.user;
    final vendor = vendorAsync.value;

    return Scaffold(
      appBar: AppBar(title: const Text('Ganti Peran')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Pilih mode', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(
            'Satu akun bisa menyewa barang dan sekaligus mengelola toko.',
            style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 20),
          _RoleCard(
            icon: AppIcons.bag,
            color: theme.colorScheme.primary,
            title: 'Mode Penyewa',
            description: 'Cari barang, booking, bayar, dan pantau sewa kamu.',
            actionLabel: 'Masuk Beranda',
            onTap: () => context.go('/home'),
          ),
          const SizedBox(height: 12),
          if (vendorAsync.isLoading)
            const Center(child: Padding(padding: EdgeInsets.all(16), child: CircularProgressIndicator()))
          else
            _storeCard(context, theme, user.role, vendor),
          if (user.role == AppConstants.roleAdmin) ...[
            const SizedBox(height: 12),
            _RoleCard(
              icon: AppIcons.shield,
              color: theme.colorScheme.tertiary,
              title: 'Mode Admin',
              description: 'Verifikasi toko, moderasi, sengketa, dan kategori.',
              actionLabel: 'Buka Panel Admin',
              onTap: () => context.go('/admin/dashboard'),
            ),
          ],
        ],
      ),
    );
  }

  Widget _storeCard(BuildContext context, ThemeData theme, String role, Vendor? vendor) {
    if (vendor == null) {
      return _RoleCard(
        icon: AppIcons.storefront,
        color: theme.colorScheme.secondary,
        title: 'Mode Toko',
        description: role == AppConstants.rolePenyewa
            ? 'Belum punya toko. Daftarkan toko untuk mulai menyewakan barang.'
            : 'Mode toko hanya untuk akun pemilik toko.',
        actionLabel: role == AppConstants.rolePenyewa ? 'Daftar Toko' : null,
        onTap: role == AppConstants.rolePenyewa ? () => context.push('/auth/vendor-register') : null,
      );
    }
    final active = vendor.isActive;
    return _RoleCard(
      icon: AppIcons.storefront,
      color: theme.colorScheme.secondary,
      title: 'Mode Toko — ${vendor.namaToko}',
      description: active
          ? 'Kelola produk, booking masuk, serah terima, dan pembayaran.'
          : 'Toko masih menunggu verifikasi admin.',
      actionLabel: active ? 'Buka Dashboard Toko' : 'Lihat Status',
      onTap: () => context.go(active ? '/vendor/dashboard' : '/vendor/pending'),
    );
  }
}

class _RoleCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String description;
  final String? actionLabel;
  final VoidCallback? onTap;
  const _RoleCard({
    required this.icon,
    required this.color,
    required this.title,
    required this.description,
    this.actionLabel,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(14)),
                child: Icon(icon, color: color, size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 4),
                    Text(description, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                    if (actionLabel != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        actionLabel!,
                        style: theme.textTheme.labelLarge?.copyWith(color: color, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ],
                ),
              ),
              if (onTap != null) Icon(AppIcons.caretRight, color: theme.colorScheme.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}
