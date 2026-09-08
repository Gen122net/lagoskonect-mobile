import '../models/reel.dart';
import '../models/reel_comment.dart';
import 'api_client.dart';

class ReelService {
  final ApiClient apiClient;

  ReelService(this.apiClient);

  Future<ApiResponse<PaginatedResult<Reel>>> fetchReels({
    int page = 1,
    int perPage = 10,
    int? lgaId,
    String? category,
  }) async {
    final params = <String, String>{
      'page': page.toString(),
      'perPage': perPage.toString(),
    };
    if (lgaId != null) params['lgaId'] = lgaId.toString();
    if (category != null && category.isNotEmpty) params['category'] = category;

    return await apiClient.getPaginatedTyped<Reel>(
      '/reels',
      (json) => Reel.fromJson(json),
      queryParams: params,
      auth: false,
    );
  }

  Future<ApiResponse<Reel>> fetchReelById(String id) async {
    return await apiClient.getTyped<Reel>(
      '/reels/$id',
      (json) => Reel.fromJson(json),
      auth: false,
    );
  }

  Future<ApiResponse<PaginatedResult<Reel>>> fetchReelsByUser(
    int userId, {
    int page = 1,
    int perPage = 10,
  }) async {
    return await apiClient.getPaginatedTyped<Reel>(
      '/reels/user/$userId',
      (json) => Reel.fromJson(json),
      queryParams: {'page': page.toString(), 'perPage': perPage.toString()},
      auth: false,
    );
  }

  Future<ApiResponse<bool>> likeReel(String reelId) async {
    final response = await apiClient.postTyped<Map<String, dynamic>>(
      '/reels/$reelId/like',
      (json) => json,
      auth: true,
      body: {},
    );
    return ApiResponse.success(response.isSuccess);
  }

  Future<ApiResponse<bool>> followReel(String reelId) async {
    final response = await apiClient.postTyped<Map<String, dynamic>>(
      '/reels/$reelId/follow',
      (json) => json,
      auth: true,
      body: {},
    );
    return ApiResponse.success(response.isSuccess);
  }

  Future<ApiResponse<PaginatedResult<ReelComment>>> fetchComments(
    String reelId, {
    int page = 1,
    int perPage = 20,
  }) async {
    return await apiClient.getPaginatedTyped<ReelComment>(
      '/reels/$reelId/comments',
      (json) => ReelComment.fromJson(json),
      queryParams: {'page': page.toString(), 'perPage': perPage.toString()},
      auth: true,
    );
  }

  Future<ApiResponse<ReelComment>> postComment({
    required String reelId,
    int? parentId,
    required String text,
  }) async {
    final body = <String, dynamic>{'text': text};
    if (parentId != null) body['parentId'] = parentId;

    return await apiClient.postTyped<ReelComment>(
      '/reels/$reelId/comments',
      (json) => ReelComment.fromJson(json),
      auth: true,
      body: body,
    );
  }

  Future<ApiResponse<bool>> deleteComment(String reelId, int commentId) async {
    final response = await apiClient.deleteTyped<Map<String, dynamic>>(
      '/reels/$reelId/comments/$commentId',
      (json) => json,
      auth: true,
    );
    return ApiResponse.success(response.isSuccess);
  }

  Future<ApiResponse<Reel>> uploadReel({
    required List<int> videoBytes,
    required String caption,
    String? location,
    List<int>? thumbnailBytes,
  }) async {
    // Multipart upload would be handled by ApiClient's multipart support
    // This is a placeholder - would need to build MultipartRequest
    throw UnimplementedError('Multipart upload not yet implemented');
  }
}
