// lib/presentation/home/nearby_vendors_screen.dart
//
// Layar "Lihat Semua" Toko Terdekat dari Beranda.
// Saring radius & kota.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rentory/core/theme/app_icons.dart';
import '../../core/utils/format_utils.dart';
import '../../core/utils/location_utils.dart';
import '../../data/models/vendor.dart';
import '../../data/services/vendor_service.dart';

class NearbyVendorsScreen extends ConsumerStatefulWidget {
  const NearbyVendorsScreen({super.key});

  @override
  ConsumerState<NearbyVendorsScreen> createState() => _NearbyVendorsScreenState();
}

class _NearbyVendorsScreenState extends ConsumerState<NearbyVendorsScreen> {
  double _radiusKm = 10.0;
  String? _selectedKota;

  // Mock user location (Bandung center)
  final double _userLat = -6.9175;
  final double _userLng = 107.6191;

  @override
  Widget build(BuildContext context) {
    final vendors = VendorService.activeVendors();
    final kotas = vendors.map((v) => v.kota).toSet().toList()..sort();

    final filtered = vendors.where((v) {
      final distance = haversineKm(_userLat, _userLng, v.latitude, v.longitude);
      if (distance > _radiusKm) return false;
      if (_selectedKota != null && v.kota != _selectedKota) return false;
      return true;
    }).toList()
      ..sort((a, b) => haversineKm(_userLat, _userLng, a.latitude, a.longitude)
          .compareTo(haversineKm(_userLat, _userLng, b.latitude, b.longitude)));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Toko Terdekat'),
        actions: [
          IconButton(
            icon: const Icon(AppIcons.filter),
            onPressed: _showFilterSheet,
            tooltip: 'Filter',
          ),
        ],
      ),
      body: Column(
        children: [
          // Filter Bar
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              border: Border(
                bottom: BorderSide(color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.2)),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Radius Slider
                Row(
                  children: [
                    Icon(AppIcons.mapPin, size: 20, color: Theme.of(context).colorScheme.primary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Radius: ${_radiusKm.toStringAsFixed(0)} km',
                            style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                          ),
                          Slider(
                            value: _radiusKm,
                            min: 1,
                            max: 50,
                            divisions: 49,
                            label: '${_radiusKm.toStringAsFixed(0)} km',
                            onChanged: (v) => setState(() => _radiusKm = v),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                // Kota Dropdown
                if (kotas.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    value: _selectedKota,
                    decoration: InputDecoration(
                      labelText: 'Kota',
                      prefixIcon: const Icon(AppIcons.building),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    ),
                    items: [
                      const DropdownMenuItem(value: null, child: Text('Semua Kota')),
                      ...kotas.map((k) => DropdownMenuItem(value: k, child: Text(k))),
                    ],
                    onChanged: (v) => setState(() => _selectedKota = v),
                  ),
                ],
              ],
            ),
          ),
          // Results Count
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Text(
                  '${filtered.length} toko ditemukan',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                  ),
                ),
                const Spacer(),
                Text(
                  'Lokasi: ${formatDistance(haversineKm(_userLat, _userLng, _userLat, _userLng))} dari Anda',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
                  ),
                ),
              ],
            ),
          ),
          // Vendor List
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(AppIcons.storefront, size: 64, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.3)),
                        const SizedBox(height: 16),
                        Text('Tidak ada toko di radius ini', style: Theme.of(context).textTheme.titleMedium),
                        const SizedBox(height: 8),
                        Text('Coba perbesar radius atau ganti kota', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6))),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final vendor = filtered[index];
                      final distance = haversineKm(_userLat, _userLng, vendor.latitude, vendor.longitude);
                      return _VendorCard(vendor: vendor, distance: distance);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  void _showFilterSheet() {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Filter Toko', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: 16),
            Text('Radius Pencarian', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Slider(
              value: _radiusKm,
              min: 1,
              max: 50,
              divisions: 49,
              label: '${_radiusKm.toStringAsFixed(0)} km',
              onChanged: (v) => setState(() => _radiusKm = v),
            ),
            Text('${_radiusKm.toStringAsFixed(0)} km dari lokasi Anda', style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => Navigator.pop(context),
              style: FilledButton.styleFrom(minimumSize: const Size(double.infinity, 48)),
              child: const Text('Terapkan'),
            ),
          ],
        ),
      ),
    );
  }
}

class _VendorCard extends StatelessWidget {
  final Vendor vendor;
  final double distance;

  const _VendorCard({required this.vendor, required this.distance});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/vendor/profile/${vendor.id}'), // TODO: route detail toko
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              // Logo/Icon Toko
              CircleAvatar(
                radius: 28,
                backgroundColor: theme.colorScheme.primaryContainer,
                backgroundImage: vendor.logo.startsWith('http') ? NetworkImage(vendor.logo) : null,
                child: vendor.logo.startsWith('http')
                    ? null
                    : Icon(AppIcons.storefront, size: 28, color: theme.colorScheme.primary),
              ),
              const SizedBox(width: 12),
              // Info Toko
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            vendor.namaToko,
                            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: vendor.isActive ? Colors.green.withValues(alpha: 0.1) : Colors.orange.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            vendor.isActive ? 'AKTIF' : 'MENUNGGU',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: vendor.isActive ? Colors.green : Colors.orange,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(AppIcons.mapPin, size: 12, color: theme.colorScheme.onSurface.withValues(alpha: 0.6)),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            '${formatDistance(distance)} • ${vendor.alamat}, ${vendor.kota}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.6)),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Icon(AppIcons.star, size: 12, color: Colors.amber),
                        const SizedBox(width: 4),
                        Text('${vendor.ratingRata}', style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600)),
                        const SizedBox(width: 4),
                        Text('(${vendor.totalReview})', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.6))),
                        const SizedBox(width: 8),
                        if (vendor.canAntar) ...[
                          Icon(AppIcons.truck, size: 12, color: Colors.blue),
                          const SizedBox(width: 2),
                          Text('Diantar', style: theme.textTheme.bodySmall?.copyWith(color: Colors.blue)),
                        ] else ...[
                          Icon(AppIcons.package, size: 12, color: theme.colorScheme.onSurface.withValues(alpha: 0.6)),
                          const SizedBox(width: 2),
                          Text('Ambil di Toko', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.6))),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              Icon(AppIcons.caretRight, color: theme.colorScheme.onSurface.withValues(alpha: 0.4)),
            ],
          ),
        ),
      ),
    );
  }
}