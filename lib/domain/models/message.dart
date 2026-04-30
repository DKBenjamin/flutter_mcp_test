enum ContentType { text, image, sticker }

class Message {
  final String id;
  final String conversationId;
  final String senderId;
  final ContentType contentType;
  final String content;
  final DateTime createdAt;

  const Message({
    required this.id,
    required this.conversationId,
    required this.senderId,
    required this.contentType,
    required this.content,
    required this.createdAt,
  });

  factory Message.fromJson(Map<String, dynamic> json) {
    return Message(
      id: json['id'] as String,
      conversationId: json['conversation_id'] as String,
      senderId: json['sender_id'] as String,
      contentType: ContentType.values.firstWhere(
        (e) => e.name == json['content_type'],
      ),
      content: json['content'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  bool get isText => contentType == ContentType.text;
  bool get isImage => contentType == ContentType.image;
  bool get isSticker => contentType == ContentType.sticker;
}
