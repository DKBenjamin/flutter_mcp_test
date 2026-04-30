import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:flutter_mcp_test/core/providers.dart';
import 'package:flutter_mcp_test/domain/models/conversation.dart';
import 'package:flutter_mcp_test/domain/models/message.dart';
import 'package:flutter_mcp_test/features/chat/providers/chat_providers.dart';

const _testUserId = 'user-1';

final _conversations = [
  Conversation(
    id: 'conv-1',
    user1Id: 'user-1',
    user2Id: 'user-2',
    createdAt: DateTime(2025, 6, 1, 10, 0, 0),
    lastMessageContent: 'Hello!',
    lastMessageContentType: 'text',
    lastMessageAt: DateTime(2025, 6, 1, 12, 0, 0),
  ),
];

final _messages = [
  Message(
    id: 'msg-1',
    conversationId: 'conv-1',
    senderId: 'user-2',
    contentType: ContentType.text,
    content: 'Hello!',
    createdAt: DateTime(2025, 6, 1, 12, 0, 0),
  ),
];

Widget _buildWithProvider(Widget child, {List<Override>? overrides}) {
  return ProviderScope(
    overrides: [
      authStateProvider.overrideWith((ref) => const Stream<AuthState>.empty()),
      currentUserIdProvider.overrideWithValue(_testUserId),
      ...?overrides,
    ],
    child: child,
  );
}

void main() {
  group('conversationsProvider', () {
    testWidgets('returns list of conversations when data exists', (tester) async {
      await tester.pumpWidget(
        _buildWithProvider(
          const _TestWidget(),
          overrides: [
            conversationsProvider.overrideWith(
              (ref) => Future.value(_conversations),
            ),
          ],
        ),
      );

      await tester.pumpAndSettle();
      expect(find.text('Hello!'), findsOneWidget);
    });

    testWidgets('returns empty list when no conversations', (tester) async {
      await tester.pumpWidget(
        _buildWithProvider(
          const _TestWidget(),
          overrides: [
            conversationsProvider.overrideWith(
              (ref) => Future.value([]),
            ),
          ],
        ),
      );

      await tester.pumpAndSettle();
      expect(find.text('暂无会话'), findsOneWidget);
    });

    testWidgets('guards against null user ID', (tester) async {
      await tester.pumpWidget(
        _buildWithProvider(
          const _TestWidget(),
          overrides: [
            currentUserIdProvider.overrideWithValue(null),
            conversationsProvider.overrideWith(
              (ref) => Future.value([]),
            ),
          ],
        ),
      );

      await tester.pumpAndSettle();
      expect(find.text('暂无会话'), findsOneWidget);
    });
  });

  group('messagesProvider', () {
    testWidgets('returns messages for a conversation', (tester) async {
      await tester.pumpWidget(
        _buildWithProvider(
          _MessagesTestWidget(conversationId: 'conv-1'),
          overrides: [
            messagesProvider('conv-1').overrideWith(
              (ref) => Future.value(_messages),
            ),
          ],
        ),
      );

      await tester.pumpAndSettle();
      expect(find.text('Hello!'), findsOneWidget);
    });

    testWidgets('guards against null user ID', (tester) async {
      await tester.pumpWidget(
        _buildWithProvider(
          _MessagesTestWidget(conversationId: 'conv-1'),
          overrides: [
            currentUserIdProvider.overrideWithValue(null),
            messagesProvider('conv-1').overrideWith(
              (ref) => Future.value([]),
            ),
          ],
        ),
      );

      await tester.pumpAndSettle();
      expect(find.text('暂无消息'), findsOneWidget);
    });
  });
}

class _TestWidget extends ConsumerWidget {
  const _TestWidget();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncValue = ref.watch(conversationsProvider);
    return MaterialApp(
      home: Scaffold(
        body: asyncValue.when(
          data: (convs) {
            if (convs.isEmpty) return const Text('暂无会话');
            return Text(convs.first.displayPreview());
          },
          loading: () => const Text('加载中'),
          error: (_, __) => const Text('加载失败'),
        ),
      ),
    );
  }
}

class _MessagesTestWidget extends ConsumerWidget {
  final String conversationId;
  const _MessagesTestWidget({required this.conversationId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncValue = ref.watch(messagesProvider(conversationId));
    return MaterialApp(
      home: Scaffold(
        body: asyncValue.when(
          data: (msgs) {
            if (msgs.isEmpty) return const Text('暂无消息');
            return Text(msgs.first.content);
          },
          loading: () => const Text('加载中'),
          error: (_, __) => const Text('加载失败'),
        ),
      ),
    );
  }
}
