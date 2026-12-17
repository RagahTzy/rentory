// lib/presentation/review/submit_review_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rentory/core/theme/app_icons.dart';
import '../../core/auth/auth_state.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/format_utils.dart';
import '../../data/models/rental.dart';
import '../../data/models/review.dart';
import '../../data/services/rental_hive_service.dart';

class SubmitReviewScreen extends ConsumerStatefulWidget {
  final String rentalId;
  const SubmitReviewScreen({super.key, required this.rentalId});

  @override
  ConsumerState<SubmitReviewScreen> createState() => _SubmitReviewScreenState();
}

class _SubmitReviewScreenState extends ConsumerState<SubmitReviewScreen> {
  final _formKey = GlobalKey<FormState>();
  int _rating = 5;
  final _commentController = TextEditingController();
  bool _isLoading = false;
  String? _errorMessage;

  Rental? _rental;

  @override
  void initState() {
    super.initState();
    _loadRental();
  }

  Future<void> _loadRental() async {
    final rental = await RentalHiveService.getRentalById(widget.rentalId);
    if (mounted) setState(() => _rental = rental);
  }

  Future<void> _submitReview() async {
    if (!_formKey.currentState!.validate()) return;
    if (_rental == null) return;

    // Check if review already exists
    final existingReviews = await RentalHiveService.getReviewsByRental(widget.rentalId);
    if (existingReviews.isNotEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Anda sudah memberikan review untuk sewa ini')),
        );
      }
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final authState = ref.read(authStateProvider);
      final userId = authState.maybeWhen(
        authenticated: (user, _) => user.id,
        orElse: () => '16',
      );

      await RentalHiveService.createReview(
        rentalId: widget.rentalId,
        bookingId: _rental!.bookingId,
        userId: userId,
        vendorId: _rental!.vendorId,
        productId: _rental!.productId,
        rating: _rating,
        comment: _commentController.text.trim().isEmpty ? null : _commentController.text.trim(),
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Terima kasih! Review Anda telah dikirim')),
      );
      context.pop(true); // Return true to indicate review submitted
    } catch (e) {
      if (mounted) setState(() => _errorMessage = 'Gagal mengirim review: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (_rental == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Beri Review')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Beri Review')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Rental Info Card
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
                            child: Icon(AppIcons.package, color: theme.colorScheme.primary),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Sewa #${_rental!.id}', style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.6))),
                                Text('Barang Disewakan', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text('Rating Anda akan membantu penyewa lain', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.6))),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Rating Stars
              Text('Rating', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (index) {
                  return GestureDetector(
                    onTap: () => setState(() => _rating = index + 1),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Icon(
                        index < _rating ? AppIcons.starFill : AppIcons.star,
                        size: 40,
                        color: index < _rating ? Colors.amber : Colors.grey.shade300,
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 8),
              Center(
                child: Text(
                  _ratingText(_rating),
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600, color: Colors.amber.shade700),
                ),
              ),
              const SizedBox(height: 24),

              // Comment
              Text('Komentar (Opsional)', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: 12),
              TextFormField(
                controller: _commentController,
                maxLines: 4,
                maxLength: 500,
                decoration: InputDecoration(
                  hintText: 'Ceritakan pengalaman Anda...',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  counterText: '${_commentController.text.length}/500',
                ),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 24),

              // Error Message
              if (_errorMessage != null)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.errorContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(_errorMessage!, style: TextStyle(color: theme.colorScheme.error)),
                ),
              if (_errorMessage != null) const SizedBox(height: 16),

              // Submit Button
              FilledButton(
                onPressed: _isLoading ? null : _submitReview,
                style: FilledButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: _isLoading
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Text('Kirim Review', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              ),
              const SizedBox(height: 16),
              Text(
                'Review Anda akan terlihat publik oleh penyewa lain',
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.6)),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _ratingText(int rating) {
    switch (rating) {
      case 1:
        return 'Sangat Buruk';
      case 2:
        return 'Buruk';
      case 3:
        return 'Biasa Saja';
      case 4:
        return 'Baik';
      case 5:
        return 'Sangat Baik';
      default:
        return '';
    }
  }
}

// Provider for checking if user can review a rental
final canReviewRentalProvider = FutureProvider.family<bool, String>((ref, rentalId) async {
  final authState = ref.watch(authStateProvider);
  final userId = authState.maybeWhen(
    authenticated: (user, _) => user.id,
    orElse: () => '16',
  );

  // Check if rental belongs to user and is completed
  final rental = await RentalHiveService.getRentalById(rentalId);
  if (rental == null || rental.userId != userId) return false;
  if (rental.status != AppConstants.rentalSelesai) return false;

  // Check if review already exists
  final reviews = await RentalHiveService.getReviewsByRental(rentalId);
  return reviews.isEmpty;
});
