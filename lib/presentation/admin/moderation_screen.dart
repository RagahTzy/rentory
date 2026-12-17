// lib/presentation/admin/moderation_screen.dart
//
// Moderasi admin (DESIGN.md §C.2): turunkan barang, hapus ulasan bermasalah,
// blokir user. Disimpan di Hive (PlatformService); barang diturunkan hilang
// dari katalog & tidak bisa dibooking, user diblokir tidak bisa login.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/auth/auth_state.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_icons.dart';
import '../../core/utils/format_utils.dart';
import '../../data/models/platform.dart';
import '../../data/models/product.dart';
import '../../data/models/review.dart';
import '../../data/services/platform_service.dart';
import '../../data/services/product_service.dart';
import '../../data/services/rental_hive_service.dart';
import '../../data/services/vendor_service.dart';
import '../shared/product_image.dart';
import '../shared/product_name.dart';
import '../shared/ui_kit.dart';
import '../vendor/vendor_reviews_screen.dart' show StarRow, vendorReviewsProvider;
import '../../data/services/app_notify.dart';

final adminReviewsProvider = FutureProvider.autoDispose<List<Review>>((ref) => RentalHiveService.getAllReviews());

/// Semua user yang dikenal aplikasi: buku kontak + penyewa di data booking.
final adminUsersProvider = FutureProvider.autoDispose<List<UserContact>>((ref) async {
  final known = {for (final c in PlatformService.allContactsNow()) c.id: c};
  for (final b in await RentalHiveService.getAllBookings()) {
    known.putIfAbsent(
      b.userId,
      () => UserContact(id: b.userId, nama: 'Penyewa #${b.userId}', email: '-', role: AppConstants.rolePenyewa, updatedAt: b.createdAt),
    );
  }
  return known.values.toList()..sort((a, b) => a.nama.toLowerCase().compareTo(b.nama.toLowerCase()));
});

/// Kata yang membuat ulasan ditandai "perlu dicek".
const _flagWords = ['bodoh', 'goblok', 'anjing', 'penipu', 'tolol', 'bangsat', 'http', 'wa.me', 'promo'];

class ModerationScreen extends StatelessWidget {
  const ModerationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Moderasi'),
          bottom: const TabBar(tabs: [Tab(text: 'Produk'), Tab(text: 'Ulasan'), Tab(text: 'Pengguna')]),
        ),
        body: const TabBarView(children: [_ProductsTab(), _ReviewsTab(), _UsersTab()]),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Produk
// ---------------------------------------------------------------------------

class _ProductsTab extends ConsumerStatefulWidget {
  const _ProductsTab();

  @override
  ConsumerState<_ProductsTab> createState() => _ProductsTabState();
}

class _ProductsTabState extends ConsumerState<_ProductsTab> {
  bool _showTakenDown = false;
  String _query = '';

  Future<void> _takeDown(Product p) async {
    final reason = await askText(context, title: 'Turunkan "${p.nama}"', label: 'Alasan (dikirim ke toko)', confirm: 'Turunkan', destructive: true);
    if (reason == null) return;
    await PlatformService.setFlag(PlatformService.typeProduk, p.id, reason);
    await AppNotify.vendorOwner(
      p.vendorId,
      title: 'Barang diturunkan admin',
      body: '"${p.nama}" tidak lagi tampil di katalog. Alasan: $reason',
      type: 'booking_rejected',
      route: '/vendor/products',
    );
    ref.invalidate(catalogProvider);
    if (mounted) {
      setState(() {});
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('"${p.nama}" diturunkan dari katalog')));
    }
  }

  Future<void> _restore(String productId) async {
    await PlatformService.clearFlag(PlatformService.typeProduk, productId);
    ref.invalidate(catalogProvider);
    if (mounted) {
      setState(() {});
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Barang tayang kembali')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final catalog = ref.watch(catalogProvider);
    final flags = PlatformService.flagsNow(PlatformService.typeProduk)..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Column(
            children: [
              SegmentedButton<bool>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(value: false, label: Text('Tayang (${catalog.value?.products.length ?? 0})')),
                  ButtonSegment(value: true, label: Text('Diturunkan (${flags.length})')),
                ],
                selected: {_showTakenDown},
                onSelectionChanged: (s) => setState(() => _showTakenDown = s.first),
              ),
              if (!_showTakenDown) ...[
                const SizedBox(height: 10),
                TextField(
                  onChanged: (v) => setState(() => _query = v.toLowerCase()),
                  decoration: InputDecoration(
                    hintText: 'Cari barang',
                    prefixIcon: const Icon(AppIcons.magnifyingGlass),
                    isDense: true,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ],
            ],
          ),
        ),
        Expanded(
          child: _showTakenDown
              ? (flags.isEmpty
                  ? const EmptyState(icon: AppIcons.checkCircle, title: 'Tidak ada barang yang diturunkan')
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: flags.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (_, i) => _TakenDownCard(flag: flags[i], onRestore: () => _restore(flags[i].targetId)),
                    ))
              : catalog.when(
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (e, _) => ApiErrorView(error: e, onRetry: () => ref.invalidate(catalogProvider)),
                  data: (c) {
                    final items = c.products.where((p) => p.nama.toLowerCase().contains(_query)).toList();
                    if (items.isEmpty) return const EmptyState(icon: AppIcons.package, title: 'Tidak ada barang');
                    return ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: items.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (_, i) => _ProductRow(product: items[i], onTakeDown: () => _takeDown(items[i])),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _ProductRow extends StatelessWidget {
  final Product product;
  final VoidCallback onTakeDown;
  const _ProductRow({required this.product, required this.onTakeDown});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final vendor = VendorService.vendorById(product.vendorId);
    return Card(
      margin: EdgeInsets.zero,
      child: ListTile(
        contentPadding: const EdgeInsets.fromLTRB(12, 6, 4, 6),
        onTap: () => context.push('/product/${product.id}'),
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: SizedBox.square(dimension: 48, child: ProductImage.of(product, iconSize: 20)),
        ),
        title: Text(product.nama, maxLines: 2, overflow: TextOverflow.ellipsis, style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500)),
        subtitle: Text(
          '${vendor?.namaToko ?? product.vendorId} • ${formatCurrency(product.hargaPerHari)}/hari',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: IconButton(
          tooltip: 'Turunkan',
          icon: Icon(AppIcons.prohibit, color: theme.colorScheme.error),
          onPressed: onTakeDown,
        ),
      ),
    );
  }
}

class _TakenDownCard extends StatelessWidget {
  final ModerationFlag flag;
  final VoidCallback onRestore;
  const _TakenDownCard({required this.flag, required this.onRestore});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final at = DateTime.tryParse(flag.createdAt);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                ProductThumb(flag.targetId),
                const SizedBox(width: 12),
                Expanded(child: ProductName(flag.targetId, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600))),
              ],
            ),
            const SizedBox(height: 8),
            Text('Alasan: ${flag.reason}', style: theme.textTheme.bodySmall),
            if (at != null)
              Text('Diturunkan ${formatRelativeTime(at)}', style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(onPressed: onRestore, icon: const Icon(AppIcons.arrowUUpLeft, size: 18), label: const Text('Tayangkan lagi')),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Ulasan
// ---------------------------------------------------------------------------

class _ReviewsTab extends ConsumerStatefulWidget {
  const _ReviewsTab();

  @override
  ConsumerState<_ReviewsTab> createState() => _ReviewsTabState();
}

class _ReviewsTabState extends ConsumerState<_ReviewsTab> {
  bool _onlyFlagged = false;

  bool _flagged(Review r) {
    final text = (r.comment ?? '').toLowerCase();
    return r.rating <= 2 || _flagWords.any(text.contains);
  }

  Future<void> _delete(Review r) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Hapus ulasan?'),
        content: const Text('Ulasan dan balasan toko akan dihapus permanen.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Batal')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Theme.of(c).colorScheme.error),
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await RentalHiveService.deleteReview(r.id);
    await PlatformService.deleteReply(r.id);
    ref.invalidate(adminReviewsProvider);
    ref.invalidate(vendorReviewsProvider);
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Ulasan dihapus')));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ref.watch(adminReviewsProvider).when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Gagal memuat ulasan: $e')),
          data: (reviews) {
            if (reviews.isEmpty) return const EmptyState(icon: AppIcons.star, title: 'Belum ada ulasan');
            final flaggedCount = reviews.where(_flagged).length;
            final shown = _onlyFlagged ? reviews.where(_flagged).toList() : reviews;
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Wrap(spacing: 8, children: [
                  ChoiceChip(label: Text('Semua (${reviews.length})'), selected: !_onlyFlagged, onSelected: (_) => setState(() => _onlyFlagged = false)),
                  ChoiceChip(
                    label: Text('Perlu dicek ($flaggedCount)'),
                    selected: _onlyFlagged,
                    onSelected: (_) => setState(() => _onlyFlagged = true),
                  ),
                ]),
                const SizedBox(height: 12),
                if (shown.isEmpty) const EmptyState(icon: AppIcons.checkCircle, title: 'Tidak ada ulasan yang perlu dicek'),
                for (final r in shown) ...[
                  Card(
                    margin: EdgeInsets.zero,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              StarRow(rating: r.rating.toDouble()),
                              const SizedBox(width: 8),
                              if (_flagged(r)) StatusPill(label: 'Perlu dicek', color: theme.colorScheme.error, icon: AppIcons.flag),
                              const Spacer(),
                              IconButton(
                                tooltip: 'Hapus ulasan',
                                icon: Icon(AppIcons.trash, color: theme.colorScheme.error, size: 20),
                                onPressed: () => _delete(r),
                              ),
                            ],
                          ),
                          Text(
                            r.hasComment ? r.comment! : 'Tanpa komentar',
                            style: theme.textTheme.bodyMedium?.copyWith(fontStyle: r.hasComment ? null : FontStyle.italic),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '${PlatformService.displayName(r.userId)} → ${VendorService.vendorById(r.vendorId)?.namaToko ?? r.vendorId}',
                            style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                          ),
                          ProductName(r.productId, style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
              ],
            );
          },
        );
  }
}

// ---------------------------------------------------------------------------
// Pengguna
// ---------------------------------------------------------------------------

class _UsersTab extends ConsumerStatefulWidget {
  const _UsersTab();

  @override
  ConsumerState<_UsersTab> createState() => _UsersTabState();
}

class _UsersTabState extends ConsumerState<_UsersTab> {
  Future<void> _toggleBlock(UserContact u) async {
    final blocked = PlatformService.blockReasonNow(u.id) != null;
    if (blocked) {
      await PlatformService.clearFlag(PlatformService.typeUser, u.id);
    } else {
      final reason = await askText(context, title: 'Blokir ${u.nama}', label: 'Alasan blokir', confirm: 'Blokir', destructive: true);
      if (reason == null) return;
      await PlatformService.setFlag(PlatformService.typeUser, u.id, reason);
    }
    if (!mounted) return;
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(blocked ? '${u.nama} dibuka blokirnya' : '${u.nama} diblokir')));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final auth = ref.watch(authStateProvider);
    final myId = auth is Authenticated ? auth.user.id : null;

    return ref.watch(adminUsersProvider).when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Gagal memuat pengguna: $e')),
          data: (users) {
            if (users.isEmpty) {
              return const EmptyState(
                icon: AppIcons.users,
                title: 'Belum ada pengguna',
                subtitle: 'User tercatat setelah login di perangkat ini atau setelah membuat booking.',
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: users.length + 1,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (_, i) {
                if (i == 0) {
                  return Text(
                    'Mola API tidak menyediakan daftar user. Yang tampil: akun yang pernah login di perangkat ini dan penyewa di data booking.',
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  );
                }
                final u = users[i - 1];
                final reason = PlatformService.blockReasonNow(u.id);
                final isSelf = u.id == myId;
                final isAdmin = u.role == AppConstants.roleAdmin;
                final roleColor = switch (u.role) {
                  AppConstants.roleAdmin => theme.colorScheme.tertiary,
                  AppConstants.rolePengusaha => theme.colorScheme.secondary,
                  _ => theme.colorScheme.primary,
                };
                return Card(
                  margin: EdgeInsets.zero,
                  child: ListTile(
                    leading: InitialAvatar(u.nama, color: reason != null ? theme.colorScheme.error : roleColor),
                    title: Text(u.nama, maxLines: 1, overflow: TextOverflow.ellipsis),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${u.email} • ID ${u.id}', maxLines: 1, overflow: TextOverflow.ellipsis),
                        const SizedBox(height: 4),
                        Wrap(spacing: 6, runSpacing: 4, children: [
                          StatusPill(label: u.role, color: roleColor),
                          if (reason != null) StatusPill(label: 'Diblokir: $reason', color: theme.colorScheme.error, icon: AppIcons.prohibit),
                        ]),
                      ],
                    ),
                    isThreeLine: true,
                    trailing: isSelf || isAdmin
                        ? null
                        : TextButton(
                            onPressed: () => _toggleBlock(u),
                            style: TextButton.styleFrom(foregroundColor: reason != null ? null : theme.colorScheme.error),
                            child: Text(reason != null ? 'Buka' : 'Blokir'),
                          ),
                  ),
                );
              },
            );
          },
        );
  }
}
