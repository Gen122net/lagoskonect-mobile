import '../models/chat_message.dart';
import '../models/chat_preview.dart';
import 'api_client.dart';

class ChatService {
  final ApiClient apiClient;

  ChatService(this.apiClient);

  Future<ApiResponse<PaginatedResult<ChatPreview>>> fetchConversations() async {
    // GET /chat/previews returns one row per LGA (not paginated).
    return await apiClient.getPaginatedTyped<ChatPreview>(
      '/chat/previews',
      (json) => ChatPreview.fromJson(json),
      auth: true,
    );
  }

  Future<ApiResponse<PaginatedResult<ChatMessage>>> fetchMessages({
    int? lgaId,
    int page = 1,
    int perPage = 30,
  }) async {
    final params = <String, String>{
      'page': page.toString(),
      'perPage': perPage.toString(),
    };
    if (lgaId != null) params['lgaId'] = lgaId.toString();

    return await apiClient.getPaginatedTyped<ChatMessage>(
      '/chat/messages',
      (json) => ChatMessage.fromJson(json),
      queryParams: params,
      auth: true,
    );
  }

  Future<ApiResponse<ChatMessage>> sendMessage({
    int? lgaId,
    String? text,
    List<int>? mediaBytes,
    String? fileBytes,
    String? fileName,
    int? replyToId,
    String? reelId,
  }) async {
    final body = <String, dynamic>{};
    if (lgaId != null) body['lgaId'] = lgaId;
    if (text != null) body['text'] = text;
    if (replyToId != null) body['replyToId'] = replyToId;
    if (reelId != null) body['reelId'] = reelId;

    return await apiClient.postTyped<ChatMessage>(
      '/chat/messages',
      (json) => ChatMessage.fromJson(json),
      auth: true,
      body: body,
    );
  }

  Future<ApiResponse<int>> fetchOnlineCount(int lgaId) async {
    final response = await apiClient.getTyped<Map<String, dynamic>>(
      '/chat/online-count',
      (json) => json,
      queryParams: {'lgaId': lgaId.toString()},
      auth: true,
    );
    if (response.isSuccess && response.data != null) {
      return ApiResponse.success(response.data!['count'] as int? ?? 0);
    }
    return ApiResponse.error(response.error);
  }

  Future<ApiResponse<bool>> markMessagesRead(int lgaId) async {
    final response = await apiClient.postTyped<Map<String, dynamic>>(
      '/chat/mark-read',
      (json) => json,
      auth: true,
      body: {'lgaId': lgaId},
    );
    return ApiResponse.success(response.isSuccess);
  }

  Future<ApiResponse<bool>> deleteMessage(int messageId) async {
    final response = await apiClient.deleteTyped<Map<String, dynamic>>(
      '/chat/messages/$messageId',
      (json) => json,
      auth: true,
    );
    return ApiResponse.success(response.isSuccess);
  }
}
