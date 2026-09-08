class Reel {
  final String reelId;
  final int? lgaId;
  final String? lgaName;
  final bool targetAllLGAs;
  final bool isAdmin;
  final String? caption;
  final List<String> hashtags;
  final String? videoUrl;
  final String? thumbnailUrl;
  final int duration;
  final int views;
  final int likes;
  final bool isLiked;
  final int shares;
  final int commentCount;
  final int authorId;
  final String? authorName;
  final String? authorHandle;
  final String? authorAvatarUrl;
  final String status;
  final String publishedAt;
  final String createdAt;

  Reel({
    required this.reelId,
    this.lgaId,
    this.lgaName,
    required this.targetAllLGAs,
    required this.isAdmin,
    this.caption,
    required this.hashtags,
    this.videoUrl,
    this.thumbnailUrl,
    required this.duration,
    required this.views,
    required this.likes,
    required this.isLiked,
    required this.shares,
    required this.commentCount,
    required this.authorId,
    this.authorName,
    this.authorHandle,
    this.authorAvatarUrl,
    required this.status,
    required this.publishedAt,
    required this.createdAt,
  });

  factory Reel.fromJson(Map<String, dynamic> json) {
    final hashtagsData = json['hashtags'];
    return Reel(
      reelId: json['reelId'] as String? ?? '',
      lgaId: json['lgaId'] as int?,
      lgaName: json['lgaName'] as String?,
      targetAllLGAs: json['targetAllLGAs'] as bool? ?? false,
      isAdmin: json['isAdmin'] as bool? ?? false,
      caption: json['caption'] as String?,
      hashtags: hashtagsData is List
          ? hashtagsData.map((e) => e as String).toList()
          : const [],
      videoUrl: json['videoUrl'] as String?,
      thumbnailUrl: json['thumbnailUrl'] as String?,
      duration: json['duration'] as int? ?? 0,
      views: json['views'] as int? ?? 0,
      likes: json['likes'] as int? ?? 0,
      isLiked: json['isLiked'] as bool? ?? false,
      shares: json['shares'] as int? ?? 0,
      commentCount: json['commentCount'] as int? ?? 0,
      authorId: json['authorId'] as int? ?? 0,
      authorName: json['authorName'] as String?,
      authorHandle: json['authorHandle'] as String?,
      authorAvatarUrl: json['authorAvatarUrl'] as String?,
      status: json['status'] as String? ?? 'published',
      publishedAt: json['publishedAt'] as String? ?? '',
      createdAt: json['createdAt'] as String? ?? '',
    );
  }

  static List<Reel> listFromJson(dynamic data) {
    if (data is List) {
      return data.map((e) => Reel.fromJson(e as Map<String, dynamic>)).toList();
    }
    return [];
  }
}
