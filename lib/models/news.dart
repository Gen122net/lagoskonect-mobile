class News {
  final int id;
  final int? lgaId;
  final String? lgaName;
  final bool targetAllLgas;
  final List<int> targetLgaIds;
  final String slug;
  final String title;
  final String summary;
  final String? body;
  final String? imageUrl;
  final List<String> classification;
  final String category;
  final bool breaking;
  final String? sourceUrl;
  final String? sourceName;
  final String status;
  final int views;
  final int likes;
  final int comments;
  final int shares;
  final String? authorName;
  final String? authorAvatarUrl;
  final bool isHeadline;
  final String publishedAt;
  final String createdAt;

  News({
    required this.id,
    this.lgaId,
    this.lgaName,
    required this.targetAllLgas,
    required this.targetLgaIds,
    required this.slug,
    required this.title,
    required this.summary,
    this.body,
    this.imageUrl,
    required this.classification,
    required this.category,
    required this.breaking,
    this.sourceUrl,
    this.sourceName,
    required this.status,
    required this.views,
    this.likes = 0,
    this.comments = 0,
    this.shares = 0,
    this.authorName,
    this.authorAvatarUrl,
    required this.isHeadline,
    required this.publishedAt,
    required this.createdAt,
  });

  factory News.fromJson(Map<String, dynamic> json) {
    final targetLgas = json['targetLgaIds'];
    return News(
      id: json['id'] as int,
      lgaId: json['lgaId'] as int?,
      lgaName: json['lgaName'] as String?,
      targetAllLgas: json['targetAllLGAs'] as bool? ?? false,
      targetLgaIds: targetLgas is List
          ? targetLgas.map((e) => e as int).toList()
          : const [],
      slug: json['slug'] as String? ?? '',
      title: json['title'] as String? ?? '',
      summary: json['summary'] as String? ?? '',
      body: json['body'] as String?,
      imageUrl: json['imageUrl'] as String?,
      classification: (json['classification'] as List? ?? const [])
          .map((e) => e as String)
          .toList(),
      category: json['category'] as String? ?? 'General',
      breaking: json['breaking'] as bool? ?? false,
      sourceUrl: json['sourceUrl'] as String?,
      sourceName: json['sourceName'] as String?,
      status: json['status'] as String? ?? 'active',
      views: json['views'] as int? ?? 0,
      likes: json['likes'] as int? ?? 0,
      comments: json['comments'] as int? ?? 0,
      shares: json['shares'] as int? ?? 0,
      authorName: json['authorName'] as String?,
      authorAvatarUrl: json['authorAvatarUrl'] as String?,
      publishedAt: json['publishedAt'] as String? ?? '',
      isHeadline: json['isHeadline'] as bool? ?? false,
      createdAt: json['createdAt'] as String? ?? '',
    );
  }

  static List<News> listFromJson(dynamic data) {
    if (data is List) {
      return data.map((e) => News.fromJson(e as Map<String, dynamic>)).toList();
    }
    return [];
  }
}
