import '../models/job.dart';
import 'api_client.dart';

class JobService {
  final ApiClient apiClient;

  JobService(this.apiClient);

  Future<ApiResponse<PaginatedResult<Job>>> fetchJobs({
    int page = 1,
    int perPage = 12,
  }) async {
    return await apiClient.getPaginatedTyped<Job>(
      '/jobs',
      (json) => Job.fromJson(json),
      queryParams: {'page': page.toString(), 'perPage': perPage.toString()},
      auth: true,
    );
  }

  Future<ApiResponse<Job>> fetchJobBySlug(String slug) async {
    return await apiClient.getTyped<Job>(
      '/jobs/$slug',
      (json) => Job.fromJson(json),
      auth: true,
    );
  }
}
