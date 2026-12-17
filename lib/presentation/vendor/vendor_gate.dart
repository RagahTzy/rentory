// lib/presentation/vendor/vendor_gate.dart
//
// Bungkus layar toko: vendor_id selalu dari toko milik user login
// (currentVendorProvider), tidak pernah ditulis di UI.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_icons.dart';
import '../../data/models/vendor.dart';
import '../../data/providers/vendor_providers.dart';
import '../shared/ui_kit.dart';

class VendorGate extends ConsumerWidget {
  final String title;
  final Widget Function(BuildContext context, Vendor vendor) builder;
  const VendorGate({super.key, required this.title, required this.builder});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ref.watch(currentVendorProvider).when(
          loading: () => Scaffold(appBar: AppBar(title: Text(title)), body: const Center(child: CircularProgressIndicator())),
          error: (e, _) => Scaffold(appBar: AppBar(title: Text(title)), body: Center(child: Text('Gagal memuat toko: $e'))),
          data: (vendor) => vendor == null
              ? Scaffold(
                  appBar: AppBar(title: Text(title)),
                  body: const EmptyState(icon: AppIcons.storefront, title: 'Toko tidak ditemukan'),
                )
              : builder(context, vendor),
        );
  }
}
