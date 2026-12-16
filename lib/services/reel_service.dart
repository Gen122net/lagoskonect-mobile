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

    // getForLGA requires a citizen session to resolve the caller's LGA.
    return await apiClient.getPaginatedTyped<Reel>(
      '/reels',
      (json) => Reel.fromJson(json),
      queryParams: params,
      auth: true,
    );
  }

  Future<ApiResponse<Reel>> fetchReelById(String id) async {
    return await apiClient.getTyped<Reel>(
      '/reels/$id',
      (json) => Reel.fromJson(json),
      auth: true,
    );
  }

  Future<ApiResponse<PaginatedResult<Reel>>> fetchReelsByUser(
    int userId, {
    int page = 1,
    int perPage = 10,
  }) async {
    return await apiClient.getPaginatedTyped<Reel>(
      '/reels/by/$userId',
      (json) => Reel.fromJson(json),
      queryParams: {'page': page.toString(), 'perPage': perPage.toString()},
      auth: true,
    );
  }

  /// POST /reels/:id/like — toggles. Returns the server's truth: whether the
  /// reel is now liked and its new like count.
  Future<ApiResponse<({bool liked, int likes})>> toggleLike(String reelId) async {
    final response = await apiClient.postTyped<Map<String, dynamic>>(
      '/reels/$reelId/like',
      (json) => json,
      auth: true,
      body: {},
    );
    if (response.isSuccess && response.data != null) {
      final d = response.data!;
      return ApiResponse.success((
        liked: d['liked'] as bool? ?? false,
        likes: d['likes'] as int? ?? 0,
      ));
    }
    return ApiResponse.error(response.error);
  }

  Future<ApiResponse<bool>> followReel(String reelId) async {
    final response = await apiClient.postTyped<Map<String, dynamic>>(
      '/reels/$reelId/subscribe',
      (json) => json,
      auth: true,
      body: {},
    );
    return ApiResponse.success(response.isSuccess);
  }

  Future<ApiResponse<bool>> unfollowReel(String reelId) async {
    final response = await apiClient.deleteTyped<Map<String, dynamic>>(
      '/reels/$reelId/subscribe',
      (json) => json,
      auth: true,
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

  /// Replies under one comment, oldest first (GET /reels/:id/comments?parentId=).
  Future<ApiResponse<List<ReelComment>>> fetchReplies(
    String reelId,
    int parentId,
  ) async {
    final response = await apiClient.getPaginatedTyped<ReelComment>(
      '/reels/$reelId/comments',
      (json) => ReelComment.fromJson(json),
      queryParams: {'parentId': parentId.toString(), 'perPage': '50'},
      auth: true,
    );
    if (response.isSuccess && response.data != null) {
      return ApiResponse.success(response.data!.data);
    }
    return ApiResponse.error(response.error);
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

  // No DELETE /reels/:id/comments/:commentId route exists on the server yet —
  // deleting a reel comment isn't implemented server-side.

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
