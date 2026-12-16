/// GET /users/profile/:username — the limited public view of a member.
class PublicProfile {
  final int? id;
  final String? name;
  final String username;
  final String? avatarUrl;
  final String? lgaName;
  final bool isVerified;
  final bool isPrivate;
  final String? createdAt;
  final int reelCount;
  final int totalLikes;

  const PublicProfile({
    this.id,
    this.name,
    required this.username,
    this.avatarUrl,
    this.lgaName,
    this.isVerified = false,
    this.isPrivate = false,
    this.createdAt,
    this.reelCount = 0,
    this.totalLikes = 0,
  });

  factory PublicProfile.fromJson(Map<String, dynamic> json) {
    return PublicProfile(
      id: json['id'] as int?,
      name: json['name'] as String?,
      username: json['username'] as String? ?? '',
      avatarUrl: json['avatarUrl'] as String?,
      lgaName: json['lgaName'] as String?,
      isVerified: json['isVerified'] as bool? ?? false,
      isPrivate: json['isPrivate'] as bool? ?? false,
      createdAt: json['createdAt'] as String?,
      reelCount: json['reelCount'] as int? ?? 0,
      totalLikes: json['totalLikes'] as int? ?? 0,
    );
  }
}
