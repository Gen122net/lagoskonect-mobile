import '../models/dm_conversation.dart';
import 'api_client.dart';

class DmMessage {
  final int id;
  final bool mine;
  final String text;
  final String createdAt;

  const DmMessage({
    required this.id,
    required this.mine,
    required this.text,
    required this.createdAt,
  });

  factory DmMessage.fromJson(Map<String, dynamic> json) {
    return DmMessage(
      id: json['id'] as int? ?? 0,
      mine: json['mine'] as bool? ?? false,
      text: json['text'] as String? ?? '',
      createdAt: json['createdAt'] as String? ?? '',
    );
  }
}

class DmService {
  final ApiClient apiClient;

  DmService(this.apiClient);

  Future<ApiResponse<PaginatedResult<DmConversation>>> fetchConversations() {
    return apiClient.getPaginatedTyped<DmConversation>(
      '/dm/conversations',
      (json) => DmConversation.fromJson(json),
      auth: true,
    );
  }

  /// POST /dm/conversations — opens (or reuses) the private conversation with
  /// another member.
  Future<ApiResponse<DmConversation>> startConversation(int userId) {
    return apiClient.postTyped<DmConversation>(
      '/dm/conversations',
      (json) => DmConversation.fromJson(json),
      body: {'userId': userId},
      auth: true,
    );
  }

  Future<ApiResponse<PaginatedResult<DmMessage>>> fetchMessages(
      int conversationId) {
    return apiClient.getPaginatedTyped<DmMessage>(
      '/dm/conversations/$conversationId/messages',
      (json) => DmMessage.fromJson(json),
      auth: true,
    );
  }

  Future<ApiResponse<DmMessage>> sendMessage({
    required int conversationId,
    required String text,
  }) {
    return apiClient.postTyped<DmMessage>(
      '/dm/conversations/$conversationId/messages',
      (json) => DmMessage.fromJson(json),
      body: {'text': text},
      auth: true,
    );
  }
}
