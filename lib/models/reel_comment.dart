class ReelComment {
  final int id;
  final String reelId;
  final int? parentId;
  final int userId;
  final String userName;
  final String? avatarUrl;
  final String text;
  final int replyCount;
  final String createdAt;

  ReelComment({
    required this.id,
    required this.reelId,
    this.parentId,
    required this.userId,
    required this.userName,
    this.avatarUrl,
    required this.text,
    required this.replyCount,
    required this.createdAt,
  });

  ReelComment copyWithReplyCount(int count) => ReelComment(
        id: id,
        reelId: reelId,
        parentId: parentId,
        userId: userId,
        userName: userName,
        avatarUrl: avatarUrl,
        text: text,
        replyCount: count,
        createdAt: createdAt,
      );

  factory ReelComment.fromJson(Map<String, dynamic> json) {
    return ReelComment(
      id: json['id'] as int? ?? 0,
      reelId: json['reelId'] as String? ?? '',
      parentId: json['parentId'] as int?,
      userId: json['userId'] as int? ?? 0,
      userName: json['userName'] as String? ?? 'Unknown',
      avatarUrl: json['avatarUrl'] as String?,
      text: json['text'] as String? ?? '',
      replyCount: json['replyCount'] as int? ?? 0,
      createdAt: json['createdAt'] as String? ?? '',
    );
  }

  static List<ReelComment> listFromJson(dynamic data) {
    if (data is List) {
      return data
          .map((e) => ReelComment.fromJson(e as Map<String, dynamic>))
          .toList();
    }
    return [];
  }
}
