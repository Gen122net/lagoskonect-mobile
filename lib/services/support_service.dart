import '../models/support_ticket.dart';
import 'api_client.dart';

class SupportService {
  final ApiClient apiClient;

  SupportService(this.apiClient);

  Future<ApiResponse<List<SupportTicket>>> fetchMyTickets() async {
    final response = await apiClient.getTyped<Map<String, dynamic>>(
      '/support/tickets',
      (json) => json,
      auth: true,
    );
    if (response.isSuccess && response.data != null) {
      final items = (response.data!['items'] as List? ?? [])
          .map((e) => SupportTicket.fromJson(e as Map<String, dynamic>))
          .toList();
      return ApiResponse.success(items);
    }
    return ApiResponse.error(response.error);
  }

  Future<ApiResponse<int>> fetchUnreadCount() async {
    final response = await apiClient.getTyped<Map<String, dynamic>>(
      '/support/unread',
      (json) => json,
      auth: true,
    );
    if (response.isSuccess && response.data != null) {
      return ApiResponse.success(response.data!['count'] as int? ?? 0);
    }
    return ApiResponse.error(response.error);
  }

  /// Returns the human-readable "Thanks — your reference is ..." message on
  /// success, or the server's validation error otherwise.
  Future<ApiResponse<String>> createTicket({
    required String subject,
    required String message,
    String? category,
  }) async {
    final response = await apiClient.postTyped<Map<String, dynamic>>(
      '/support/tickets',
      (json) => json,
      body: {
        'subject': subject,
        'message': message,
        if (category != null && category.isNotEmpty) 'category': category,
      },
      auth: true,
    );
    if (response.isSuccess && response.data != null) {
      return ApiResponse.success(response.data!['message'] as String? ?? 'Sent.');
    }
    return ApiResponse.error(response.error);
  }

  Future<ApiResponse<({SupportTicket ticket, List<SupportMessage> messages})>> fetchTicket(
      int id) async {
    final response = await apiClient.getTyped<Map<String, dynamic>>(
      '/support/tickets/$id',
      (json) => json,
      auth: true,
    );
    if (response.isSuccess && response.data != null) {
      final ticket = SupportTicket.fromJson(
        response.data!['ticket'] as Map<String, dynamic>? ?? {},
      );
      final messages = (response.data!['messages'] as List? ?? [])
          .map((e) => SupportMessage.fromJson(e as Map<String, dynamic>))
          .toList();
      return ApiResponse.success((ticket: ticket, messages: messages));
    }
    return ApiResponse.error(response.error);
  }

  Future<ApiResponse<List<SupportMessage>>> replyToTicket({
    required int id,
    required String message,
  }) async {
    final response = await apiClient.postTyped<Map<String, dynamic>>(
      '/support/tickets/$id/reply',
      (json) => json,
      body: {'message': message},
      auth: true,
    );
    if (response.isSuccess && response.data != null) {
      final messages = (response.data!['messages'] as List? ?? [])
          .map((e) => SupportMessage.fromJson(e as Map<String, dynamic>))
          .toList();
      return ApiResponse.success(messages);
    }
    return ApiResponse.error(response.error);
  }
}
