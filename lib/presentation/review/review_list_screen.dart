// lib/presentation/review/review_list_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rentory/core/theme/app_icons.dart';
import '../../core/utils/format_utils.dart';
import '../../data/models/review.dart';
import '../../data/services/rental_hive_service.dart';

class ReviewListScreen extends ConsumerWidget {
  final String? vendorId;
  final String? productId;
  final String title;

  const ReviewListScreen({
    super.key,
    this.vendorId,
    this.productId,
    required this.title,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reviewsAsync = vendorId != null
        ? ref.watch(reviewsByVendorProvider(vendorId!))
        : ref.watch(reviewsByProductProvider(productId!));

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: reviewsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (reviews) {
          if (reviews.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(AppIcons.star, size: 64, color: Colors.grey.shade400),
                  const SizedBox(height: 16),
                  Text('Belum ada review', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 8),
                  Text('Review akan muncul di sini', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.grey.shade600)),
                ],
              ),
            );
          }

          // Calculate average rating
          final avgRating = reviews.fold<int>(0, (sum, r) => sum + r.rating) / reviews.length;

          return Column(
            children: [
              // Summary Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(24),
                    bottomRight: Radius.circular(24),
                  ),
                ),
                child: Column(
                  children: [
                    Text(
                      avgRating.toStringAsFixed(1),
                      style: Theme.of(context).textTheme.displayMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: Theme.of(context).colorScheme.onPrimaryContainer,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(5, (index) {
                        return Icon(
                          index < avgRating.floor() ? AppIcons.starFill : (index < avgRating ? AppIcons.starHalf : AppIcons.star),
                          size: 20,
                          color: Colors.amber,
                        );
                      }),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${reviews.length} review',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onPrimaryContainer.withValues(alpha: 0.8),
                      ),
                    ),
                  ],
                ),
              ),
              // Reviews List
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: reviews.length,
                  itemBuilder: (context, index) {
                    final review = reviews[index];
                    return _ReviewCard(review: review);
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ReviewCard extends StatelessWidget {
  final Review review;
  const _ReviewCard({required this.review});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: theme.colorScheme.primaryContainer,
                  child: Icon(AppIcons.user, size: 18, color: theme.colorScheme.primary),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Penyewa', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
                      Text(formatDateTime(DateTime.parse(review.createdAt)), style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.6))),
                    ],
                  ),
                ),
                Row(
                  children: List.generate(5, (index) {
                    return Icon(
                      index < review.rating ? AppIcons.starFill : AppIcons.star,
                      size: 16,
                      color: Colors.amber,
                    );
                  }),
                ),
              ],
            ),
            if (review.hasComment) ...[
              const SizedBox(height: 12),
              Text(review.comment!, style: theme.textTheme.bodyMedium),
            ],
          ],
        ),
      ),
    );
  }
}

// Providers
final reviewsByVendorProvider = FutureProvider.family<List<Review>, String>((ref, vendorId) async {
  return RentalHiveService.getReviewsByVendor(vendorId);
});

final reviewsByProductProvider = FutureProvider.family<List<Review>, String>((ref, productId) async {
  return RentalHiveService.getReviewsByProduct(productId);
});
