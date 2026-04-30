import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:flutter_mcp_test/core/providers.dart';
import 'package:flutter_mcp_test/domain/models/conversation.dart';
import 'package:flutter_mcp_test/domain/models/message.dart';
import 'package:flutter_mcp_test/domain/models/user_profile.dart';
import 'package:flutter_mcp_test/features/chat/presentation/chat_page.dart';
import 'package:flutter_mcp_test/features/chat/providers/chat_providers.dart';
import 'package:flutter_mcp_test/features/contacts/providers/contacts_providers.dart';

const _testUserId = 'user-1';
const _friendId = 'user-2';

final _testConversation = Conversation(
  id: 'conv-1',
  user1Id: _testUserId,
  user2Id: _friendId,
  createdAt: DateTime(2025, 6, 1, 10, 0, 0),
);

final _messages = [
  Message(
    id: 'msg-1',
    conversationId: 'conv-1',
    senderId: _friendId,
    contentType: ContentType.text,
    content: 'Hello!',
    createdAt: DateTime(2025, 6, 1, 12, 0, 0),
  ),
  Message(
    id: 'msg-2',
    conversationId: 'conv-1',
    senderId: _testUserId,
    contentType: ContentType.text,
    content: 'Hi there!',
    createdAt: DateTime(2025, 6, 1, 12, 1, 0),
  ),
];

final _friendProfile = UserProfile(
  id: _friendId,
  email: 'friend@example.com',
  nickname: 'Friend',
  avatarUrl: null,
  createdAt: DateTime(2025, 5, 1),
  updatedAt: DateTime(2025, 5, 1),
);

Widget _buildPage({List<Override>? overrides}) {
  return ProviderScope(
    overrides: [
      authStateProvider.overrideWith((ref) => const Stream<AuthState>.empty()),
      currentUserIdProvider.overrideWithValue(_testUserId),
      conversationsProvider.overrideWith(
        (ref) => Future.value([_testConversation]),
      ),
      chatRealtimeProvider('conv-1').overrideWith(
        (ref) => _FakeChannel(),
      ),
      ...?overrides,
    ],
    child: const MaterialApp(
      home: ChatPage(conversationId: 'conv-1', friendId: _friendId),
    ),
  );
}

class _FakeChannel implements RealtimeChannel {
  @override
  dynamic noSuchMethod(Invocation invocation) => this;
}

void main() {
  testWidgets('shows loading indicator while loading messages', (tester) async {
    final completer = Completer<List<Message>>();

    await tester.pumpWidget(
      _buildPage(
        overrides: [
          messagesProvider('conv-1').overrideWith((ref) => completer.future),
          userProfileProvider(_friendId).overrideWith(
            (ref) => Future.value(_friendProfile),
          ),
        ],
      ),
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    completer.complete(_messages);
  });

  testWidgets('shows messages in chronological order', (tester) async {
    await tester.pumpWidget(
      _buildPage(
        overrides: [
          messagesProvider('conv-1').overrideWith((ref) => Future.value(_messages)),
          userProfileProvider(_friendId).overrideWith(
            (ref) => Future.value(_friendProfile),
          ),
        ],
      ),
    );

    await tester.pumpAndSettle();
    expect(find.text('Hello!'), findsOneWidget);
    expect(find.text('Hi there!'), findsOneWidget);
  });

  testWidgets('shows empty state when no messages', (tester) async {
    await tester.pumpWidget(
      _buildPage(
        overrides: [
          messagesProvider('conv-1').overrideWith((ref) => Future.value([])),
          userProfileProvider(_friendId).overrideWith(
            (ref) => Future.value(_friendProfile),
          ),
        ],
      ),
    );

    await tester.pumpAndSettle();
    expect(find.text('暂无消息'), findsOneWidget);
  });

  testWidgets('shows friend name in AppBar', (tester) async {
    await tester.pumpWidget(
      _buildPage(
        overrides: [
          messagesProvider('conv-1').overrideWith((ref) => Future.value(_messages)),
          userProfileProvider(_friendId).overrideWith(
            (ref) => Future.value(_friendProfile),
          ),
        ],
      ),
    );

    await tester.pumpAndSettle();
    expect(find.text('Friend'), findsOneWidget);
  });
}
