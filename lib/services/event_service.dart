import '../models/community_event.dart';
import 'api_client.dart';

class EventMeta {
  final List<EventCategory> categories;
  final bool enabled;
  const EventMeta({required this.categories, required this.enabled});
}

class EventService {
  final ApiClient apiClient;

  EventService(this.apiClient);

  /// GET /events — public; upcoming only by default.
  Future<ApiResponse<PaginatedResult<CommunityEvent>>> fetchEvents({
    int page = 1,
    int perPage = 12,
    String? category,
    String? search,
    bool featuredOnly = false,
  }) {
    final params = <String, String>{
      'page': page.toString(),
      'perPage': perPage.toString(),
    };
    if (category != null && category.isNotEmpty) params['category'] = category;
    if (search != null && search.isNotEmpty) params['q'] = search;
    if (featuredOnly) params['featured'] = '1';

    return apiClient.getPaginatedTyped<CommunityEvent>(
      '/events',
      (json) => CommunityEvent.fromJson(json),
      queryParams: params,
      auth: true,
    );
  }

  /// GET /events/meta — category chips with live counts, and whether the
  /// events feature is switched on.
  Future<ApiResponse<EventMeta>> fetchMeta() async {
    final response = await apiClient.getTyped<Map<String, dynamic>>(
      '/events/meta',
      (json) => json,
      auth: true,
    );
    if (response.isSuccess && response.data != null) {
      final d = response.data!;
      return ApiResponse.success(EventMeta(
        categories: (d['categories'] as List? ?? [])
            .map((e) => EventCategory.fromJson(e as Map<String, dynamic>))
            .toList(),
        enabled: d['enabled'] as bool? ?? true,
      ));
    }
    return ApiResponse.error(response.error);
  }

  /// GET /events/:slug — full detail, with highlights and related events.
  Future<ApiResponse<CommunityEvent>> fetchBySlug(String slug) {
    return apiClient.getTyped<CommunityEvent>(
      '/events/$slug',
      (json) => CommunityEvent.fromJson(json),
      auth: true,
    );
  }
}
