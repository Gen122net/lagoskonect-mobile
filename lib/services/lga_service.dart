import '../models/lga.dart';
import 'api_client.dart';

/// GET /lgas — public, no auth required. Returns all 20 Lagos LGAs in one
/// unpaginated `{ "data": [...] }` response, so this reuses the paginated
/// decoder purely for its "data is a bare list" handling and ignores paging.
class LgaService {
  final ApiClient apiClient;

  LgaService(this.apiClient);

  Future<ApiResponse<List<LGA>>> fetchLgas() async {
    final response = await apiClient.getPaginatedTyped<LGA>(
      '/lgas',
      (json) => LGA.fromJson(json),
      auth: false,
    );
    if (response.isSuccess && response.data != null) {
      return ApiResponse.success(response.data!.data);
    }
    return ApiResponse.error(response.error);
  }
}
