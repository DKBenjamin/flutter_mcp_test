import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:flutter_mcp_test/core/providers.dart';
import 'package:flutter_mcp_test/domain/models/conversation.dart';
import 'package:flutter_mcp_test/domain/models/user_profile.dart';
import 'package:flutter_mcp_test/features/chat/presentation/chat_list_page.dart';
import 'package:flutter_mcp_test/features/chat/providers/chat_providers.dart';
import 'package:flutter_mcp_test/features/contacts/providers/contacts_providers.dart';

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

final _friendProfile = UserProfile(
  id: 'user-2',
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
      ...?overrides,
    ],
    child: const MaterialApp(home: ChatListPage()),
  );
}

void main() {
  testWidgets('shows loading indicator while loading', (tester) async {
    final completer = Completer<List<Conversation>>();

    await tester.pumpWidget(
      _buildPage(
        overrides: [
          conversationsProvider.overrideWith((ref) => completer.future),
        ],
      ),
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    completer.complete(_conversations);
  });

  testWidgets('shows empty state when no conversations', (tester) async {
    await tester.pumpWidget(
      _buildPage(
        overrides: [
          conversationsProvider.overrideWith((ref) => Future.value([])),
        ],
      ),
    );

    await tester.pumpAndSettle();
    expect(find.text('暂无会话'), findsOneWidget);
  });

  testWidgets('shows conversation list with friend nickname', (tester) async {
    await tester.pumpWidget(
      _buildPage(
        overrides: [
          conversationsProvider.overrideWith((ref) => Future.value(_conversations)),
          userProfileProvider('user-2').overrideWith((ref) => Future.value(_friendProfile)),
        ],
      ),
    );

    await tester.pumpAndSettle();
    expect(find.text('Friend'), findsOneWidget);
    expect(find.text('Hello!'), findsOneWidget);
  });

  testWidgets('shows error state when loading fails', (tester) async {
    await tester.pumpWidget(
      _buildPage(
        overrides: [
          conversationsProvider.overrideWith(
            (ref) => Future.error('Network error'),
          ),
        ],
      ),
    );

    await tester.pumpAndSettle();
    expect(find.text('加载失败'), findsOneWidget);
  });
}
