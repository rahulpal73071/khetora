import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timeago/timeago.dart' as timeago;

import '../../../../core/network/dio_client.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/empty_state_widget.dart';
import '../../../../core/widgets/error_state_widget.dart';
import '../../../../core/widgets/loading_widget.dart';
import '../../providers/notification_provider.dart';

const _typeIcons = {
  'weather_alert': Icons.cloud_outlined,
  'chat_message': Icons.chat_bubble_outline,
  'listing_update': Icons.campaign_outlined,
  'new_buyer': Icons.person_outline,
  'new_listing_nearby': Icons.location_on_outlined,
  'system': Icons.info_outline,
};

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notificationsAsync = ref.watch(notificationsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          TextButton(
            onPressed: () async {
              await ref.read(notificationRepositoryProvider).markAllRead();
              ref.invalidate(notificationsProvider);
              ref.invalidate(unreadNotificationCountProvider);
            },
            child: const Text('Mark all read'),
          ),
        ],
      ),
      body: notificationsAsync.when(
        loading: () => const LoadingSpinner(),
        error: (error, _) => ErrorStateWidget(message: DioClient.toApiException(error).message, onRetry: () => ref.invalidate(notificationsProvider)),
        data: (notifications) {
          if (notifications.isEmpty) {
            return const EmptyStateWidget(icon: Icons.notifications_none_rounded, title: 'No notifications yet', subtitle: "We'll let you know when something important happens.");
          }
          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(notificationsProvider),
            child: ListView.separated(
              itemCount: notifications.length,
              separatorBuilder: (_, __) => const Divider(height: 1, indent: 72),
              itemBuilder: (context, index) {
                final notification = notifications[index];
                return ListTile(
                  tileColor: notification.isRead ? null : AppColors.primarySurface.withValues(alpha: 0.4),
                  leading: CircleAvatar(
                    backgroundColor: AppColors.primarySurface,
                    child: Icon(_typeIcons[notification.notificationType] ?? Icons.notifications_outlined, color: AppColors.primary),
                  ),
                  title: Text(notification.title, style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text(notification.body, maxLines: 2, overflow: TextOverflow.ellipsis),
                  trailing: Text(timeago.format(notification.createdAt, locale: 'en_short'), style: Theme.of(context).textTheme.bodyMedium),
                  onTap: () async {
                    if (!notification.isRead) {
                      await ref.read(notificationRepositoryProvider).markRead(notification.id);
                      ref.invalidate(notificationsProvider);
                      ref.invalidate(unreadNotificationCountProvider);
                    }
                    // Deep-link into the relevant listing/conversation using notification.data
                    // once the corresponding route mapping is finalized for your app's needs.
                  },
                );
              },
            ),
          );
        },
      ),
    );
  }
}
