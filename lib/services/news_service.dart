import '../models/news.dart';
import '../models/lga.dart';
import 'api_client.dart';

class NewsService {
  final ApiClient apiClient;

  NewsService(this.apiClient);

  Future<ApiResponse<PaginatedResult<News>>> fetchNews({
    int page = 1,
    int perPage = 10,
    String? search,
    String? category,
    int? lgaId,
    String? sortBy,
  }) async {
    final params = <String, String>{
      'page': page.toString(),
      'perPage': perPage.toString(),
    };
    if (search != null && search.isNotEmpty) params['search'] = search;
    if (category != null && category.isNotEmpty) params['category'] = category;
    if (lgaId != null) params['lgaId'] = lgaId.toString();
    if (sortBy != null && sortBy.isNotEmpty) params['sortBy'] = sortBy;

    return await apiClient.getPaginatedTyped<News>(
      '/news',
      (json) => News.fromJson(json),
      queryParams: params,
      auth: false,
    );
  }

  Future<ApiResponse<News>> fetchNewsById(String slug) async {
    return await apiClient.getTyped<News>(
      '/news/$slug',
      (json) => News.fromJson(json),
      auth: false,
    );
  }

  Future<ApiResponse<News>> fetchNewsBySlug(String slug) async {
    return await apiClient.getTyped<News>(
      '/news/slug/$slug',
      (json) => News.fromJson(json),
      auth: false,
    );
  }

  Future<ApiResponse<PaginatedResult<News>>> fetchNewsByCategory(
    String category, {
    int page = 1,
    int perPage = 10,
  }) async {
    return await apiClient.getPaginatedTyped<News>(
      '/news/category/$category',
      (json) => News.fromJson(json),
      queryParams: {'page': page.toString(), 'perPage': perPage.toString()},
      auth: false,
    );
  }

  Future<ApiResponse<PaginatedResult<News>>> fetchNewsByLga(
    int lgaId, {
    int page = 1,
    int perPage = 10,
  }) async {
    return await apiClient.getPaginatedTyped<News>(
      '/news/lga/$lgaId',
      (json) => News.fromJson(json),
      queryParams: {'page': page.toString(), 'perPage': perPage.toString()},
      auth: false,
    );
  }

  Future<ApiResponse<bool>> likeNews(String newsId) async {
    final response = await apiClient.postTyped<Map<String, dynamic>>(
      '/news/$newsId/like',
      (json) => json,
      auth: true,
      body: {},
    );
    return ApiResponse.success(response.isSuccess);
  }

  Future<ApiResponse<PaginatedResult<News>>> fetchTrendingNews({
    int limit = 5,
  }) async {
    return await apiClient.getPaginatedTyped<News>(
      '/news/trending',
      (json) => News.fromJson(json),
      queryParams: {'limit': limit.toString()},
      auth: false,
    );
  }

  Future<ApiResponse<List<Lga>>> fetchCategories() async {
    final response = await apiClient.getTyped<List<dynamic>>(
      '/news/categories',
      (json) => json['data'],
      auth: false,
    );
    return ApiResponse.success([]);
  }
}
