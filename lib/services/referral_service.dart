import '../models/referral.dart';
import 'api_client.dart';

class ReferralService {
  final ApiClient apiClient;

  ReferralService(this.apiClient);

  Future<ApiResponse<ReferralSummary>> fetchSummary() async {
    return await apiClient.getTyped<ReferralSummary>(
      '/referrals/my-code',
      (json) => ReferralSummary.fromJson(json),
      auth: true,
    );
  }

  Future<ApiResponse<List<ReferralHistoryEntry>>> fetchHistory({
    int page = 1,
    int perPage = 20,
  }) async {
    final response = await apiClient.getPaginatedTyped<ReferralHistoryEntry>(
      '/referrals/my-history',
      (json) => ReferralHistoryEntry.fromJson(json),
      queryParams: {'page': page.toString(), 'perPage': perPage.toString()},
      auth: true,
    );
    if (response.isSuccess && response.data != null) {
      return ApiResponse.success(response.data!.data);
    }
    return ApiResponse.error(response.error);
  }

  Future<ApiResponse<PayoutSummary>> fetchPayoutSummary() async {
    return await apiClient.getTyped<PayoutSummary>(
      '/referrals/payout',
      (json) => PayoutSummary.fromJson(json),
      auth: true,
    );
  }

  Future<ApiResponse<bool>> savePayoutAccount({
    required String bankName,
    required String accountNumber,
    required String accountName,
  }) async {
    final response = await apiClient.putTyped<Map<String, dynamic>>(
      '/referrals/payout-account',
      (json) => json,
      body: {
        'bankName': bankName,
        'accountNumber': accountNumber,
        'accountName': accountName,
      },
      auth: true,
    );
    return ApiResponse.success(response.isSuccess);
  }

  /// Omit [amount] to withdraw the full available balance.
  Future<ApiResponse<bool>> requestWithdrawal({double? amount}) async {
    final response = await apiClient.postTyped<Map<String, dynamic>>(
      '/referrals/withdrawals',
      (json) => json,
      body: amount != null ? {'amount': amount} : {},
      auth: true,
    );
    return ApiResponse.success(response.isSuccess);
  }

  Future<ApiResponse<List<WithdrawalRequest>>> fetchWithdrawalHistory() async {
    // GET /referrals/withdrawals returns a bare `{ "data": [...] }` with no
    // pagination meta — reuse the paginated decoder purely for its "data is
    // a bare list" handling.
    final response = await apiClient.getPaginatedTyped<WithdrawalRequest>(
      '/referrals/withdrawals',
      (json) => WithdrawalRequest.fromJson(json),
      auth: true,
    );
    if (response.isSuccess && response.data != null) {
      return ApiResponse.success(response.data!.data);
    }
    return ApiResponse.error(response.error);
  }

  Future<ApiResponse<bool>> cancelWithdrawal() async {
    final response = await apiClient.deleteTyped<Map<String, dynamic>>(
      '/referrals/withdrawals',
      (json) => json,
      auth: true,
    );
    return ApiResponse.success(response.isSuccess);
  }
}
