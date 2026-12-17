// lib/presentation/chat/chat_providers.dart
//
// Chat penyewa ↔ toko (Hive). Satu percakapan per pasangan toko–penyewa:
// key `toko_<vendorId>_<userId>`. participant1 = penyewa (user ID),
// participant2 = toko (vendor ID) — sisi toko dibaca lewat currentVendorProvider.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/auth/auth_state.dart';
import '../../data/models/chat.dart';
import '../../data/models/vendor.dart';
import '../../data/providers/vendor_providers.dart';
import '../../data/services/platform_service.dart';
import '../../data/services/rental_hive_service.dart';
import '../../data/services/vendor_service.dart';

/// Identitas user saat chat: ID yang dipakai di room (user ID atau vendor ID).
typedef ChatIdentity = ({String userId, String userName, Vendor? vendor});

final chatIdentityProvider = FutureProvider.autoDispose<ChatIdentity?>((ref) async {
  final auth = ref.watch(authStateProvider);
  if (auth is! Authenticated) return null;
  final vendor = await ref.watch(currentVendorProvider.future);
  return (userId: auth.user.id, userName: auth.user.nama, vendor: vendor);
});

/// Semua percakapan milik user (sebagai penyewa) dan tokonya (sebagai toko).
final chatRoomsProvider = FutureProvider.autoDispose<List<ChatRoom>>((ref) async {
  final me = await ref.watch(chatIdentityProvider.future);
  if (me == null) return const [];
  final rooms = <String, ChatRoom>{};
  for (final id in [me.userId, ?me.vendor?.id]) {
    for (final r in await RentalHiveService.getChatRoomsForUser(id)) {
      rooms[r.key] = r;
    }
  }
  DateTime at(ChatRoom r) => DateTime.tryParse(r.lastMessageAt ?? r.createdAt) ?? DateTime(2000);
  return rooms.values.toList()..sort((a, b) => at(b).compareTo(at(a)));
});

final chatRoomProvider = FutureProvider.autoDispose.family<ChatRoom?, String>(
  (ref, key) => RentalHiveService.getChatRoom(key),
);

final chatMessagesProvider = FutureProvider.autoDispose.family<List<ChatMessage>, String>(
  (ref, key) => RentalHiveService.getMessages(key),
);

/// Jumlah pesan belum dibaca (badge ikon chat).
final unreadChatCountProvider = FutureProvider.autoDispose<int>((ref) async {
  final me = await ref.watch(chatIdentityProvider.future);
  if (me == null) return 0;
  final rooms = await ref.watch(chatRoomsProvider.future);
  return rooms.fold<int>(0, (sum, r) => sum + unreadFor(r, me));
});

/// Sisi user di sebuah room: true = penyewa (participant1).
bool isRenterSide(ChatRoom room, ChatIdentity me) => room.participant1Id == me.userId;

int unreadFor(ChatRoom room, ChatIdentity me) =>
    isRenterSide(room, me) ? room.unreadCount1 : (room.participant2Id == me.vendor?.id ? room.unreadCount2 : 0);

/// Nama lawan bicara.
/// Nama lawan bicara. Sisi toko pakai nama toko terbaru (bisa sudah diganti
/// sejak room dibuat); sisi penyewa pakai nama dari buku kontak jika ada.
String otherName(ChatRoom room, ChatIdentity me) {
  if (isRenterSide(room, me)) {
    return VendorService.vendorById(room.participant2Id)?.namaToko ?? room.participant2Name;
  }
  final contact = PlatformService.contactNow(room.participant1Id);
  return contact?.nama ?? room.participant1Name;
}

void invalidateChat(WidgetRef ref, [String? key]) {
  ref.invalidate(chatRoomsProvider);
  if (key != null) {
    ref.invalidate(chatRoomProvider(key));
    ref.invalidate(chatMessagesProvider(key));
  }
}

/// Penyewa → toko: buka (atau buat) percakapan, lalu masuk ruang chat.
Future<void> openChatWithStore(BuildContext context, WidgetRef ref, Vendor vendor) async {
  final auth = ref.read(authStateProvider);
  if (auth is! Authenticated) return;
  final user = auth.user;
  if (vendor.userId == user.id) {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Ini toko milikmu sendiri')));
    return;
  }
  final room = await RentalHiveService.getOrCreateChatRoom(
    type: 'toko',
    referenceId: '${vendor.id}_${user.id}',
    participant1Id: user.id,
    participant2Id: vendor.id,
    participant1Name: user.nama,
    participant2Name: vendor.namaToko,
  );
  invalidateChat(ref);
  if (context.mounted) context.push('/chat/${room.key}');
}

/// Toko → penyewa: buka (atau buat) percakapan dengan penyewa tertentu.
Future<void> openChatWithRenter(BuildContext context, WidgetRef ref, Vendor vendor, String renterId) async {
  final room = await RentalHiveService.getOrCreateChatRoom(
    type: 'toko',
    referenceId: '${vendor.id}_$renterId',
    participant1Id: renterId,
    participant2Id: vendor.id,
    participant1Name: PlatformService.displayName(renterId),
    participant2Name: vendor.namaToko,
  );
  invalidateChat(ref);
  if (context.mounted) context.push('/chat/${room.key}');
}
