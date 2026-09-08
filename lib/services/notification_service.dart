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

  Future<ApiResponse<bool>> deleteNotification(int id) async {
    final response = await apiClient.deleteTyped<Map<String, dynamic>>(
      '/notifications/$id',
      (json) => json,
      auth: true,
    );
    return ApiResponse.success(response.isSuccess);
  }
}
