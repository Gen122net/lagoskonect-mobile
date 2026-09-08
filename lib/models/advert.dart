class Advert {
  final int id;
  final String title;
  final String? advertiser;
  final String? description;
  final String? ctaLabel;
  final String? ctaUrl;
  final String? imageUrl;
  final List<int>? targetLgaIds;
  final String status;
  final String type;
  final int impressions;
  final int clicks;
  final String? startDate;
  final String? endDate;
  final String createdAt;

  Advert({
    required this.id,
    required this.title,
    this.advertiser,
    this.description,
    this.ctaLabel,
    this.ctaUrl,
    this.imageUrl,
    this.targetLgaIds,
    required this.status,
    required this.type,
    required this.impressions,
    required this.clicks,
    this.startDate,
    this.endDate,
    required this.createdAt,
  });

  factory Advert.fromJson(Map<String, dynamic> json) {
    final target = json['targetLgaIds'];
    return Advert(
      id: json['id'] as int? ?? 0,
      title: json['title'] as String? ?? '',
      advertiser: json['advertiser'] as String?,
      description: json['description'] as String?,
      ctaLabel: json['ctaLabel'] as String?,
      ctaUrl: json['ctaUrl'] as String?,
      imageUrl: json['imageUrl'] as String?,
      targetLgaIds: target is List ? target.map((e) => e as int).toList() : null,
      status: json['status'] as String? ?? 'active',
      type: json['type'] as String? ?? 'banner',
      impressions: json['impressions'] as int? ?? 0,
      clicks: json['clicks'] as int? ?? 0,
      startDate: json['startDate'] as String?,
      endDate: json['endDate'] as String?,
      createdAt: json['createdAt'] as String? ?? '',
    );
  }

  static List<Advert> listFromJson(dynamic data) {
    if (data is List) {
      return data.map((e) => Advert.fromJson(e as Map<String, dynamic>)).toList();
    }
    return [];
  }
}
