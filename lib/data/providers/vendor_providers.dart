import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/auth/auth_state.dart';
import '../models/vendor.dart';
import '../services/vendor_service.dart';

final currentVendorProvider = FutureProvider<Vendor?>((ref) async {
  final auth = ref.watch(authStateProvider);
  if (auth is! Authenticated) return null;
  return VendorService.findByUserId(auth.user.id);
});
