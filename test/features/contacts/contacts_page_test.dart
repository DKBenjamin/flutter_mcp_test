import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:flutter_mcp_test/core/providers.dart';
import 'package:flutter_mcp_test/domain/models/friend_request.dart';
import 'package:flutter_mcp_test/domain/models/user_profile.dart';
import 'package:flutter_mcp_test/features/contacts/presentation/contacts_page.dart';
import 'package:flutter_mcp_test/features/contacts/providers/contacts_providers.dart';

const _testUserId = 'user-1';

final _friendProfile = UserProfile(
  id: 'friend-1',
  email: 'friend@example.com',
  nickname: 'MyFriend',
  avatarUrl: null,
  createdAt: DateTime(2025, 2, 1),
  updatedAt: DateTime(2025, 2, 1),
);

Widget _buildPage({
  required Widget page,
  List<Override>? overrides,
}) {
  return ProviderScope(
    overrides: [
      authStateProvider.overrideWith((ref) => const Stream<AuthState>.empty()),
      currentUserIdProvider.overrideWithValue(_testUserId),
      ...?overrides,
    ],
    child: MaterialApp(
      home: page,
    ),
  );
}

Widget _buildPageWithRouter({
  required Widget page,
  List<Override>? overrides,
}) {
  return ProviderScope(
    overrides: [
      authStateProvider.overrideWith((ref) => const Stream<AuthState>.empty()),
      currentUserIdProvider.overrideWithValue(_testUserId),
      ...?overrides,
    ],
    child: MaterialApp.router(
      routerConfig: GoRouter(
        initialLocation: '/contacts',
        routes: [
          GoRoute(
            path: '/contacts',
            builder: (_, __) => page,
          ),
          GoRoute(
            path: '/contacts/search',
            builder: (_, __) => const Scaffold(body: Text('SearchUser')),
          ),
          GoRoute(
            path: '/contacts/requests',
            builder: (_, __) => const Scaffold(body: Text('Requests')),
          ),
        ],
      ),
    ),
  );
}

void main() {
  testWidgets('ContactsPage shows loading indicator initially',
      (tester) async {
    final completer = Completer<List<UserProfile>>();

    await tester.pumpWidget(
      _buildPage(
        page: const ContactsPage(),
        overrides: [
          friendsProvider.overrideWith((ref) => completer.future),
        ],
      ),
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    completer.complete([]);
  });

  testWidgets('ContactsPage shows error state on failure', (tester) async {
    await tester.pumpWidget(
      _buildPage(
        page: const ContactsPage(),
        overrides: [
          friendsProvider.overrideWith(
            (ref) => Future.error('Network error'),
          ),
        ],
      ),
    );

    await tester.pumpAndSettle();
    expect(find.text('加载好友列表失败'), findsOneWidget);
  });

  testWidgets('ContactsPage shows empty state when no friends',
      (tester) async {
    await tester.pumpWidget(
      _buildPage(
        page: const ContactsPage(),
        overrides: [
          friendsProvider.overrideWith((ref) => Future.value([])),
        ],
      ),
    );

    await tester.pumpAndSettle();
    expect(find.text('暂无好友'), findsOneWidget);
    expect(find.text('点击右下角添加好友'), findsOneWidget);
  });

  testWidgets('ContactsPage shows friend list with nicknames', (tester) async {
    await tester.pumpWidget(
      _buildPage(
        page: const ContactsPage(),
        overrides: [
          friendsProvider.overrideWith(
            (ref) => Future.value([_friendProfile]),
          ),
        ],
      ),
    );

    await tester.pumpAndSettle();
    expect(find.text('MyFriend'), findsOneWidget);
  });

  testWidgets('ContactsPage has FAB to navigate to search', (tester) async {
    await tester.pumpWidget(
      _buildPageWithRouter(
        page: const ContactsPage(),
        overrides: [
          friendsProvider.overrideWith((ref) => Future.value([])),
        ],
      ),
    );

    await tester.pumpAndSettle();
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    expect(find.text('SearchUser'), findsOneWidget);
  });

  testWidgets('ContactsPage has requests icon in AppBar', (tester) async {
    await tester.pumpWidget(
      _buildPageWithRouter(
        page: const ContactsPage(),
        overrides: [
          friendsProvider.overrideWith((ref) => Future.value([])),
        ],
      ),
    );

    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.notifications_outlined));
    await tester.pumpAndSettle();

    expect(find.text('Requests'), findsOneWidget);
  });

  testWidgets('ContactsPage shows request count badge on notification icon',
      (tester) async {
    final testRequest = FriendRequest(
      id: 'req-1',
      friendProfile: _friendProfile,
      createdAt: DateTime.utc(2025, 6, 1),
    );

    await tester.pumpWidget(
      _buildPage(
        page: const ContactsPage(),
        overrides: [
          friendsProvider.overrideWith((ref) => Future.value([])),
          receivedRequestsProvider.overrideWith(
            (ref) => Future.value([testRequest]),
          ),
        ],
      ),
    );

    await tester.pumpAndSettle();
    // The badge should show "1" when there is 1 pending request
    expect(find.text('1'), findsOneWidget);
  });
}
