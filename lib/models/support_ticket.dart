/// A customer-support case, as returned by GET /support/tickets and
/// GET /support/tickets/:id (nested under `ticket`).
class SupportTicket {
  final int id;
  final String ref;
  final String subject;
  final String? category;
  final String priority; // p1 | p2 | p3
  final String status; // open | pending | resolved | closed
  final String createdAt;
  final String lastMessageAt;
  final String? resolvedAt;
  final int? messageCount;
  final bool? answered;

  const SupportTicket({
    required this.id,
    required this.ref,
    required this.subject,
    this.category,
    required this.priority,
    required this.status,
    required this.createdAt,
    required this.lastMessageAt,
    this.resolvedAt,
    this.messageCount,
    this.answered,
  });

  /// What the status means to the person waiting, mirrors the web app's
  /// STATUS_TEXT map.
  String get statusLabel {
    switch (status) {
      case 'open':
        return 'With our team';
      case 'pending':
        return 'We have replied';
      case 'resolved':
        return 'Resolved';
      case 'closed':
        return 'Closed';
      default:
        return status;
    }
  }

  factory SupportTicket.fromJson(Map<String, dynamic> json) {
    return SupportTicket(
      id: json['id'] as int? ?? 0,
      ref: json['ref'] as String? ?? '',
      subject: json['subject'] as String? ?? '',
      category: json['category'] as String?,
      priority: json['priority'] as String? ?? 'p3',
      status: json['status'] as String? ?? 'open',
      createdAt: json['createdAt'] as String? ?? '',
      lastMessageAt: json['lastMessageAt'] as String? ?? '',
      resolvedAt: json['resolvedAt'] as String?,
      messageCount: json['messageCount'] as int?,
      answered: json['answered'] as bool?,
    );
  }
}

class SupportMessage {
  final int id;
  final String direction; // in (from member) | out (from Lagos Konect)
  final String authorType;
  final String? authorName;
  final String body;
  final String createdAt;

  const SupportMessage({
    required this.id,
    required this.direction,
    required this.authorType,
    this.authorName,
    required this.body,
    required this.createdAt,
  });

  bool get isFromMember => direction != 'out';

  factory SupportMessage.fromJson(Map<String, dynamic> json) {
    return SupportMessage(
      id: json['id'] as int? ?? 0,
      direction: json['direction'] as String? ?? 'in',
      authorType: json['authorType'] as String? ?? 'user',
      authorName: json['authorName'] as String?,
      body: json['body'] as String? ?? '',
      createdAt: json['createdAt'] as String? ?? '',
    );
  }
}
