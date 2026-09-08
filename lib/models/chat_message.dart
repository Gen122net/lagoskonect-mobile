class ChatMessage {
  final int id;
  final int lgaId;
  final int userId;
  final String userName;
  final String? avatarUrl;
  final String? text;
  final dynamic mediaUrl;
  final dynamic fileUrl;
  final dynamic fileName;
  final dynamic fileSize;
  final Map<String, dynamic> reactions;
  final dynamic replyTo;
  final dynamic reel;
  final String createdAt;

  ChatMessage({
    required this.id,
    required this.lgaId,
    required this.userId,
    required this.userName,
    this.avatarUrl,
    this.text,
    this.mediaUrl,
    this.fileUrl,
    this.fileName,
    this.fileSize,
    required this.reactions,
    this.replyTo,
    this.reel,
    required this.createdAt,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    final reactionsData = json['reactions'];
    Map<String, dynamic> reactionsMap = {};
    if (reactionsData is Map) {
      reactionsMap = Map<String, dynamic>.from(reactionsData);
    }

    return ChatMessage(
      id: json['id'] as int? ?? 0,
      lgaId: json['lgaId'] as int? ?? 0,
      userId: json['userId'] as int? ?? 0,
      userName: json['userName'] as String? ?? 'Unknown',
      avatarUrl: json['avatarUrl'] as String?,
      text: json['text'] as String?,
      mediaUrl: json['mediaUrl'],
      fileUrl: json['fileUrl'],
      fileName: json['fileName'],
      fileSize: json['fileSize'],
      reactions: reactionsMap,
      replyTo: json['replyTo'],
      reel: json['reel'],
      createdAt: json['createdAt'] as String? ?? '',
    );
  }

  static List<ChatMessage> listFromJson(dynamic data) {
    if (data is List) {
      return data
          .map((e) => ChatMessage.fromJson(e as Map<String, dynamic>))
          .toList();
    }
    return [];
  }
}
