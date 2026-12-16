import 'dart:io';
import '../models/challenge.dart';
import 'api_client.dart';

class ChallengeService {
  final ApiClient apiClient;

  ChallengeService(this.apiClient);

  /// GET /challenges/current — this week's challenge, plus my entry and
  /// whether I may enter. `data` comes back null when there is no challenge
  /// to show yet — that's a normal, successful response, not an error.
  Future<ApiResponse<Challenge>> fetchCurrent() async {
    return await apiClient.getTyped<Challenge>(
      '/challenges/current',
      (json) => Challenge.fromJson(json),
      auth: true,
    );
  }

  /// GET /challenge/winners — a bare JSON array; reuse the paginated decoder
  /// purely for its "data is a bare list" handling, same trick as elsewhere
  /// in this codebase (see LgaService, ReferralService).
  Future<ApiResponse<List<ChallengeWinner>>> fetchWinners() async {
    final response = await apiClient.getPaginatedTyped<ChallengeWinner>(
      '/challenge/winners',
      (json) => ChallengeWinner.fromJson(json),
      auth: true,
    );
    if (response.isSuccess && response.data != null) {
      return ApiResponse.success(response.data!.data);
    }
    return ApiResponse.error(response.error);
  }

  Future<ApiResponse<List<ChallengeEntry>>> fetchMine() async {
    final response = await apiClient.getPaginatedTyped<ChallengeEntry>(
      '/challenges/mine',
      (json) => ChallengeEntry.fromJson(json),
      auth: true,
    );
    if (response.isSuccess && response.data != null) {
      return ApiResponse.success(response.data!.data);
    }
    return ApiResponse.error(response.error);
  }

  /// POST /challenges/upload — a single photo or video for an entry.
  /// Returns the hosted {url, type} as a [ChallengeMedia].
  Future<ApiResponse<ChallengeMedia>> uploadMedia(File file) async {
    return await apiClient.uploadTyped<ChallengeMedia>(
      '/challenges/upload',
      (json) => ChallengeMedia.fromJson(json),
      fieldName: 'file',
      file: file,
      auth: true,
    );
  }

  Future<ApiResponse<ChallengeEntry>> submitEntry({
    required int challengeId,
    required String title,
    required String body,
    List<ChallengeMedia> media = const [],
  }) async {
    return await apiClient.postTyped<ChallengeEntry>(
      '/challenges/$challengeId/entry',
      (json) => ChallengeEntry.fromJson(json),
      body: {
        'title': title,
        'body': body,
        'media': media.map((m) => m.toJson()).toList(),
        'declaration': true,
      },
      auth: true,
    );
  }
}
