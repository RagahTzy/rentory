// lib/presentation/shared/app_bar_actions.dart
//
// Ikon Chat & Notifikasi di app bar, dengan badge jumlah belum dibaca.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/auth/auth_state.dart';
import '../../core/theme/app_icons.dart';
import '../../data/services/rental_hive_service.dart';
import '../chat/chat_providers.dart';

final unreadNotificationCountProvider = FutureProvider.autoDispose<int>((ref) async {
  final auth = ref.watch(authStateProvider);
  if (auth is! Authenticated) return 0;
  try {
    return await RentalHiveService.getUnreadCount(auth.user.id);
  } catch (_) {
    return 0;
  }
});

class ChatAction extends ConsumerWidget {
  const ChatAction({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(unreadChatCountProvider).value ?? 0;
    return IconButton(
      tooltip: 'Chat',
      onPressed: () async {
        await context.push('/chat');
        ref.invalidate(chatRoomsProvider);
      },
      icon: Badge(isLabelVisible: count > 0, label: Text('$count'), child: const Icon(AppIcons.chatCircle)),
    );
  }
}

class NotificationAction extends ConsumerWidget {
  const NotificationAction({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(unreadNotificationCountProvider).value ?? 0;
    return IconButton(
      tooltip: 'Notifikasi',
      onPressed: () async {
        await context.push('/notifications');
        ref.invalidate(unreadNotificationCountProvider);
      },
      icon: Badge(isLabelVisible: count > 0, label: Text('$count'), child: const Icon(AppIcons.bell)),
    );
  }
}
