class Conversation {
  final String id;
  final String user1Id;
  final String user2Id;
  final DateTime createdAt;
  final String? lastMessageContent;
  final String? lastMessageContentType;
  final DateTime? lastMessageAt;

  const Conversation({
    required this.id,
    required this.user1Id,
    required this.user2Id,
    required this.createdAt,
    this.lastMessageContent,
    this.lastMessageContentType,
    this.lastMessageAt,
  });

  factory Conversation.fromJson(Map<String, dynamic> json) {
    return Conversation(
      id: json['id'] as String,
      user1Id: json['user1_id'] as String,
      user2Id: json['user2_id'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      lastMessageContent: json['last_message_content'] as String?,
      lastMessageContentType: json['last_message_content_type'] as String?,
      lastMessageAt: json['last_message_at'] != null
          ? DateTime.parse(json['last_message_at'] as String)
          : null,
    );
  }

  String getOtherUserId(String currentUserId) {
    return currentUserId == user1Id ? user2Id : user1Id;
  }

  String displayPreview() {
    if (lastMessageContent != null) return lastMessageContent!;
    switch (lastMessageContentType) {
      case 'image':
        return '[图片]';
      case 'sticker':
        return '[表情]';
      default:
        return '';
    }
  }
}
