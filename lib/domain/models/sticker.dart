enum StickerSourceType { uploaded, collected }

class Sticker {
  final String id;
  final String ownerId;
  final String imageUrl;
  final StickerSourceType sourceType;
  final String? sourceMessageId;
  final DateTime createdAt;

  const Sticker({
    required this.id,
    required this.ownerId,
    required this.imageUrl,
    required this.sourceType,
    this.sourceMessageId,
    required this.createdAt,
  });

  factory Sticker.fromJson(Map<String, dynamic> json) {
    return Sticker(
      id: json['id'] as String,
      ownerId: json['owner_id'] as String,
      imageUrl: json['image_url'] as String,
      sourceType: StickerSourceType.values.firstWhere(
        (e) => e.name == json['source_type'],
      ),
      sourceMessageId: json['source_message_id'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }
}
