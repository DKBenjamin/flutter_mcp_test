import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_mcp_test/domain/models/conversation.dart';

void main() {
  group('ChatService.getConversations', () {
    test('Conversation.fromJson handles server response with last_message fields', () {
      final json = {
        'id': 'conv-1',
        'user1_id': 'user-a',
        'user2_id': 'user-b',
        'created_at': '2025-06-01T10:00:00Z',
        'last_message_content': 'Hi there',
        'last_message_content_type': 'text',
        'last_message_at': '2025-06-01T12:00:00Z',
      };
      final conv = Conversation.fromJson(json);

      expect(conv.id, 'conv-1');
      expect(conv.lastMessageContent, 'Hi there');
      expect(conv.lastMessageContentType, 'text');
      expect(conv.lastMessageAt, DateTime.utc(2025, 6, 1, 12, 0, 0));
    });

    test('Conversation.fromJson handles response without last_message fields', () {
      final json = {
        'id': 'conv-2',
        'user1_id': 'user-c',
        'user2_id': 'user-d',
        'created_at': '2025-05-01T08:00:00Z',
      };
      final conv = Conversation.fromJson(json);

      expect(conv.id, 'conv-2');
      expect(conv.lastMessageContent, isNull);
      expect(conv.getOtherUserId('user-c'), 'user-d');
    });
  });
}
