import '../models/advert.dart';
import 'api_client.dart';

class AdvertService {
  final ApiClient apiClient;

  AdvertService(this.apiClient);

  Future<ApiResponse<PaginatedResult<Advert>>> fetchPublicAdverts({
    int page = 1,
    int perPage = 10,
  }) async {
    return await apiClient.getPaginatedTyped<Advert>(
      '/adverts/public',
      (json) => Advert.fromJson(json),
      queryParams: {'page': page.toString(), 'perPage': perPage.toString()},
      auth: false,
    );
  }
}
