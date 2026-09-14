class DmConversation {
  final int conversationId;
  final DmUser otherUser;
  final DmLastMessage? lastMessage;
  final int unread;
  final bool online;

  const DmConversation({
    required this.conversationId,
    required this.otherUser,
    this.lastMessage,
    required this.unread,
    required this.online,
  });

  factory DmConversation.fromJson(Map<String, dynamic> json) {
    return DmConversation(
      conversationId: json['conversationId'] as int? ?? 0,
      otherUser: DmUser.fromJson(
        json['otherUser'] as Map<String, dynamic>? ?? const {},
      ),
      lastMessage: json['lastMessage'] is Map<String, dynamic>
          ? DmLastMessage.fromJson(json['lastMessage'] as Map<String, dynamic>)
          : null,
      unread: json['unread'] as int? ?? 0,
      online: json['online'] as bool? ?? false,
    );
  }
}

class DmUser {
  final int id;
  final String name;
  final String? username;
  final String? avatarUrl;

  const DmUser({
    required this.id,
    required this.name,
    this.username,
    this.avatarUrl,
  });

  factory DmUser.fromJson(Map<String, dynamic> json) {
    return DmUser(
      id: json['id'] as int? ?? 0,
      name: json['name'] as String? ?? 'User',
      username: json['username'] as String?,
      avatarUrl: json['avatarUrl'] as String?,
    );
  }
}

class DmLastMessage {
  final String text;
  final bool mine;
  final String createdAt;

  const DmLastMessage({
    required this.text,
    required this.mine,
    required this.createdAt,
  });

  factory DmLastMessage.fromJson(Map<String, dynamic> json) {
    return DmLastMessage(
      text: json['text'] as String? ?? '',
      mine: json['mine'] as bool? ?? false,
      createdAt: json['createdAt'] as String? ?? '',
    );
  }
}
