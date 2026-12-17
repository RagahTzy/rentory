// lib/presentation/vendor/vendor_customers_screen.dart
//
// Data penyewa per toko (DESIGN.md §B.7): riwayat sewa di toko ini, total
// bayar, catatan internal, dan blacklist (hanya berlaku di toko ini).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_icons.dart';
import '../../core/utils/format_utils.dart';
import '../../data/models/booking.dart';
import '../../data/models/payment.dart';
import '../../data/models/vendor.dart';
import '../../data/providers/payment_providers.dart';
import '../../data/services/platform_service.dart';
import '../booking/booking_providers.dart';
import '../chat/chat_providers.dart';
import '../shared/button_label.dart';
import '../shared/ui_kit.dart';
import 'vendor_gate.dart';

class VendorCustomersScreen extends StatelessWidget {
  const VendorCustomersScreen({super.key});

  @override
  Widget build(BuildContext context) => VendorGate(
        title: 'Pelanggan',
        builder: (context, vendor) => _CustomersBody(vendor: vendor),
      );
}

/// Ringkasan satu penyewa di toko ini.
class _Customer {
  final String userId;
  final List<Booking> bookings;
  final int paid;
  _Customer(this.userId, this.bookings, this.paid);

  int count(String status) => bookings.where((b) => b.status == status).length;
  DateTime get lastAt =>
      bookings.map((b) => DateTime.tryParse(b.createdAt) ?? DateTime(2000)).reduce((a, b) => a.isAfter(b) ? a : b);
}

class _CustomersBody extends ConsumerStatefulWidget {
  final Vendor vendor;
  const _CustomersBody({required this.vendor});

  @override
  ConsumerState<_CustomersBody> createState() => _CustomersBodyState();
}

class _CustomersBodyState extends ConsumerState<_CustomersBody> {
  String _query = '';
  bool _onlyBlacklist = false;

  List<_Customer> _group(List<Booking> bookings, List<Payment> payments) {
    final byUser = <String, List<Booking>>{};
    for (final b in bookings) {
      byUser.putIfAbsent(b.userId, () => []).add(b);
    }
    final paidByUser = <String, int>{};
    for (final p in payments) {
      if (p.status == AppConstants.payVerified && p.type != AppConstants.paymentDepositKembali) {
        paidByUser[p.userId] = (paidByUser[p.userId] ?? 0) + p.amount;
      }
    }
    return [
      for (final e in byUser.entries) _Customer(e.key, e.value, paidByUser[e.key] ?? 0),
    ]..sort((a, b) => b.lastAt.compareTo(a.lastAt));
  }

  Future<void> _editNote(_Customer c) async {
    final vendorId = widget.vendor.id;
    final current = PlatformService.customerNoteNow(vendorId, c.userId);
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _NoteSheet(
        name: PlatformService.displayName(c.userId),
        note: current?.note ?? '',
        blacklisted: current?.blacklisted ?? false,
        onSave: (note, blacklisted) => PlatformService.saveCustomerNote(
          vendorId: vendorId,
          userId: c.userId,
          note: note,
          blacklisted: blacklisted,
        ),
      ),
    );
    if (saved == true && mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final bookingsAsync = ref.watch(vendorBookingsProvider(widget.vendor.id));
    final paymentsAsync = ref.watch(vendorPaymentsProvider(widget.vendor.id));
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Pelanggan')),
      body: switch ((bookingsAsync, paymentsAsync)) {
        (AsyncData(value: final bookings), AsyncData(value: final payments)) => () {
            final all = _group(bookings, payments);
            if (all.isEmpty) {
              return const EmptyState(
                icon: AppIcons.users,
                title: 'Belum ada pelanggan',
                subtitle: 'Penyewa yang pernah booking di tokomu akan tampil di sini.',
              );
            }
            final q = _query.toLowerCase();
            final shown = all.where((c) {
              if (_onlyBlacklist && !PlatformService.isBlacklistedNow(widget.vendor.id, c.userId)) return false;
              if (q.isEmpty) return true;
              final contact = PlatformService.contactNow(c.userId);
              return PlatformService.displayName(c.userId).toLowerCase().contains(q) ||
                  (contact?.email.toLowerCase().contains(q) ?? false) ||
                  c.userId.contains(q);
            }).toList();
            final blacklisted = all.where((c) => PlatformService.isBlacklistedNow(widget.vendor.id, c.userId)).length;

            return RefreshIndicator(
              onRefresh: () async => invalidateBookingData(ref),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  TwoColumn(children: [
                    StatTile(icon: AppIcons.users, label: 'Total pelanggan', value: '${all.length}', color: theme.colorScheme.primary),
                    StatTile(icon: AppIcons.prohibit, label: 'Diblacklist', value: '$blacklisted', color: theme.colorScheme.error),
                  ]),
                  const SizedBox(height: 16),
                  TextField(
                    onChanged: (v) => setState(() => _query = v),
                    decoration: InputDecoration(
                      hintText: 'Cari nama, email, atau ID',
                      prefixIcon: const Icon(AppIcons.magnifyingGlass),
                      isDense: true,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(spacing: 8, children: [
                    ChoiceChip(label: const Text('Semua'), selected: !_onlyBlacklist, onSelected: (_) => setState(() => _onlyBlacklist = false)),
                    ChoiceChip(label: const Text('Blacklist'), selected: _onlyBlacklist, onSelected: (_) => setState(() => _onlyBlacklist = true)),
                  ]),
                  const SizedBox(height: 12),
                  if (shown.isEmpty)
                    const Padding(
                      padding: EdgeInsets.only(top: 32),
                      child: EmptyState(icon: AppIcons.magnifyingGlass, title: 'Tidak ada yang cocok'),
                    ),
                  for (final c in shown) ...[
                    _CustomerCard(
                      customer: c,
                      vendor: widget.vendor,
                      onNote: () => _editNote(c),
                      onChat: () => openChatWithRenter(context, ref, widget.vendor, c.userId),
                    ),
                    const SizedBox(height: 12),
                  ],
                ],
              ),
            );
          }(),
        (AsyncError(:final error), _) || (_, AsyncError(:final error)) => Center(child: Text('Gagal memuat: $error')),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}

class _CustomerCard extends StatelessWidget {
  final _Customer customer;
  final Vendor vendor;
  final VoidCallback onNote;
  final VoidCallback onChat;
  const _CustomerCard({required this.customer, required this.vendor, required this.onNote, required this.onChat});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final contact = PlatformService.contactNow(customer.userId);
    final note = PlatformService.customerNoteNow(vendor.id, customer.userId);
    final name = PlatformService.displayName(customer.userId);
    final blacklisted = note?.blacklisted ?? false;
    final done = customer.count(AppConstants.bookingDikonfirmasi);
    final cancelled = customer.count(AppConstants.bookingDibatalkan) + customer.count(AppConstants.bookingDitolak);

    return Card(
      margin: EdgeInsets.zero,
      shape: blacklisted
          ? RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: scheme.error, width: 1.2))
          : null,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                InitialAvatar(name, color: blacklisted ? scheme.error : scheme.primary),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
                      Text(
                        contact?.email ?? 'ID ${customer.userId}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
                if (blacklisted) StatusPill(label: 'Blacklist', color: scheme.error, icon: AppIcons.prohibit),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 16,
              runSpacing: 6,
              children: [
                _Metric(label: 'Booking', value: '${customer.bookings.length}'),
                _Metric(label: 'Dikonfirmasi', value: '$done'),
                _Metric(label: 'Batal/Tolak', value: '$cancelled'),
                _Metric(label: 'Total bayar', value: formatCurrency(customer.paid)),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Terakhir booking ${formatRelativeTime(customer.lastAt)}${contact?.noHp.isNotEmpty == true ? ' • ${contact!.noHp}' : ''}',
              style: theme.textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
            if (note != null && note.note.isNotEmpty) ...[
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: scheme.tertiaryContainer.withValues(alpha: 0.5), borderRadius: BorderRadius.circular(8)),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(AppIcons.note, size: 16, color: scheme.onTertiaryContainer),
                    const SizedBox(width: 8),
                    Expanded(child: Text(note.note, style: theme.textTheme.bodySmall?.copyWith(color: scheme.onTertiaryContainer))),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onChat,
                    icon: const Icon(AppIcons.chatCircle, size: 18),
                    label: const ButtonLabel('Chat'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: FilledButton.tonalIcon(
                    onPressed: onNote,
                    icon: const Icon(AppIcons.note, size: 18),
                    label: const ButtonLabel('Catatan'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  final String label;
  final String value;
  const _Metric({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(value, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
        Text(label, style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
      ],
    );
  }
}

class _NoteSheet extends StatefulWidget {
  final String name;
  final String note;
  final bool blacklisted;
  final Future<void> Function(String note, bool blacklisted) onSave;
  const _NoteSheet({required this.name, required this.note, required this.blacklisted, required this.onSave});

  @override
  State<_NoteSheet> createState() => _NoteSheetState();
}

class _NoteSheetState extends State<_NoteSheet> {
  late final _controller = TextEditingController(text: widget.note);
  late bool _blacklisted = widget.blacklisted;
  bool _saving = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Catatan untuk ${widget.name}', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          Text('Hanya terlihat oleh tokomu.', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          const SizedBox(height: 16),
          TextField(
            controller: _controller,
            maxLines: 3,
            decoration: const InputDecoration(labelText: 'Catatan internal', border: OutlineInputBorder()),
          ),
          const SizedBox(height: 8),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: _blacklisted,
            onChanged: (v) => setState(() => _blacklisted = v),
            title: const Text('Blacklist penyewa ini'),
            subtitle: const Text('Booking baru dari penyewa ini akan ditolak otomatis.'),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _saving
                  ? null
                  : () async {
                      setState(() => _saving = true);
                      await widget.onSave(_controller.text.trim(), _blacklisted);
                      if (context.mounted) Navigator.pop(context, true);
                    },
              child: Text(_saving ? 'Menyimpan…' : 'Simpan'),
            ),
          ),
        ],
      ),
    );
  }
}
