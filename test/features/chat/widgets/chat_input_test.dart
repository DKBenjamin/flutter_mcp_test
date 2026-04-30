import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_mcp_test/features/chat/presentation/widgets/chat_input.dart';

void main() {
  group('ChatInput', () {
    testWidgets('shows text input and send button', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ChatInput(
              onSend: (text) {},
              onPickImage: () {},
            ),
          ),
        ),
      );

      expect(find.byType(TextField), findsOneWidget);
      expect(find.byIcon(Icons.send), findsOneWidget);
    });

    testWidgets('send button is disabled when text is empty', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ChatInput(
              onSend: (text) {},
              onPickImage: () {},
            ),
          ),
        ),
      );

      final sendButton = tester.widget<IconButton>(
        find.widgetWithIcon(IconButton, Icons.send),
      );
      expect(sendButton.onPressed, isNull);
    });

    testWidgets('typing text enables send button', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ChatInput(
              onSend: (text) {},
              onPickImage: () {},
            ),
          ),
        ),
      );

      await tester.enterText(find.byType(TextField), 'Hello');
      await tester.pump();

      final sendButton = tester.widget<IconButton>(
        find.widgetWithIcon(IconButton, Icons.send),
      );
      expect(sendButton.onPressed, isNotNull);
    });

    testWidgets('tapping send calls onSend with text', (tester) async {
      String? sentText;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ChatInput(
              onSend: (text) => sentText = text,
              onPickImage: () {},
            ),
          ),
        ),
      );

      await tester.enterText(find.byType(TextField), 'Hello');
      await tester.pump();
      await tester.tap(find.byIcon(Icons.send));
      await tester.pump();

      expect(sentText, 'Hello');
    });

    testWidgets('text field is cleared after sending', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ChatInput(
              onSend: (text) {},
              onPickImage: () {},
            ),
          ),
        ),
      );

      await tester.enterText(find.byType(TextField), 'Hello');
      await tester.pump();
      await tester.tap(find.byIcon(Icons.send));
      await tester.pump();

      final textField = tester.widget<TextField>(find.byType(TextField));
      expect(textField.controller?.text, isEmpty);
    });

    testWidgets('has image picker button', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ChatInput(
              onSend: (text) {},
              onPickImage: () {},
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.photo), findsOneWidget);
    });

    testWidgets('image picker calls onPickImage callback', (tester) async {
      bool picked = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ChatInput(
              onSend: (text) {},
              onPickImage: () => picked = true,
            ),
          ),
        ),
      );

      await tester.tap(find.byIcon(Icons.photo));
      expect(picked, isTrue);
    });
  });
}
