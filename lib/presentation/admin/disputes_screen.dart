// lib/presentation/admin/disputes_screen.dart
//
// Sengketa (DESIGN.md §C.3): laporan dari penyewa/toko → admin memproses dan
// mencatat keputusan (pihak yang menang, kompensasi). Kedua pihak dinotifikasi.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_icons.dart';
import '../../core/utils/format_utils.dart';
import '../../data/models/platform.dart';
import '../../data/services/app_notify.dart';
import '../../data/services/platform_service.dart';
import '../../data/services/vendor_service.dart';
import '../rental/rental_providers.dart';
import '../shared/button_label.dart';
import '../shared/product_image.dart';
import '../shared/product_name.dart';
import '../shared/ui_kit.dart';

const disputeCategories = {
  'kerusakan': 'Kerusakan barang',
  'denda': 'Denda / keterlambatan',
  'pembayaran': 'Pembayaran',
  'barang_tidak_sesuai': 'Barang tidak sesuai',
  'lainnya': 'Lainnya',
};

const _winnerLabel = {'penyewa': 'Penyewa', 'pengusaha': 'Toko', 'seimbang': 'Seimbang'};

Color disputeStatusColor(String status, ColorScheme scheme) => switch (status) {
      'terbuka' => Colors.orange.shade800,
      'diproses' => scheme.primary,
      _ => Colors.green.shade700,
    };

String disputeStatusLabel(String status) => switch (status) {
      'terbuka' => 'Terbuka',
      'diproses' => 'Diproses',
      _ => 'Selesai',
    };

class DisputesScreen extends StatefulWidget {
  const DisputesScreen({super.key});

  @override
  State<DisputesScreen> createState() => _DisputesScreenState();
}

class _DisputesScreenState extends State<DisputesScreen> {
  Future<void> _process(Dispute d) async {
    await PlatformService.saveDispute(d.copyWith(status: 'diproses'));
    await _notifyBoth(d, 'Sengketa sedang diproses', 'Admin sedang meninjau laporan sengketa untuk sewa ${d.rentalId}.');
    if (mounted) setState(() {});
  }

  Future<void> _decide(Dispute d) async {
    final decided = await showModalBottomSheet<Dispute>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _DecisionSheet(dispute: d),
    );
    if (decided == null) return;
    await PlatformService.saveDispute(decided);
    await _notifyBoth(
      decided,
      'Keputusan sengketa',
      'Pihak menang: ${_winnerLabel[decided.winner]}. ${decided.decision}'
          '${decided.compensation > 0 ? ' Kompensasi ${formatCurrency(decided.compensation)}.' : ''}',
    );
    if (mounted) {
      setState(() {});
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Keputusan disimpan & dikirim ke kedua pihak')));
    }
  }

  Future<void> _notifyBoth(Dispute d, String title, String body) async {
    await AppNotify.user(d.renterId, title: title, body: body, type: 'extension_requested', referenceId: d.rentalId, referenceType: 'rental');
    await AppNotify.vendorOwner(d.vendorId, title: title, body: body, type: 'extension_requested', route: '/rental/${d.rentalId}');
  }

  @override
  Widget build(BuildContext context) {
    final all = PlatformService.allDisputesNow();
    List<Dispute> by(String s) => all.where((d) => d.status == s).toList();
    final tabs = [('terbuka', by('terbuka')), ('diproses', by('diproses')), ('selesai', by('selesai'))];

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Sengketa'),
          bottom: TabBar(isScrollable: true, tabAlignment: TabAlignment.center, tabs: [for (final (s, list) in tabs) Tab(text: '${disputeStatusLabel(s)} (${list.length})')]),
        ),
        body: TabBarView(
          children: [
            for (final (status, list) in tabs)
              list.isEmpty
                  ? EmptyState(
                      icon: status == 'selesai' ? AppIcons.checkCircle : AppIcons.scales,
                      title: status == 'terbuka' ? 'Tidak ada sengketa baru' : 'Belum ada sengketa ${disputeStatusLabel(status).toLowerCase()}',
                      subtitle: status == 'terbuka' ? 'Penyewa atau toko bisa melapor dari halaman Detail Sewa.' : null,
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: list.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (_, i) => DisputeCard(
                        dispute: list[i],
                        onProcess: status == 'terbuka' ? () => _process(list[i]) : null,
                        onDecide: status != 'selesai' ? () => _decide(list[i]) : null,
                      ),
                    ),
          ],
        ),
      ),
    );
  }
}

/// Kartu sengketa (dipakai admin & halaman Detail Sewa).
class DisputeCard extends ConsumerWidget {
  final Dispute dispute;
  final VoidCallback? onProcess;
  final VoidCallback? onDecide;
  final bool showRental;
  const DisputeCard({super.key, required this.dispute, this.onProcess, this.onDecide, this.showRental = true});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final rental = showRental ? ref.watch(rentalDetailProvider(dispute.rentalId)).value : null;
    final vendor = VendorService.vendorById(dispute.vendorId);
    final at = DateTime.tryParse(dispute.createdAt);
    final color = disputeStatusColor(dispute.status, scheme);

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                StatusPill(label: disputeStatusLabel(dispute.status), color: color, icon: AppIcons.scales),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    disputeCategories[dispute.category] ?? dispute.category,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelLarge,
                  ),
                ),
                if (at != null) Text(formatRelativeTime(at), style: theme.textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant)),
              ],
            ),
            if (rental != null) ...[
              const SizedBox(height: 12),
              InkWell(
                onTap: () => context.push('/rental/${rental.id}'),
                borderRadius: BorderRadius.circular(8),
                child: Row(
                  children: [
                    ProductThumb(rental.productId, size: 44),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ProductName(rental.productId, style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500)),
                          Text(
                            'Sewa ${rental.id} • ${formatDate(DateTime.parse(rental.startDate))}',
                            style: theme.textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                    Icon(AppIcons.caretRight, size: 18, color: scheme.onSurfaceVariant),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 10),
            Text(dispute.description, style: theme.textTheme.bodyMedium),
            const SizedBox(height: 10),
            Wrap(
              spacing: 12,
              runSpacing: 4,
              children: [
                _Party(icon: AppIcons.flag, text: 'Pelapor: ${dispute.reporterName} (${dispute.reporterRole == 'penyewa' ? 'penyewa' : 'toko'})'),
                _Party(icon: AppIcons.user, text: 'Penyewa: ${PlatformService.displayName(dispute.renterId)}'),
                _Party(icon: AppIcons.storefront, text: 'Toko: ${vendor?.namaToko ?? dispute.vendorId}'),
              ],
            ),
            if (dispute.status == 'selesai') ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: Colors.green.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(10)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Keputusan: ${_winnerLabel[dispute.winner] ?? '-'}'
                      '${dispute.compensation > 0 ? ' • kompensasi ${formatCurrency(dispute.compensation)}' : ''}',
                      style: theme.textTheme.labelLarge?.copyWith(color: Colors.green.shade800),
                    ),
                    if (dispute.decision?.isNotEmpty ?? false) ...[
                      const SizedBox(height: 4),
                      Text(dispute.decision!, style: theme.textTheme.bodySmall),
                    ],
                  ],
                ),
              ),
            ],
            if (onProcess != null || onDecide != null) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  if (onProcess != null)
                    Expanded(
                      child: OutlinedButton(onPressed: onProcess, child: const ButtonLabel('Proses')),
                    ),
                  if (onProcess != null && onDecide != null) const SizedBox(width: 8),
                  if (onDecide != null)
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: onDecide,
                        icon: const Icon(AppIcons.scales, size: 18),
                        label: const ButtonLabel('Putuskan'),
                      ),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Party extends StatelessWidget {
  final IconData icon;
  final String text;
  const _Party({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurfaceVariant;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 4),
        Flexible(child: Text(text, style: Theme.of(context).textTheme.labelSmall?.copyWith(color: color))),
      ],
    );
  }
}

class _DecisionSheet extends StatefulWidget {
  final Dispute dispute;
  const _DecisionSheet({required this.dispute});

  @override
  State<_DecisionSheet> createState() => _DecisionSheetState();
}

class _DecisionSheetState extends State<_DecisionSheet> {
  String _winner = 'penyewa';
  final _decision = TextEditingController();
  final _compensation = TextEditingController();

  @override
  void dispose() {
    _decision.dispose();
    _compensation.dispose();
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
            Text('Keputusan Sengketa', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: 16),
            Text('Pihak yang dimenangkan', style: theme.textTheme.labelLarge),
            const SizedBox(height: 8),
            SegmentedButton<String>(
              showSelectedIcon: false,
              segments: [for (final e in _winnerLabel.entries) ButtonSegment(value: e.key, label: Text(e.value))],
              selected: {_winner},
              onSelectionChanged: (s) => setState(() => _winner = s.first),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _compensation,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(labelText: 'Kompensasi (opsional)', prefixText: 'Rp ', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _decision,
              maxLines: 3,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(labelText: 'Catatan keputusan', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _decision.text.trim().isEmpty
                    ? null
                    : () => Navigator.pop(
                          context,
                          widget.dispute.copyWith(
                            status: 'selesai',
                            winner: _winner,
                            decision: _decision.text.trim(),
                            compensation: int.tryParse(_compensation.text) ?? 0,
                            resolvedAt: DateTime.now().toIso8601String(),
                          ),
                        ),
                child: const Text('Simpan Keputusan'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
