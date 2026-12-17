import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rentory/core/theme/app_icons.dart';
import '../../core/auth/auth_state.dart';
import '../../core/constants/app_constants.dart';
import '../../data/services/auth_service.dart';
import '../../data/services/vendor_service.dart';

class SwitchRoleScreen extends ConsumerStatefulWidget {
  const SwitchRoleScreen({super.key});

  @override
  ConsumerState<SwitchRoleScreen> createState() => _SwitchRoleScreenState();
}

class _SwitchRoleScreenState extends ConsumerState<SwitchRoleScreen> {
  bool _busy = false;

  Future<void> _switchRole(String targetRole) async {
    setState(() => _busy = true);
    try {
      final auth = ref.read(authStateProvider);
      if (auth is! Authenticated) throw Exception('Harus login dulu');

      final currentUser = auth.user;

      if (targetRole == AppConstants.rolePengusaha && currentUser.role == AppConstants.rolePenyewa) {
        // Cek apakah user sudah punya toko
        final hasVendor = await VendorService.hasVendor(currentUser.id);
        if (!hasVendor) {
          if (mounted) {
            final go = await showDialog<bool>(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text('Belum punya toko'),
                content: const Text('Untuk jadi pengusaha, kamu perlu daftar toko dulu. Lanjut ke pendaftaran toko?'),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
                  FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Daftar Toko')),
                ],
              ),
            );
            if (go == true && mounted) {
              context.go('/auth/vendor-register');
            }
          }
          return;
        }
        // Sudah punya toko, role sudah otomatis pengusaha via authService
        await AuthService.fetchCurrentUser(); // refresh profile
      } else if (targetRole == AppConstants.rolePenyewa && currentUser.role == AppConstants.rolePengusaha) {
        // Ganti ke penyewa - logout & login ulang sebagai penyewa (role customer di Mola)
        await AuthService.logout();
        if (mounted) context.go('/auth/login');
        return;
      }

      if (mounted) {
        ref.invalidate(authStateProvider);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Beralih ke ${targetRole == AppConstants.rolePengusaha ? "Pengusaha" : "Penyewa"}')),
        );
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal: $e')));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authStateProvider);
    final theme = Theme.of(context);

    if (auth is! Authenticated) {
      return Scaffold(
        appBar: AppBar(title: const Text('Ganti Peran')),
        body: const Center(child: Text('Harus login dulu')),
      );
    }

    final user = auth.user;
    final isPengusaha = user.role == AppConstants.rolePengusaha;
    final isPenyewa = user.role == AppConstants.rolePenyewa;

    return Scaffold(
      appBar: AppBar(title: const Text('Ganti Peran')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Current Role Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 40,
                    backgroundColor: theme.colorScheme.primaryContainer,
                    child: Icon(
                      isPengusaha ? AppIcons.storefront : AppIcons.user,
                      size: 40,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text('Peran Saat Ini', style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.6))),
                  const SizedBox(height: 4),
                  Text(
                    isPengusaha ? 'Pengusaha (Mitra)' : 'Penyewa',
                    style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    isPengusaha
                        ? 'Kamu mengelola toko dan transaksi penyewaan.'
                        : 'Kamu mencari dan memesan barang sewaan.',
                    style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.7)),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Switch Options
          Text('Beralih ke Peran Lain', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),

          // Ke Pengusaha
          if (isPenyewa) ...[
            _RoleCard(
              icon: AppIcons.storefront,
              title: 'Jadi Pengusaha (Mitra)',
              subtitle: 'Kelola toko, produk, booking, dan pembayaran',
              color: Colors.green,
              enabled: !_busy,
              onTap: () => _switchRole(AppConstants.rolePengusaha),
            ),
            const SizedBox(height: 12),
          ],

          // Ke Penyewa
          if (isPengusaha) ...[
            _RoleCard(
              icon: AppIcons.user,
              title: 'Jadi Penyewa',
              subtitle: 'Cari & pesan barang sewaan sebagai pelanggan',
              color: Colors.blue,
              enabled: !_busy,
              onTap: () => _switchRole(AppConstants.rolePenyewa),
            ),
            const SizedBox(height: 12),
          ],

          // Info
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Catatan:', style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                Text(
                  '• Peran "Pengusaha" hanya tersedia jika akunmu sudah terdaftar sebagai pemilik toko.\n'
                  '• Jika belum punya toko, tombol akan mengarahkan ke halaman "Daftar Toko".\n'
                  '• Beralih peran tidak menghapus data — hanya mengubah halaman dashboard yang diakses.',
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.7)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final bool enabled;
  final VoidCallback onTap;

  const _RoleCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      color: enabled ? theme.colorScheme.surface : theme.colorScheme.surfaceContainerHighest,
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: color.withValues(alpha: enabled ? 0.1 : 0.05),
                child: Icon(icon, size: 28, color: enabled ? color : theme.colorScheme.onSurface.withValues(alpha: 0.4)),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: enabled ? theme.colorScheme.onSurface : theme.colorScheme.onSurface.withValues(alpha: 0.4),
                    )),
                    const SizedBox(height: 4),
                    Text(subtitle, style: theme.textTheme.bodySmall?.copyWith(
                      color: enabled ? theme.colorScheme.onSurface.withValues(alpha: 0.6) : theme.colorScheme.onSurface.withValues(alpha: 0.3),
                    )),
                  ],
                ),
              ),
              Icon(AppIcons.caretRight, color: enabled ? theme.colorScheme.onSurface.withValues(alpha: 0.4) : theme.colorScheme.onSurface.withValues(alpha: 0.2)),
            ],
          ),
        ),
      ),
    );
  }
}