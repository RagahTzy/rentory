// lib/presentation/rental/rental_support_section.dart
//
// Bagian bawah Detail Sewa: chat lawan transaksi, beri ulasan (sewa selesai),
// laporkan masalah (sengketa ke admin), dan status sengketa sewa ini.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/auth/auth_state.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_icons.dart';
import '../../data/mock/admin_mock.dart';
import '../../data/models/rental.dart';
import '../../data/models/review.dart';
import '../../data/providers/vendor_providers.dart';
import '../../data/services/app_notify.dart';
import '../../data/services/platform_service.dart';
import '../../data/services/rental_hive_service.dart';
import '../../data/services/vendor_service.dart';
import '../admin/disputes_screen.dart';
import '../chat/chat_providers.dart';
import '../shared/button_label.dart';
import '../shared/ui_kit.dart';

final rentalReviewsProvider = FutureProvider.autoDispose.family<List<Review>, String>(
  (ref, rentalId) => RentalHiveService.getReviewsByRental(rentalId),
);

class RentalSupportSection extends ConsumerStatefulWidget {
  final Rental rental;
  const RentalSupportSection({super.key, required this.rental});

  @override
  ConsumerState<RentalSupportSection> createState() => _RentalSupportSectionState();
}

class _RentalSupportSectionState extends ConsumerState<RentalSupportSection> {
  Future<void> _report({required bool asRenter, required String reporterId, required String reporterName}) async {
    final created = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _ReportSheet(
        onSubmit: (category, description) async {
          final r = widget.rental;
          await PlatformService.createDispute(
            rentalId: r.id,
            vendorId: r.vendorId,
            renterId: r.userId,
            reporterId: reporterId,
            reporterName: reporterName,
            reporterRole: asRenter ? AppConstants.rolePenyewa : AppConstants.rolePengusaha,
            category: category,
            description: description,
          );
          for (final admin in adminUserIds) {
            await AppNotify.user(
              admin,
              title: 'Sengketa baru',
              body: '$reporterName melaporkan sewa ${r.id}: ${disputeCategories[category]}',
              type: 'extension_requested',
              referenceId: '/admin/disputes',
              referenceType: 'route',
            );
          }
        },
      ),
    );
    if (created == true && mounted) {
      setState(() {});
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Laporan terkirim ke admin')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authStateProvider);
    final vendor = ref.watch(currentVendorProvider).value;
    if (auth is! Authenticated) return const SizedBox.shrink();
    final r = widget.rental;
    final isRenter = auth.user.id == r.userId;
    final isStore = vendor?.id == r.vendorId;
    if (!isRenter && !isStore) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final disputes = PlatformService.disputesForRentalNow(r.id);
    final hasOpenDispute = disputes.any((d) => d.status != 'selesai');
    final reviewed = ref.watch(rentalReviewsProvider(r.id)).value?.isNotEmpty ?? true;
    final canReview = isRenter && r.status == AppConstants.rentalSelesai && !reviewed;
    final store = VendorService.vendorById(r.vendorId);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        const SectionTitle('Bantuan'),
        if (canReview) ...[
          Card(
            margin: EdgeInsets.zero,
            color: Colors.amber.withValues(alpha: 0.12),
            child: ListTile(
              leading: const Icon(AppIcons.star, color: Colors.amber),
              title: const Text('Bagaimana sewanya?'),
              subtitle: const Text('Beri ulasan untuk barang & toko ini'),
              trailing: FilledButton(
                onPressed: () async {
                  await context.push('/review/submit/${r.id}');
                  ref.invalidate(rentalReviewsProvider(r.id));
                },
                child: const Text('Ulas'),
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () {
                  if (isRenter && store != null) {
                    openChatWithStore(context, ref, store);
                  } else if (isStore && vendor != null) {
                    openChatWithRenter(context, ref, vendor, r.userId);
                  }
                },
                icon: const Icon(AppIcons.chatCircle, size: 18),
                label: ButtonLabel(isRenter ? 'Chat Toko' : 'Chat Penyewa'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: hasOpenDispute
                    ? null
                    : () => _report(
                          asRenter: isRenter,
                          reporterId: isRenter ? auth.user.id : vendor!.id,
                          reporterName: isRenter ? auth.user.nama : vendor!.namaToko,
                        ),
                style: OutlinedButton.styleFrom(foregroundColor: theme.colorScheme.error),
                icon: const Icon(AppIcons.flag, size: 18),
                label: ButtonLabel(hasOpenDispute ? 'Sedang Ditinjau' : 'Laporkan Masalah'),
              ),
            ),
          ],
        ),
        for (final d in disputes) ...[
          const SizedBox(height: 12),
          DisputeCard(dispute: d, showRental: false),
        ],
      ],
    );
  }
}

class _ReportSheet extends StatefulWidget {
  final Future<void> Function(String category, String description) onSubmit;
  const _ReportSheet({required this.onSubmit});

  @override
  State<_ReportSheet> createState() => _ReportSheetState();
}

class _ReportSheetState extends State<_ReportSheet> {
  String _category = disputeCategories.keys.first;
  final _desc = TextEditingController();
  bool _sending = false;

  @override
  void dispose() {
    _desc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Laporkan Masalah', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            Text(
              'Admin akan meninjau laporan dan memberi keputusan ke kedua pihak.',
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final e in disputeCategories.entries)
                  ChoiceChip(label: Text(e.value), selected: _category == e.key, onSelected: (_) => setState(() => _category = e.key)),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _desc,
              maxLines: 4,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                labelText: 'Ceritakan masalahnya',
                hintText: 'Kronologi, kondisi barang, nominal yang dipersoalkan…',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _sending || _desc.text.trim().length < 10
                    ? null
                    : () async {
                        setState(() => _sending = true);
                        await widget.onSubmit(_category, _desc.text.trim());
                        if (context.mounted) Navigator.pop(context, true);
                      },
                child: Text(_sending ? 'Mengirim…' : 'Kirim Laporan'),
              ),
            ),
            if (_desc.text.trim().isNotEmpty && _desc.text.trim().length < 10)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text('Minimal 10 karakter', style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.error)),
              ),
          ],
        ),
      ),
    );
  }
}
