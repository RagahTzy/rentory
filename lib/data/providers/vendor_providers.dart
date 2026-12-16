// lib/data/providers/vendor_providers.dart
//
// Toko milik user yang sedang login. vendor_id TIDAK pernah ditulis di UI:
// selalu diturunkan dari auth state (Key Design Decision #7).

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/auth/auth_state.dart';
import '../models/vendor.dart';
import '../services/vendor_service.dart';

/// Null jika belum login atau user tidak punya toko.
/// Panggil `ref.invalidate(currentVendorProvider)` setelah data toko diubah.
final currentVendorProvider = FutureProvider<Vendor?>((ref) async {
  final auth = ref.watch(authStateProvider);
  if (auth is! Authenticated) return null;
  return VendorService.findByUserId(auth.user.id);
});
