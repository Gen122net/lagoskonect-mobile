class AppNotification {
  final int id;
  final int userId;
  final String category;
  final String priority;
  final String title;
  final String body;
  final String? actorName;
  final String? actorAvatarUrl;
  final String? linkTo;
  final bool isRead;
  final String createdAt;

  AppNotification({
    required this.id,
    required this.userId,
    required this.category,
    required this.priority,
    required this.title,
    required this.body,
    this.actorName,
    this.actorAvatarUrl,
    this.linkTo,
    required this.isRead,
    required this.createdAt,
  });

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    return AppNotification(
      id: json['id'] as int? ?? 0,
      userId: json['userId'] as int? ?? 0,
      category: json['category'] as String? ?? 'Community',
      priority: json['priority'] as String? ?? 'normal',
      title: json['title'] as String? ?? '',
      body: json['body'] as String? ?? '',
      actorName: json['actorName'] as String?,
      actorAvatarUrl: json['actorAvatarUrl'] as String?,
      linkTo: json['linkTo'] as String?,
      isRead: json['isRead'] as bool? ?? false,
      createdAt: json['createdAt'] as String? ?? '',
    );
  }

  AppNotification copyWithRead(bool read) {
    return AppNotification(
      id: id,
      userId: userId,
      category: category,
      priority: priority,
      title: title,
      body: body,
      actorName: actorName,
      actorAvatarUrl: actorAvatarUrl,
      linkTo: linkTo,
      isRead: read,
      createdAt: createdAt,
    );
  }

  static List<AppNotification> listFromJson(dynamic data) {
    if (data is List) {
      return data
          .map((e) => AppNotification.fromJson(e as Map<String, dynamic>))
          .toList();
    }
    return [];
  }
}
