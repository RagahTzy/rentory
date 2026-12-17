// lib/presentation/chat/chat_room_screen.dart
//
// Ruang chat penyewa ↔ toko. Pesan tersimpan di Hive (chat_messages);
// membuka ruang ini menolkan hitungan belum dibaca untuk sisi user.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_icons.dart';
import '../../core/utils/format_utils.dart';
import '../../data/models/chat.dart';
import '../../data/services/app_notify.dart';
import '../../data/services/rental_hive_service.dart';
import '../../data/services/vendor_service.dart';
import '../shared/ui_kit.dart';
import 'chat_providers.dart';

class ChatRoomScreen extends ConsumerStatefulWidget {
  final String chatKey;
  const ChatRoomScreen({super.key, required this.chatKey});

  @override
  ConsumerState<ChatRoomScreen> createState() => _ChatRoomScreenState();
}

class _ChatRoomScreenState extends ConsumerState<ChatRoomScreen> {
  final _controller = TextEditingController();
  final _scroll = ScrollController();
  bool _sending = false;
  bool _markedRead = false;

  static const _quickReplies = [
    'Halo, barangnya masih tersedia?',
    'Bisa diantar ke alamat saya?',
    'Kapan bisa diambil?',
    'Terima kasih!',
  ];

  @override
  void dispose() {
    _controller.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _markRead(ChatRoom room, ChatIdentity me) async {
    if (_markedRead || unreadFor(room, me) == 0) return;
    _markedRead = true;
    await RentalHiveService.markRoomRead(room.key, asParticipant1: isRenterSide(room, me));
    ref.invalidate(chatRoomsProvider);
  }

  Future<void> _send(ChatRoom room, ChatIdentity me, String text) async {
    final message = text.trim();
    if (message.isEmpty || _sending) return;
    final renter = isRenterSide(room, me);
    final storeName = VendorService.vendorById(room.participant2Id)?.namaToko ?? room.participant2Name;
    setState(() => _sending = true);
    try {
      await RentalHiveService.sendMessage(
        chatKey: room.key,
        senderId: renter ? me.userId : room.participant2Id,
        senderName: renter ? me.userName : storeName,
        senderRole: renter ? 'penyewa' : 'pengusaha',
        text: message,
      );
      // Notifikasi hanya untuk pesan pertama yang belum dibaca lawan bicara.
      final unreadOther = renter ? room.unreadCount2 : room.unreadCount1;
      if (unreadOther == 0) {
        if (renter) {
          await AppNotify.vendorOwner(
            room.participant2Id,
            title: 'Pesan baru dari ${me.userName}',
            body: message,
            type: 'new_message',
            route: '/chat/${room.key}',
          );
        } else {
          await AppNotify.user(
            room.participant1Id,
            title: 'Pesan baru dari $storeName',
            body: message,
            type: 'new_message',
            referenceId: room.key,
            referenceType: 'chat',
          );
        }
      }
      _controller.clear();
      invalidateChat(ref, room.key);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scroll.hasClients) {
          _scroll.animateTo(0, duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
        }
      });
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal mengirim: $e')));
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final meAsync = ref.watch(chatIdentityProvider);
    final roomAsync = ref.watch(chatRoomProvider(widget.chatKey));
    final messagesAsync = ref.watch(chatMessagesProvider(widget.chatKey));

    final me = meAsync.value;
    final room = roomAsync.value;

    if (meAsync.isLoading || roomAsync.isLoading) {
      return Scaffold(appBar: AppBar(), body: const Center(child: CircularProgressIndicator()));
    }
    if (me == null || room == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Chat')),
        body: const EmptyState(icon: AppIcons.chatCircle, title: 'Percakapan tidak ditemukan'),
      );
    }
    final renterSide = isRenterSide(room, me);
    final allowed = renterSide || room.participant2Id == me.vendor?.id;
    if (!allowed) {
      return Scaffold(
        appBar: AppBar(title: const Text('Chat')),
        body: const EmptyState(icon: AppIcons.lock, title: 'Kamu tidak punya akses ke percakapan ini'),
      );
    }
    _markRead(room, me);

    final theme = Theme.of(context);
    final name = otherName(room, me);
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Row(
          children: [
            InitialAvatar(name, radius: 18, color: renterSide ? theme.colorScheme.primary : theme.colorScheme.secondary),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: theme.textTheme.titleMedium),
                  Text(
                    renterSide ? 'Toko' : 'Penyewa',
                    style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: messagesAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Gagal memuat pesan: $e')),
              data: (messages) {
                if (messages.isEmpty) {
                  return EmptyState(
                    icon: AppIcons.chatTeardropText,
                    title: 'Mulai percakapan',
                    subtitle: renterSide
                        ? 'Tanyakan ketersediaan, jadwal ambil, atau pengantaran ke $name.'
                        : 'Sapa penyewa untuk mengonfirmasi detail sewanya.',
                  );
                }
                final reversed = messages.reversed.toList();
                return ListView.builder(
                  controller: _scroll,
                  reverse: true,
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
                  itemCount: reversed.length,
                  itemBuilder: (context, i) {
                    final msg = reversed[i];
                    final older = i + 1 < reversed.length ? reversed[i + 1] : null;
                    final mine = renterSide ? msg.senderId == me.userId : msg.senderId == room.participant2Id;
                    final day = DateTime.tryParse(msg.createdAt);
                    final olderDay = older == null ? null : DateTime.tryParse(older.createdAt);
                    final newDay = day != null &&
                        (olderDay == null ||
                            olderDay.year != day.year ||
                            olderDay.month != day.month ||
                            olderDay.day != day.day);
                    return Column(
                      children: [
                        if (newDay) _DayDivider(day),
                        _Bubble(message: msg, mine: mine),
                      ],
                    );
                  },
                );
              },
            ),
          ),
          if (renterSide && (messagesAsync.value?.isEmpty ?? false))
            SizedBox(
              height: 44,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                children: [
                  for (final q in _quickReplies)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ActionChip(label: Text(q), onPressed: () => _send(room, me, q)),
                    ),
                ],
              ),
            ),
          _Composer(
            controller: _controller,
            sending: _sending,
            onSend: () => _send(room, me, _controller.text),
          ),
        ],
      ),
    );
  }
}

class _DayDivider extends StatelessWidget {
  final DateTime day;
  const _DayDivider(this.day);

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        decoration: BoxDecoration(color: scheme.surfaceContainerHighest, borderRadius: BorderRadius.circular(12)),
        child: Text(formatDate(day, pattern: 'EEEE, dd MMM yyyy'), style: Theme.of(context).textTheme.labelSmall),
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  final ChatMessage message;
  final bool mine;
  const _Bubble({required this.message, required this.mine});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final at = DateTime.tryParse(message.createdAt);
    final bg = mine ? scheme.primary : scheme.surfaceContainerHighest;
    final fg = mine ? scheme.onPrimary : scheme.onSurface;
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.78),
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 3),
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(16),
              topRight: const Radius.circular(16),
              bottomLeft: Radius.circular(mine ? 16 : 4),
              bottomRight: Radius.circular(mine ? 4 : 16),
            ),
          ),
          child: Column(
            crossAxisAlignment: mine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
            children: [
              Text(message.text, style: TextStyle(color: fg, height: 1.3)),
              if (at != null) ...[
                const SizedBox(height: 2),
                Text(formatTime(at), style: TextStyle(color: fg.withValues(alpha: 0.7), fontSize: 10)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Composer extends StatelessWidget {
  final TextEditingController controller;
  final bool sending;
  final VoidCallback onSend;
  const _Composer({required this.controller, required this.sending, required this.onSend});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
        decoration: BoxDecoration(
          color: scheme.surface,
          border: Border(top: BorderSide(color: scheme.outlineVariant)),
        ),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                minLines: 1,
                maxLines: 4,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => onSend(),
                decoration: InputDecoration(
                  hintText: 'Tulis pesan…',
                  isDense: true,
                  filled: true,
                  fillColor: scheme.surfaceContainerHighest.withValues(alpha: 0.6),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
                ),
              ),
            ),
            const SizedBox(width: 6),
            IconButton.filled(
              tooltip: 'Kirim',
              onPressed: sending ? null : onSend,
              icon: sending
                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(AppIcons.paperPlaneRight, size: 20),
            ),
          ],
        ),
      ),
    );
  }
}
