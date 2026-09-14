/// GET /referrals/my-code
class ReferralSummary {
  final String code;
  final String link;
  final int referred;
  final int confirmed;
  final int pending;
  final double rewardAmount;
  final int rewardRate;

  const ReferralSummary({
    required this.code,
    required this.link,
    required this.referred,
    required this.confirmed,
    required this.pending,
    required this.rewardAmount,
    required this.rewardRate,
  });

  factory ReferralSummary.fromJson(Map<String, dynamic> json) {
    return ReferralSummary(
      code: json['code'] as String? ?? json['referralCode'] as String? ?? '',
      link: json['link'] as String? ?? json['referralLink'] as String? ?? '',
      referred: json['referred'] as int? ?? 0,
      confirmed: json['confirmed'] as int? ?? 0,
      pending: json['pending'] as int? ?? 0,
      rewardAmount: (json['rewardAmount'] as num?)?.toDouble() ?? 0,
      rewardRate: json['rewardRate'] as int? ?? 250,
    );
  }
}

class PayoutAccount {
  final String bankName;
  final String accountNumber;
  final String accountName;

  const PayoutAccount({
    required this.bankName,
    required this.accountNumber,
    required this.accountName,
  });

  factory PayoutAccount.fromJson(Map<String, dynamic> json) {
    return PayoutAccount(
      bankName: json['bankName'] as String? ?? '',
      accountNumber: json['accountNumber'] as String? ?? '',
      accountName: json['accountName'] as String? ?? '',
    );
  }
}

/// GET /referrals/payout
class PayoutSummary {
  final double totalEarned;
  final double totalPaid;
  final double pendingAmount;
  final double availableAmount;
  final double minWithdrawal;
  final PayoutAccount? payoutAccount;
  final String? idType;
  final String? idDocumentUrl;
  final WithdrawalRequest? openRequest;

  const PayoutSummary({
    required this.totalEarned,
    required this.totalPaid,
    required this.pendingAmount,
    required this.availableAmount,
    required this.minWithdrawal,
    this.payoutAccount,
    this.idType,
    this.idDocumentUrl,
    this.openRequest,
  });

  factory PayoutSummary.fromJson(Map<String, dynamic> json) {
    final identity = json['identity'] as Map<String, dynamic>?;
    return PayoutSummary(
      totalEarned: (json['totalEarned'] as num?)?.toDouble() ?? 0,
      totalPaid: (json['totalPaid'] as num?)?.toDouble() ?? 0,
      pendingAmount: (json['pendingAmount'] as num?)?.toDouble() ?? 0,
      availableAmount: (json['availableAmount'] as num?)?.toDouble() ?? 0,
      minWithdrawal: (json['minWithdrawal'] as num?)?.toDouble() ?? 2500,
      payoutAccount: json['payoutAccount'] is Map<String, dynamic>
          ? PayoutAccount.fromJson(json['payoutAccount'] as Map<String, dynamic>)
          : null,
      idType: identity?['idType'] as String?,
      idDocumentUrl: identity?['idDocumentUrl'] as String?,
      openRequest: json['openRequest'] is Map<String, dynamic>
          ? WithdrawalRequest.fromJson(json['openRequest'] as Map<String, dynamic>)
          : null,
    );
  }
}

class WithdrawalRequest {
  final int id;
  final double amount;
  final String bankName;
  final String accountNumber;
  final String status; // pending | paid | rejected
  final String? adminNote;
  final String requestedAt;
  final String? processedAt;

  const WithdrawalRequest({
    required this.id,
    required this.amount,
    required this.bankName,
    required this.accountNumber,
    required this.status,
    this.adminNote,
    required this.requestedAt,
    this.processedAt,
  });

  factory WithdrawalRequest.fromJson(Map<String, dynamic> json) {
    return WithdrawalRequest(
      id: json['id'] as int? ?? 0,
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
      bankName: json['bankName'] as String? ?? '',
      accountNumber: json['accountNumber'] as String? ?? '',
      status: json['status'] as String? ?? 'pending',
      adminNote: json['adminNote'] as String?,
      requestedAt: json['requestedAt'] as String? ?? '',
      processedAt: json['processedAt'] as String?,
    );
  }
}

class ReferralHistoryEntry {
  final int userId;
  final String name;
  final String? userName;
  final String joinedAt;
  final String status; // confirmed | pending

  const ReferralHistoryEntry({
    required this.userId,
    required this.name,
    this.userName,
    required this.joinedAt,
    required this.status,
  });

  factory ReferralHistoryEntry.fromJson(Map<String, dynamic> json) {
    return ReferralHistoryEntry(
      userId: json['userId'] as int? ?? 0,
      name: json['name'] as String? ?? '',
      userName: json['userName'] as String?,
      joinedAt: json['joinedAt'] as String? ?? '',
      status: json['status'] as String? ?? 'pending',
    );
  }
}
