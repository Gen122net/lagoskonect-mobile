import '../models/notification.dart';
import 'api_client.dart';

class NotificationService {
  final ApiClient apiClient;

  NotificationService(this.apiClient);

  Future<ApiResponse<PaginatedResult<AppNotification>>> fetchNotifications({
    int page = 1,
    int perPage = 20,
  }) async {
    return await apiClient.getPaginatedTyped<AppNotification>(
      '/notifications',
      (json) => AppNotification.fromJson(json),
      queryParams: {'page': page.toString(), 'perPage': perPage.toString()},
      auth: true,
    );
  }

  Future<ApiResponse<int>> fetchUnreadCount() async {
    final response = await apiClient.getTyped<Map<String, dynamic>>(
      '/notifications/unread-count',
      (json) => json,
      auth: true,
    );
    if (response.isSuccess && response.data != null) {
      return ApiResponse.success(response.data!['count'] as int? ?? 0);
    }
    return ApiResponse.error(response.error);
  }

  Future<ApiResponse<bool>> markNotificationRead(int id) async {
    final response = await apiClient.patchTyped<Map<String, dynamic>>(
      '/notifications/$id/read',
      (json) => json,
      auth: true,
      body: {},
    );
    return ApiResponse.success(response.isSuccess);
  }

  Future<ApiResponse<bool>> markAllRead() async {
    final response = await apiClient.patchTyped<Map<String, dynamic>>(
      '/notifications/read-all',
      (json) => json,
      auth: true,
      body: {},
    );
    return ApiResponse.success(response.isSuccess);
  }
}
