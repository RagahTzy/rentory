// lib/presentation/notifications/notification_screen.dart
import 'package:flutter/material.dart' hide Notification;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rentory/core/theme/app_icons.dart';
import '../../core/auth/auth_state.dart';
import '../../core/utils/format_utils.dart';
import '../../data/models/notification.dart';
import '../../data/services/rental_hive_service.dart';

class NotificationScreen extends ConsumerStatefulWidget {
  const NotificationScreen({super.key});

  @override
  ConsumerState<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends ConsumerState<NotificationScreen> {
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authStateProvider);
    final userId = authState.maybeWhen(
      authenticated: (user, _) => user.id,
      orElse: () => '', // belum login: bukan data siapa pun (dulu jatuh ke user '16')
    );

    final notificationsAsync = ref.watch(notificationsByUserProvider(userId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifikasi'),
        actions: [
          Consumer(
            builder: (context, ref, child) {
              final unreadCountAsync = ref.watch(unreadNotificationsProvider(userId));
              return unreadCountAsync.when(
                data: (count) => count > 0
                    // Ikon + tooltip: teks panjang dulu mendesak judul (overflow 33 px).
                    ? IconButton(
                        onPressed: _isLoading ? null : _markAllAsRead,
                        icon: const Icon(AppIcons.checkCircle),
                        tooltip: 'Tandai Semua Dibaca',
                      )
                    : const SizedBox.shrink(),
                loading: () => const SizedBox.shrink(),
                error: (_, __) => const SizedBox.shrink(),
              );
            },
          ),
        ],
      ),
      body: notificationsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (notifications) {
          if (notifications.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(AppIcons.bell, size: 64, color: Colors.grey.shade400),
                  const SizedBox(height: 16),
                  Text('Belum ada notifikasi', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 8),
                  Text('Notifikasi akan muncul di sini', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.grey.shade600)),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: notifications.length,
            itemBuilder: (context, index) {
              final notification = notifications[index];
              return _NotificationCard(
                notification: notification,
                onTap: () => _handleNotificationTap(notification),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _markAllAsRead() async {
    final authState = ref.read(authStateProvider);
    final userId = authState.maybeWhen(
      authenticated: (user, _) => user.id,
      orElse: () => '', // belum login: bukan data siapa pun (dulu jatuh ke user '16')
    );

    setState(() => _isLoading = true);
    try {
      await RentalHiveService.markAllAsRead(userId);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Semua notifikasi ditandai dibaca')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _handleNotificationTap(Notification notification) {
    // Mark as read
    if (!notification.isRead) {
      RentalHiveService.markAsRead(notification.id);
    }

    // Navigate based on type
    final referenceId = notification.referenceId;
    final referenceType = notification.referenceType;

    if (referenceId == null || referenceType == null) return;

    switch (referenceType) {
      case 'booking':
        context.push('/booking/$referenceId');
        break;
      case 'rental':
        context.push('/rental/$referenceId');
        break;
      case 'payment':
        context.push('/payment/$referenceId');
        break;
      case 'chat':
        context.push('/chat/$referenceId');
        break;
      case 'review':
        context.push('/review/product/$referenceId'); // or vendor
        break;
      case 'route': // referenceId = path tujuan (notifikasi untuk toko/admin)
        context.push(referenceId);
        break;
    }
  }
}

class _NotificationCard extends StatelessWidget {
  final Notification notification;
  final VoidCallback onTap;

  const _NotificationCard({required this.notification, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final icon = _getIconForType(notification.type);
    final color = _getColorForType(notification.type, theme);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: notification.isRead ? null : theme.colorScheme.primaryContainer.withValues(alpha: 0.3),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            notification.title,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: notification.isRead ? FontWeight.w500 : FontWeight.w700,
                            ),
                          ),
                        ),
                        Text(
                          formatRelativeTime(DateTime.parse(notification.createdAt)),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      notification.body,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurface.withValues(alpha: 0.8),
                      ),
                    ),
                  ],
                ),
              ),
              if (!notification.isRead)
                Container(
                  width: 8,
                  height: 8,
                  margin: const EdgeInsets.only(top: 6),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary,
                    shape: BoxShape.circle,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _getIconForType(String type) {
    switch (type) {
      case 'booking_created':
      case 'booking_confirmed':
      case 'booking_rejected':
        return AppIcons.calendar;
      case 'payment_pending':
      case 'payment_verified':
      case 'payment_rejected':
        return AppIcons.currencyCircleDollar;
      case 'handover_ready':
        return AppIcons.handshake;
      case 'return_ready':
        return AppIcons.arrowsClockwise;
      case 'extension_requested':
        return AppIcons.calendar;
      case 'new_message':
        return AppIcons.chatCircle;
      case 'review_received':
        return AppIcons.starFill;
      default:
        return AppIcons.bell;
    }
  }

  Color _getColorForType(String type, ThemeData theme) {
    switch (type) {
      case 'booking_rejected':
      case 'payment_rejected':
        return Colors.red;
      case 'booking_confirmed':
      case 'payment_verified':
      case 'handover_ready':
      case 'return_ready':
        return Colors.green;
      case 'payment_pending':
      case 'extension_requested':
        return Colors.orange;
      case 'new_message':
        return theme.colorScheme.primary;
      case 'review_received':
        return Colors.amber;
      default:
        return theme.colorScheme.primary;
    }
  }
}

// Providers
final notificationsByUserProvider = FutureProvider.family<List<Notification>, String>((ref, userId) async {
  return RentalHiveService.getNotificationsByUser(userId);
});

final unreadNotificationsProvider = FutureProvider.family<int, String>((ref, userId) async {
  return RentalHiveService.getUnreadCount(userId);
});
