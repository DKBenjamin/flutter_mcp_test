import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_mcp_test/domain/models/conversation.dart';

void main() {
  final baseJson = {
    'id': 'conv-1',
    'user1_id': 'user-a',
    'user2_id': 'user-b',
    'created_at': '2025-06-01T10:00:00Z',
  };

  group('Conversation.fromJson', () {
    test('parses basic fields', () {
      final conv = Conversation.fromJson(baseJson);

      expect(conv.id, 'conv-1');
      expect(conv.user1Id, 'user-a');
      expect(conv.user2Id, 'user-b');
      expect(conv.createdAt, DateTime.utc(2025, 6, 1, 10, 0, 0));
      expect(conv.lastMessageContent, isNull);
      expect(conv.lastMessageContentType, isNull);
      expect(conv.lastMessageAt, isNull);
    });

    test('parses optional last message fields when present', () {
      final json = {
        ...baseJson,
        'last_message_content': 'Hello!',
        'last_message_content_type': 'text',
        'last_message_at': '2025-06-01T12:00:00Z',
      };
      final conv = Conversation.fromJson(json);

      expect(conv.lastMessageContent, 'Hello!');
      expect(conv.lastMessageContentType, 'text');
      expect(conv.lastMessageAt, DateTime.utc(2025, 6, 1, 12, 0, 0));
    });
  });

  group('getOtherUserId', () {
    test('returns user2Id when currentUserId equals user1Id', () {
      final conv = Conversation.fromJson(baseJson);
      expect(conv.getOtherUserId('user-a'), 'user-b');
    });

    test('returns user1Id when currentUserId equals user2Id', () {
      final conv = Conversation.fromJson(baseJson);
      expect(conv.getOtherUserId('user-b'), 'user-a');
    });
  });

  group('displayPreview', () {
    test('returns last message content when available', () {
      final conv = Conversation.fromJson({
        ...baseJson,
        'last_message_content': 'See you tomorrow',
      });
      expect(conv.displayPreview(), 'See you tomorrow');
    });

    test('returns [图片] for image content type', () {
      final conv = Conversation.fromJson({
        ...baseJson,
        'last_message_content_type': 'image',
      });
      expect(conv.displayPreview(), '[图片]');
    });

    test('returns [表情] for sticker content type', () {
      final conv = Conversation.fromJson({
        ...baseJson,
        'last_message_content_type': 'sticker',
      });
      expect(conv.displayPreview(), '[表情]');
    });

    test('returns empty string when no last message', () {
      final conv = Conversation.fromJson(baseJson);
      expect(conv.displayPreview(), '');
    });
  });
}
