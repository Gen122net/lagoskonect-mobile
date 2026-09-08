class ChatPreview {
  final int id;
  final String name;
  final String region;
  final ChatLastMessage? lastMessage;
  final int unreadCount;

  ChatPreview({
    required this.id,
    required this.name,
    required this.region,
    this.lastMessage,
    required this.unreadCount,
  });

  factory ChatPreview.fromJson(Map<String, dynamic> json) {
    final lm = json['lastMessage'] as Map<String, dynamic>?;
    return ChatPreview(
      id: json['id'] as int? ?? 0,
      name: json['name'] as String? ?? '',
      region: json['region'] as String? ?? 'west',
      lastMessage: lm != null ? ChatLastMessage.fromJson(lm) : null,
      unreadCount: json['unreadCount'] as int? ?? 0,
    );
  }

  static List<ChatPreview> listFromJson(dynamic data) {
    if (data is List) {
      return data
          .map((e) => ChatPreview.fromJson(e as Map<String, dynamic>))
          .toList();
    }
    return [];
  }
}

class ChatLastMessage {
  final String text;
  final String sender;
  final bool isMe;
  final String createdAt;

  ChatLastMessage({
    required this.text,
    required this.sender,
    required this.isMe,
    required this.createdAt,
  });

  factory ChatLastMessage.fromJson(Map<String, dynamic> json) {
    return ChatLastMessage(
      text: json['text'] as String? ?? '',
      sender: json['sender'] as String? ?? '',
      isMe: json['isMe'] as bool? ?? false,
      createdAt: json['createdAt'] as String? ?? '',
    );
  }
}
