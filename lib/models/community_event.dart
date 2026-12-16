import 'package:intl/intl.dart';

class EventCategory {
  final String slug;
  final String label;
  final int count;

  const EventCategory({required this.slug, required this.label, required this.count});

  factory EventCategory.fromJson(Map<String, dynamic> json) => EventCategory(
        slug: json['slug'] as String? ?? '',
        label: json['label'] as String? ?? '',
        count: json['count'] as int? ?? 0,
      );
}

class EventHighlight {
  final String icon;
  final String title;
  final String text;

  const EventHighlight({required this.icon, required this.title, required this.text});

  factory EventHighlight.fromJson(Map<String, dynamic> json) => EventHighlight(
        icon: json['icon'] as String? ?? 'star',
        title: json['title'] as String? ?? '',
        text: json['text'] as String? ?? '',
      );
}

/// GET /events, GET /events/:slug. Times are Lagos wall-clock strings.
class CommunityEvent {
  final int id;
  final String slug;
  final String title;
  final String? summary;
  final String category;
  final String categoryLabel;
  final String? imageUrl;
  final String? venue;
  final String? lgaName;
  final String? region;
  final String startsAt;
  final String? endsAt;
  final String? organizer;
  final String? tagline;
  final String? ticketUrl;
  final bool isFree;
  final double? price;
  final bool isFeatured;
  final int goingCount;
  final int? capacity;
  final String? countLabel;
  final int views;

  // Detail-only.
  final String? description;
  final List<EventHighlight> highlights;
  final List<CommunityEvent> related;

  const CommunityEvent({
    required this.id,
    required this.slug,
    required this.title,
    this.summary,
    required this.category,
    required this.categoryLabel,
    this.imageUrl,
    this.venue,
    this.lgaName,
    this.region,
    required this.startsAt,
    this.endsAt,
    this.organizer,
    this.tagline,
    this.ticketUrl,
    required this.isFree,
    this.price,
    required this.isFeatured,
    required this.goingCount,
    this.capacity,
    this.countLabel,
    required this.views,
    this.description,
    this.highlights = const [],
    this.related = const [],
  });

  factory CommunityEvent.fromJson(Map<String, dynamic> json) {
    return CommunityEvent(
      id: json['id'] as int? ?? 0,
      slug: json['slug'] as String? ?? '',
      title: json['title'] as String? ?? '',
      summary: json['summary'] as String?,
      category: json['category'] as String? ?? '',
      categoryLabel: json['categoryLabel'] as String? ?? '',
      imageUrl: json['imageUrl'] as String?,
      venue: json['venue'] as String?,
      lgaName: json['lgaName'] as String?,
      region: json['region'] as String?,
      startsAt: json['startsAt'] as String? ?? '',
      endsAt: json['endsAt'] as String?,
      organizer: json['organizer'] as String?,
      tagline: json['tagline'] as String?,
      ticketUrl: json['ticketUrl'] as String?,
      isFree: json['isFree'] as bool? ?? true,
      price: (json['price'] as num?)?.toDouble(),
      isFeatured: json['isFeatured'] as bool? ?? false,
      goingCount: json['goingCount'] as int? ?? 0,
      capacity: json['capacity'] as int?,
      countLabel: json['countLabel'] as String?,
      views: json['views'] as int? ?? 0,
      description: json['description'] as String?,
      highlights: (json['highlights'] as List? ?? [])
          .map((e) => EventHighlight.fromJson(e as Map<String, dynamic>))
          .toList(),
      related: (json['related'] as List? ?? [])
          .map((e) => CommunityEvent.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  static DateTime? _parseLagos(String? s) {
    if (s == null || s.isEmpty) return null;
    try {
      return DateTime.parse('${s.replaceFirst(' ', 'T')}+01:00');
    } catch (_) {
      return null;
    }
  }

  DateTime? get start => _parseLagos(startsAt);
  DateTime? get end => _parseLagos(endsAt);

  /// "Thu, 19 Aug • 12:00 PM" — always in Lagos time, whatever the phone's zone.
  String get whenLabel {
    final s = start;
    if (s == null) return '';
    final lagos = s.toUtc().add(const Duration(hours: 1));
    return DateFormat('EEE, d MMM • h:mm a').format(lagos);
  }

  /// "₦5,000" or "Free".
  String get priceLabel {
    if (isFree || price == null || price == 0) return 'Free';
    return '₦${NumberFormat('#,##0').format(price)}';
  }

  /// "300+ going" — the admin-written label wins, else the real count.
  String? get goingLabel {
    if (countLabel != null && countLabel!.trim().isNotEmpty) return countLabel;
    if (goingCount > 0) return '$goingCount going';
    return null;
  }
}
