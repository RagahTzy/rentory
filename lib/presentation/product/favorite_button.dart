// lib/presentation/product/favorite_button.dart
//
// Favorit (wishlist) per user, tersimpan di Hive lewat PlatformService.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/auth/auth_state.dart';
import '../../core/theme/app_icons.dart';
import '../../data/services/platform_service.dart';

/// ID produk favorit milik user yang login (urutan terbaru dulu).
final wishlistProvider = FutureProvider.autoDispose<List<String>>((ref) async {
  final auth = ref.watch(authStateProvider);
  if (auth is! Authenticated) return const [];
  return PlatformService.wishlistNow(auth.user.id);
});

class FavoriteButton extends ConsumerWidget {
  final String productId;
  const FavoriteButton({super.key, required this.productId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authStateProvider);
    if (auth is! Authenticated) return const SizedBox.shrink();
    final isFav = ref.watch(wishlistProvider).value?.contains(productId) ?? false;
    final scheme = Theme.of(context).colorScheme;
    return IconButton(
      tooltip: isFav ? 'Hapus dari Favorit' : 'Simpan ke Favorit',
      icon: Icon(isFav ? AppIcons.heartFill : AppIcons.heart, color: isFav ? scheme.error : null),
      onPressed: () async {
        final messenger = ScaffoldMessenger.of(context);
        final added = await PlatformService.toggleWishlist(auth.user.id, productId);
        ref.invalidate(wishlistProvider);
        messenger
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(added ? 'Disimpan ke Favorit' : 'Dihapus dari Favorit')));
      },
    );
  }
}
