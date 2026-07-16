import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/notification_model.dart';
import '../data/repository/notification_repository.dart';

final notificationRepositoryProvider = Provider((ref) => NotificationRepository());

final notificationsProvider = FutureProvider<List<NotificationModel>>((ref) async {
  return ref.watch(notificationRepositoryProvider).fetchNotifications();
});

final unreadNotificationCountProvider = FutureProvider<int>((ref) async {
  return ref.watch(notificationRepositoryProvider).fetchUnreadCount();
});
