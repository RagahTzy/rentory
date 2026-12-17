// lib/presentation/chat/chat_list_screen.dart
//
// Daftar percakapan: sebagai penyewa (dengan toko) dan, jika punya toko,
// sebagai toko (dengan penyewa). Data dari Hive (chat_rooms).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_icons.dart';
import '../../core/utils/format_utils.dart';
import '../../data/models/chat.dart';
import '../shared/ui_kit.dart';
import 'chat_providers.dart';

class ChatListScreen extends ConsumerWidget {
  const ChatListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final meAsync = ref.watch(chatIdentityProvider);
    final roomsAsync = ref.watch(chatRoomsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Chat')),
      body: switch ((meAsync, roomsAsync)) {
        (AsyncData(value: final me?), AsyncData(value: final rooms)) => rooms.isEmpty
            ? EmptyState(
                icon: AppIcons.chatsCircle,
                title: 'Belum ada percakapan',
                subtitle: me.vendor == null
                    ? 'Tekan "Tanya" di halaman barang untuk bertanya ke toko.'
                    : 'Pesan dari penyewa akan muncul di sini.',
                action: me.vendor == null
                    ? FilledButton.icon(
                        onPressed: () => context.go('/home'),
                        icon: const Icon(AppIcons.magnifyingGlass, size: 18),
                        label: const Text('Cari Barang'),
                      )
                    : null,
              )
            : RefreshIndicator(
                onRefresh: () async => invalidateChat(ref),
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: rooms.length,
                  separatorBuilder: (_, _) => const Divider(height: 1, indent: 76),
                  itemBuilder: (context, i) => _RoomTile(room: rooms[i], me: me),
                ),
              ),
        (AsyncError(:final error), _) || (_, AsyncError(:final error)) =>
          Center(child: Text('Gagal memuat chat: $error')),
        (AsyncData(value: null), _) => const Center(child: Text('Silakan login dulu')),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}

class _RoomTile extends StatelessWidget {
  final ChatRoom room;
  final ChatIdentity me;
  const _RoomTile({required this.room, required this.me});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final renterSide = isRenterSide(room, me);
    final unread = unreadFor(room, me);
    final at = DateTime.tryParse(room.lastMessageAt ?? room.createdAt);
    final name = otherName(room, me);

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      leading: InitialAvatar(name, radius: 24, color: renterSide ? scheme.primary : scheme.secondary),
      title: Row(
        children: [
          Expanded(
            child: Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontWeight: unread > 0 ? FontWeight.w700 : FontWeight.w600),
            ),
          ),
          if (at != null)
            Text(
              formatRelativeTime(at),
              style: theme.textTheme.labelSmall?.copyWith(color: unread > 0 ? scheme.primary : scheme.onSurfaceVariant),
            ),
        ],
      ),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Row(
          children: [
            if (me.vendor != null) ...[
              StatusPill(
                label: renterSide ? 'Toko' : 'Penyewa',
                color: renterSide ? scheme.primary : scheme.secondary,
              ),
              const SizedBox(width: 8),
            ],
            Expanded(
              child: Text(
                room.lastMessage ?? 'Belum ada pesan',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: unread > 0 ? scheme.onSurface : scheme.onSurfaceVariant,
                  fontStyle: room.lastMessage == null ? FontStyle.italic : null,
                ),
              ),
            ),
            if (unread > 0) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(color: scheme.primary, borderRadius: BorderRadius.circular(10)),
                child: Text('$unread', style: TextStyle(color: scheme.onPrimary, fontSize: 11, fontWeight: FontWeight.w700)),
              ),
            ],
          ],
        ),
      ),
      onTap: () => context.push('/chat/${room.key}'),
    );
  }
}
