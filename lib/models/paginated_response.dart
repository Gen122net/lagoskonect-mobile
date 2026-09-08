class PaginatedResponse<T> {
  final List<T> data;
  final int page;
  final int perPage;
  final int total;
  final int totalPages;
  final bool hasMore;

  PaginatedResponse({
    required this.data,
    required this.page,
    required this.perPage,
    required this.total,
    required this.totalPages,
    required this.hasMore,
  });

  factory PaginatedResponse.fromJson(
    dynamic json,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    final meta = json is Map<String, dynamic> ? json['meta'] as Map<String, dynamic>? : null;
    final data = json is Map<String, dynamic> ? json['data'] : null;

    final List<T> items;
    if (data is List) {
      items = data.map((e) => fromJson(e as Map<String, dynamic>)).toList();
    } else if (data is Map<String, dynamic> && data.values.first is List) {
      items = (data.values.first as List)
          .map((e) => fromJson(e as Map<String, dynamic>))
          .toList();
    } else {
      items = [];
    }

    final page = meta?['page'] as int? ?? 1;
    final perPage = meta?['perPage'] as int? ?? 10;
    final total = meta?['total'] as int? ?? items.length;
    final totalPages = perPage > 0 ? (total / perPage).ceil() : 0;

    return PaginatedResponse<T>(
      data: items,
      page: page,
      perPage: perPage,
      total: total,
      totalPages: totalPages,
      hasMore: items.length >= perPage,
    );
  }
}
