class Job {
  final int id;
  final String title;
  final String slug;
  final String company;
  final String? location;
  final String? jobType;
  final String? category;
  final String? sourceUrl;
  final String? sourceName;
  final String? excerpt;
  final String? imageUrl;
  final int views;
  final String publishedAt;
  final String? body;

  const Job({
    required this.id,
    required this.title,
    required this.slug,
    required this.company,
    this.location,
    this.jobType,
    this.category,
    this.sourceUrl,
    this.sourceName,
    this.excerpt,
    this.imageUrl,
    required this.views,
    required this.publishedAt,
    this.body,
  });

  factory Job.fromJson(Map<String, dynamic> json) {
    return Job(
      id: json['id'] as int? ?? 0,
      title: json['title'] as String? ?? '',
      slug: json['slug'] as String? ?? '',
      company: json['company'] as String? ?? '',
      location: json['location'] as String?,
      jobType: json['jobType'] as String?,
      category: json['category'] as String?,
      sourceUrl: json['sourceUrl'] as String?,
      sourceName: json['sourceName'] as String?,
      excerpt: json['excerpt'] as String?,
      imageUrl: json['imageUrl'] as String?,
      views: json['views'] as int? ?? 0,
      publishedAt: json['publishedAt'] as String? ?? '',
      body: json['body'] as String?,
    );
  }
}
