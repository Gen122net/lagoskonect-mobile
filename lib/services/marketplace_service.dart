import '../models/marketplace_listing.dart';
import 'api_client.dart';

class MarketplaceService {
  final ApiClient apiClient;

  MarketplaceService(this.apiClient);

  Future<ApiResponse<PaginatedResult<MarketplaceListing>>> fetchListings({
    int page = 1,
    int perPage = 12,
    String? search,
    String? category,
    String? type, // 'product' | 'service'
    String sort = 'newest',
  }) async {
    final params = <String, String>{
      'page': page.toString(),
      'perPage': perPage.toString(),
      'sort': sort,
    };
    if (search != null && search.isNotEmpty) params['search'] = search;
    if (category != null && category.isNotEmpty) params['category'] = category;
    if (type != null && type.isNotEmpty) params['type'] = type;

    return await apiClient.getPaginatedTyped<MarketplaceListing>(
      '/marketplace/listings',
      (json) => MarketplaceListing.fromJson(json),
      queryParams: params,
      auth: true,
    );
  }

  Future<ApiResponse<MarketplaceListing>> fetchListingBySlug(
      String slug) async {
    return await apiClient.getTyped<MarketplaceListing>(
      '/marketplace/listings/$slug',
      (json) => MarketplaceListing.fromJson(json),
      auth: true,
    );
  }

  /// GET /marketplace/users/:id/listings — a member's active/sold listings.
  /// The server returns a bare list, so reuse the paginated decoder.
  Future<ApiResponse<List<MarketplaceListing>>> fetchUserListings(int userId) async {
    final response = await apiClient.getPaginatedTyped<MarketplaceListing>(
      '/marketplace/users/$userId/listings',
      (json) => MarketplaceListing.fromJson(json),
      auth: true,
    );
    if (response.isSuccess && response.data != null) {
      return ApiResponse.success(response.data!.data);
    }
    return ApiResponse.error(response.error);
  }

  /// Toggles the current user's favorite on a listing. Returns the new state.
  Future<ApiResponse<bool>> toggleFavorite(int listingId) async {
    final response = await apiClient.postTyped<Map<String, dynamic>>(
      '/marketplace/listings/$listingId/favorite',
      (json) => json,
      auth: true,
    );
    if (response.isSuccess && response.data != null) {
      return ApiResponse.success(response.data!['favorite'] as bool? ?? false);
    }
    return ApiResponse.error(response.error);
  }

  Future<ApiResponse<List<MarketplaceReview>>> fetchReviews(
      int listingId) async {
    final response = await apiClient.getTyped<Map<String, dynamic>>(
      '/marketplace/listings/$listingId/reviews',
      (json) => json,
      auth: true,
    );
    if (response.isSuccess && response.data != null) {
      final reviews = (response.data!['reviews'] as List? ?? [])
          .map((e) => MarketplaceReview.fromJson(e as Map<String, dynamic>))
          .toList();
      return ApiResponse.success(reviews);
    }
    return ApiResponse.error(response.error);
  }

  Future<ApiResponse<bool>> submitReview(
    int listingId, {
    required int rating,
    String? comment,
  }) async {
    final response = await apiClient.postTyped<Map<String, dynamic>>(
      '/marketplace/listings/$listingId/reviews',
      (json) => json,
      auth: true,
      body: {
        'rating': rating,
        if (comment != null && comment.isNotEmpty) 'comment': comment,
      },
    );
    if (response.isSuccess) {
      return ApiResponse.success(true);
    }
    return ApiResponse.error(response.error);
  }
}
