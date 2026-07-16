import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../models/notification_model.dart';

class NotificationRepository {
  final _dio = DioClient().dio;

  Future<List<NotificationModel>> fetchNotifications() async {
    final response = await _dio.get(ApiEndpoints.notifications);
    return (response.data['results'] as List).map((e) => NotificationModel.fromJson(e)).toList();
  }

  Future<int> fetchUnreadCount() async {
    final response = await _dio.get(ApiEndpoints.unreadNotificationCount);
    return response.data['unread_count'] as int;
  }

  Future<void> markRead(int id) => _dio.post(ApiEndpoints.markNotificationRead(id));

  Future<void> markAllRead() => _dio.post(ApiEndpoints.markAllNotificationsRead);
}
