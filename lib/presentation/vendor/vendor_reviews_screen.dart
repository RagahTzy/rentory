// lib/presentation/vendor/vendor_reviews_screen.dart
//
// Ulasan untuk toko (DESIGN.md §B.10): ringkasan rating, sebaran bintang,
// dan balasan toko (tersimpan di Hive lewat PlatformService).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_icons.dart';
import '../../core/utils/format_utils.dart';
import '../../data/models/review.dart';
import '../../data/models/vendor.dart';
import '../../data/services/platform_service.dart';
import '../../data/services/rental_hive_service.dart';
import '../shared/product_name.dart';
import '../shared/ui_kit.dart';
import 'vendor_gate.dart';

final vendorReviewsProvider = FutureProvider.autoDispose.family<List<Review>, String>(
  (ref, vendorId) async => (await RentalHiveService.getReviewsByVendor(vendorId))
    ..sort((a, b) => b.createdAt.compareTo(a.createdAt)),
);

class VendorReviewsScreen extends StatelessWidget {
  const VendorReviewsScreen({super.key});

  @override
  Widget build(BuildContext context) => VendorGate(
        title: 'Ulasan',
        builder: (context, vendor) => _ReviewsBody(vendor: vendor),
      );
}

class _ReviewsBody extends ConsumerStatefulWidget {
  final Vendor vendor;
  const _ReviewsBody({required this.vendor});

  @override
  ConsumerState<_ReviewsBody> createState() => _ReviewsBodyState();
}

class _ReviewsBodyState extends ConsumerState<_ReviewsBody> {
  /// null = semua; 0 = belum dibalas; 1–5 = bintang tertentu.
  int? _filter;

  Future<void> _reply(Review review) async {
    final existing = PlatformService.replyNow(review.id);
    final text = await askText(
      context,
      title: existing == null ? 'Balas ulasan' : 'Ubah balasan',
      label: 'Balasan toko',
      initial: existing?.text ?? '',
      confirm: 'Kirim',
    );
    if (text == null) return;
    await PlatformService.saveReply(reviewId: review.id, vendorId: widget.vendor.id, text: text);
    if (mounted) setState(() {});
  }

  Future<void> _deleteReply(Review review) async {
    await PlatformService.deleteReply(review.id);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final reviewsAsync = ref.watch(vendorReviewsProvider(widget.vendor.id));
    return Scaffold(
      appBar: AppBar(title: const Text('Ulasan Toko')),
      body: reviewsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Gagal memuat ulasan: $e')),
        data: (reviews) {
          if (reviews.isEmpty) {
            return const EmptyState(
              icon: AppIcons.star,
              title: 'Belum ada ulasan',
              subtitle: 'Penyewa bisa memberi ulasan setelah sewa selesai.',
            );
          }
          final shown = reviews.where((r) {
            if (_filter == null) return true;
            if (_filter == 0) return PlatformService.replyNow(r.id) == null;
            return r.rating == _filter;
          }).toList();
          final unreplied = reviews.where((r) => PlatformService.replyNow(r.id) == null).length;

          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(vendorReviewsProvider(widget.vendor.id)),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _Summary(reviews: reviews),
                const SizedBox(height: 16),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      ChoiceChip(label: const Text('Semua'), selected: _filter == null, onSelected: (_) => setState(() => _filter = null)),
                      const SizedBox(width: 8),
                      ChoiceChip(
                        label: Text('Belum dibalas ($unreplied)'),
                        selected: _filter == 0,
                        onSelected: (_) => setState(() => _filter = 0),
                      ),
                      for (final star in [5, 4, 3, 2, 1]) ...[
                        const SizedBox(width: 8),
                        ChoiceChip(
                          avatar: const Icon(AppIcons.starFill, size: 14, color: Colors.amber),
                          label: Text('$star'),
                          selected: _filter == star,
                          onSelected: (_) => setState(() => _filter = star),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                if (shown.isEmpty)
                  const Padding(
                    padding: EdgeInsets.only(top: 24),
                    child: EmptyState(icon: AppIcons.funnel, title: 'Tidak ada ulasan untuk filter ini'),
                  ),
                for (final r in shown) ...[
                  _ReviewCard(review: r, onReply: () => _reply(r), onDeleteReply: () => _deleteReply(r)),
                  const SizedBox(height: 12),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  final List<Review> reviews;
  const _Summary({required this.reviews});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final avg = reviews.fold<int>(0, (s, r) => s + r.rating) / reviews.length;
    final counts = {for (var s = 1; s <= 5; s++) s: reviews.where((r) => r.rating == s).length};

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Column(
              children: [
                Text(avg.toStringAsFixed(1), style: theme.textTheme.displaySmall?.copyWith(fontWeight: FontWeight.bold)),
                StarRow(rating: avg, size: 16),
                const SizedBox(height: 4),
                Text('${reviews.length} ulasan', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
              ],
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                children: [
                  for (final s in [5, 4, 3, 2, 1])
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Row(
                        children: [
                          SizedBox(width: 14, child: Text('$s', style: theme.textTheme.labelSmall)),
                          const Icon(AppIcons.starFill, size: 12, color: Colors.amber),
                          const SizedBox(width: 6),
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: counts[s]! / reviews.length,
                                minHeight: 8,
                                color: Colors.amber,
                                backgroundColor: theme.colorScheme.surfaceContainerHighest,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          SizedBox(
                            width: 22,
                            child: Text('${counts[s]}', textAlign: TextAlign.end, style: theme.textTheme.labelSmall),
                          ),
                        ],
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

/// Deretan bintang (penuh / setengah / kosong).
class StarRow extends StatelessWidget {
  final double rating;
  final double size;
  const StarRow({super.key, required this.rating, this.size = 14});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 1; i <= 5; i++)
          Icon(
            rating >= i ? AppIcons.starFill : (rating > i - 1 ? AppIcons.starHalf : AppIcons.star),
            size: size,
            color: Colors.amber,
          ),
      ],
    );
  }
}

class _ReviewCard extends StatelessWidget {
  final Review review;
  final VoidCallback onReply;
  final VoidCallback onDeleteReply;
  const _ReviewCard({required this.review, required this.onReply, required this.onDeleteReply});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final name = PlatformService.displayName(review.userId);
    final reply = PlatformService.replyNow(review.id);
    final at = DateTime.tryParse(review.createdAt);

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                InitialAvatar(name, radius: 18),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
                      Row(
                        children: [
                          StarRow(rating: review.rating.toDouble(), size: 13),
                          if (at != null) ...[
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                formatRelativeTime(at),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(AppIcons.package, size: 14, color: scheme.onSurfaceVariant),
                const SizedBox(width: 4),
                Expanded(
                  child: ProductName(
                    review.productId,
                    style: theme.textTheme.labelMedium?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              review.hasComment ? review.comment! : 'Tanpa komentar',
              style: theme.textTheme.bodyMedium?.copyWith(fontStyle: review.hasComment ? null : FontStyle.italic),
            ),
            const SizedBox(height: 10),
            if (reply != null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(12, 10, 4, 10),
                decoration: BoxDecoration(
                  color: scheme.primaryContainer.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(10),
                  border: Border(left: BorderSide(color: scheme.primary, width: 3)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Balasan toko', style: theme.textTheme.labelMedium?.copyWith(color: scheme.primary, fontWeight: FontWeight.w600)),
                          const SizedBox(height: 2),
                          Text(reply.text, style: theme.textTheme.bodySmall),
                        ],
                      ),
                    ),
                    PopupMenuButton<String>(
                      tooltip: 'Opsi balasan',
                      icon: const Icon(AppIcons.threeDots, size: 18),
                      onSelected: (v) => v == 'edit' ? onReply() : onDeleteReply(),
                      itemBuilder: (_) => const [
                        PopupMenuItem(value: 'edit', child: Text('Ubah')),
                        PopupMenuItem(value: 'hapus', child: Text('Hapus')),
                      ],
                    ),
                  ],
                ),
              )
            else
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: onReply,
                  icon: const Icon(AppIcons.chatCircle, size: 18),
                  label: const Text('Balas'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
