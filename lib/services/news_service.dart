import '../models/news.dart';
import 'api_client.dart';

// Matches the server's actual routes (server/index.php):
//   GET /news          — getForLGA, requires a citizen session
//   GET /news/:slug     — getBySlug, requires a citizen session
// There is no category/lga/trending/like endpoint for news on the server —
// filter by passing `category`/`lgaId` to fetchNews() instead.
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
      auth: true,
    );
  }

  Future<ApiResponse<News>> fetchNewsById(String slug) async {
    return await apiClient.getTyped<News>(
      '/news/$slug',
      (json) => News.fromJson(json),
      auth: true,
    );
  }
}
