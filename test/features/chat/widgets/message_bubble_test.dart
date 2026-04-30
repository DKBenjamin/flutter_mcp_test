import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_mcp_test/domain/models/message.dart';
import 'package:flutter_mcp_test/features/chat/presentation/widgets/message_bubble.dart';

void main() {
  group('MessageBubble', () {
    final textMessage = Message(
      id: 'msg-1',
      conversationId: 'conv-1',
      senderId: 'user-1',
      contentType: ContentType.text,
      content: 'Hello World',
      createdAt: DateTime(2025, 6, 1, 12, 0, 0),
    );

    final imageMessage = Message(
      id: 'msg-2',
      conversationId: 'conv-1',
      senderId: 'user-2',
      contentType: ContentType.image,
      content: 'https://example.com/photo.jpg',
      createdAt: DateTime(2025, 6, 1, 12, 1, 0),
    );

    final stickerMessage = Message(
      id: 'msg-3',
      conversationId: 'conv-1',
      senderId: 'user-1',
      contentType: ContentType.sticker,
      content: 'https://example.com/sticker.png',
      createdAt: DateTime(2025, 6, 1, 12, 2, 0),
    );

    testWidgets('renders text message content', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Column(
            children: [
              MessageBubble(message: textMessage, isMine: true),
            ],
          ),
        ),
      );

      expect(find.text('Hello World'), findsOneWidget);
    });

    testWidgets('renders image message with network image', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: MessageBubble(message: imageMessage, isMine: false),
        ),
      );

      expect(find.byType(Image), findsOneWidget);
    });

    testWidgets('renders sticker message as image', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: MessageBubble(message: stickerMessage, isMine: true),
        ),
      );

      expect(find.byType(Image), findsOneWidget);
    });

    testWidgets('sender messages are right-aligned', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: MessageBubble(message: textMessage, isMine: true),
        ),
      );

      final outerRow = tester.widget<Row>(
        find.byType(Row).first,
      );
      expect(outerRow.mainAxisAlignment, MainAxisAlignment.end);
    });

    testWidgets('receiver messages are left-aligned', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: MessageBubble(message: textMessage, isMine: false),
        ),
      );

      final outerRow = tester.widget<Row>(
        find.byType(Row).first,
      );
      expect(outerRow.mainAxisAlignment, MainAxisAlignment.start);
    });
  });
}
