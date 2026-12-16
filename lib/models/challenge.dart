class ChallengeCriterion {
  final String key;
  final String label;
  final int max;

  const ChallengeCriterion({required this.key, required this.label, required this.max});

  factory ChallengeCriterion.fromJson(Map<String, dynamic> json) {
    return ChallengeCriterion(
      key: json['key'] as String? ?? '',
      label: json['label'] as String? ?? '',
      max: json['max'] as int? ?? 0,
    );
  }
}

class ChallengeMedia {
  final String url;
  final String type; // photo | video

  const ChallengeMedia({required this.url, required this.type});

  factory ChallengeMedia.fromJson(Map<String, dynamic> json) {
    return ChallengeMedia(
      url: json['url'] as String? ?? '',
      type: json['type'] as String? ?? 'photo',
    );
  }

  Map<String, dynamic> toJson() => {'url': url, 'type': type};
}

/// GET /challenges/current — this week's ₦50K Weekly Skill Challenge.
class Challenge {
  final int id;
  final String weekCode;
  final String title;
  final String question;
  final String? brief;
  final String format; // text | photo | text_photo | video
  final String formatLabel;
  final bool openToEntries;
  final int wordMin;
  final int wordLimit;
  final int photoLimit;
  final int videoSeconds;
  final double prizeAmount;
  final String? coverUrl;
  final String opensAt;
  final String closesAt;
  final String status; // published | judging | announced | cancelled
  final bool isOpen;
  final List<ChallengeCriterion> criteria;
  final int criteriaTotal;
  final String? announcedAt;
  final int entryCount;

  // Only present on GET /challenges/current (the citizen-scoped variant).
  final bool? canEnter;
  final String? blockReason;
  final ChallengeEntry? myEntry;

  const Challenge({
    required this.id,
    required this.weekCode,
    required this.title,
    required this.question,
    this.brief,
    required this.format,
    required this.formatLabel,
    required this.openToEntries,
    required this.wordMin,
    required this.wordLimit,
    required this.photoLimit,
    required this.videoSeconds,
    required this.prizeAmount,
    this.coverUrl,
    required this.opensAt,
    required this.closesAt,
    required this.status,
    required this.isOpen,
    required this.criteria,
    required this.criteriaTotal,
    this.announcedAt,
    required this.entryCount,
    this.canEnter,
    this.blockReason,
    this.myEntry,
  });

  bool get wantsText => format == 'text' || format == 'text_photo';
  bool get wantsMedia => format != 'text';
  /// 'photo' and 'video' formats require an attachment; the app can't yet
  /// pick/upload files, so those weeks can't be entered here.
  bool get requiresMediaUpload => format == 'photo' || format == 'video';

  factory Challenge.fromJson(Map<String, dynamic> json) {
    return Challenge(
      id: json['id'] as int? ?? 0,
      weekCode: json['weekCode'] as String? ?? '',
      title: json['title'] as String? ?? '',
      question: json['question'] as String? ?? '',
      brief: json['brief'] as String?,
      format: json['format'] as String? ?? 'text',
      formatLabel: json['formatLabel'] as String? ?? 'Written entry',
      openToEntries: json['openToEntries'] as bool? ?? false,
      wordMin: json['wordMin'] as int? ?? 0,
      wordLimit: json['wordLimit'] as int? ?? 0,
      photoLimit: json['photoLimit'] as int? ?? 0,
      videoSeconds: json['videoSeconds'] as int? ?? 0,
      prizeAmount: (json['prizeAmount'] as num?)?.toDouble() ?? 0,
      coverUrl: json['coverUrl'] as String?,
      opensAt: json['opensAt'] as String? ?? '',
      closesAt: json['closesAt'] as String? ?? '',
      status: json['status'] as String? ?? 'published',
      isOpen: json['isOpen'] as bool? ?? false,
      criteria: (json['criteria'] as List? ?? [])
          .map((e) => ChallengeCriterion.fromJson(e as Map<String, dynamic>))
          .toList(),
      criteriaTotal: json['criteriaTotal'] as int? ?? 100,
      announcedAt: json['announcedAt'] as String?,
      entryCount: json['entryCount'] as int? ?? 0,
      canEnter: json['canEnter'] as bool?,
      blockReason: json['blockReason'] as String?,
      myEntry: json['myEntry'] is Map<String, dynamic>
          ? ChallengeEntry.fromJson(json['myEntry'] as Map<String, dynamic>)
          : null,
    );
  }
}

/// An entry as its author sees it — returned nested in [Challenge.myEntry],
/// from POST /challenges/:id/entry, and (with extra fields) from
/// GET /challenges/mine.
class ChallengeEntry {
  final int id;
  final String refCode;
  final String? title;
  final String? body;
  final List<ChallengeMedia> media;
  final int wordCount;
  final String status;
  final String? note;
  final String submittedAt;
  final double? score;
  final bool? scored;

  // Only present in the GET /challenges/mine list.
  final String? challengeTitle;
  final String? weekCode;
  final String? challengeStatus;
  final String? closesAt;
  final bool? won;

  const ChallengeEntry({
    required this.id,
    required this.refCode,
    this.title,
    this.body,
    this.media = const [],
    required this.wordCount,
    required this.status,
    this.note,
    required this.submittedAt,
    this.score,
    this.scored,
    this.challengeTitle,
    this.weekCode,
    this.challengeStatus,
    this.closesAt,
    this.won,
  });

  factory ChallengeEntry.fromJson(Map<String, dynamic> json) {
    return ChallengeEntry(
      id: json['id'] as int? ?? 0,
      refCode: json['refCode'] as String? ?? '',
      title: json['title'] as String?,
      body: json['body'] as String?,
      media: (json['media'] as List? ?? [])
          .map((e) => ChallengeMedia.fromJson(e as Map<String, dynamic>))
          .toList(),
      wordCount: json['wordCount'] as int? ?? 0,
      status: json['status'] as String? ?? 'submitted',
      note: json['note'] as String?,
      submittedAt: json['submittedAt'] as String? ?? '',
      score: (json['score'] as num?)?.toDouble(),
      scored: json['scored'] as bool?,
      challengeTitle: json['challengeTitle'] as String?,
      weekCode: json['weekCode'] as String?,
      challengeStatus: json['challengeStatus'] as String?,
      closesAt: json['closesAt'] as String?,
      won: json['won'] as bool?,
    );
  }
}

/// GET /challenge/winners
class ChallengeWinner {
  final String weekCode;
  final String title;
  final String question;
  final double prizeAmount;
  final String? announcedAt;
  final String? note;
  final double? score;
  final String? entryTitle;
  final String? winnerUsername;
  final String? winnerFirstName;
  final String? winnerAvatarUrl;
  final String? winnerLgaName;
  final List<ChallengeMedia> media;
  final String excerpt;

  const ChallengeWinner({
    required this.weekCode,
    required this.title,
    required this.question,
    required this.prizeAmount,
    this.announcedAt,
    this.note,
    this.score,
    this.entryTitle,
    this.winnerUsername,
    this.winnerFirstName,
    this.winnerAvatarUrl,
    this.winnerLgaName,
    this.media = const [],
    required this.excerpt,
  });

  factory ChallengeWinner.fromJson(Map<String, dynamic> json) {
    final winner = json['winner'] as Map<String, dynamic>? ?? const {};
    return ChallengeWinner(
      weekCode: json['weekCode'] as String? ?? '',
      title: json['title'] as String? ?? '',
      question: json['question'] as String? ?? '',
      prizeAmount: (json['prizeAmount'] as num?)?.toDouble() ?? 0,
      announcedAt: json['announcedAt'] as String?,
      note: json['note'] as String?,
      score: (json['score'] as num?)?.toDouble(),
      entryTitle: json['entryTitle'] as String?,
      winnerUsername: winner['username'] as String?,
      winnerFirstName: winner['firstName'] as String?,
      winnerAvatarUrl: winner['avatarUrl'] as String?,
      winnerLgaName: winner['lgaName'] as String?,
      media: (json['media'] as List? ?? [])
          .map((e) => ChallengeMedia.fromJson(e as Map<String, dynamic>))
          .toList(),
      excerpt: json['excerpt'] as String? ?? '',
    );
  }
}
