import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:flutter_mcp_test/core/providers.dart';
import 'package:flutter_mcp_test/domain/models/friend_request.dart';
import 'package:flutter_mcp_test/domain/models/user_profile.dart';
import 'package:flutter_mcp_test/features/contacts/presentation/friend_requests_page.dart';
import 'package:flutter_mcp_test/features/contacts/providers/contacts_providers.dart';

const _testUserId = 'user-1';

final _friendProfile = UserProfile(
  id: 'friend-1',
  email: 'friend@example.com',
  nickname: 'FriendOne',
  avatarUrl: null,
  createdAt: DateTime(2025, 3, 1),
  updatedAt: DateTime(2025, 3, 1),
);

final _receivedRequest = FriendRequest(
  id: 'req-received-1',
  friendProfile: _friendProfile,
  createdAt: DateTime.utc(2025, 6, 1),
);

final _sentRequest = FriendRequest(
  id: 'req-sent-1',
  friendProfile: _friendProfile,
  createdAt: DateTime.utc(2025, 6, 2),
);

Widget _buildPage(Widget page, {List<Override>? overrides}) {
  return ProviderScope(
    overrides: [
      authStateProvider.overrideWith((ref) => const Stream<AuthState>.empty()),
      currentUserIdProvider.overrideWithValue(_testUserId),
      ...?overrides,
    ],
    child: MaterialApp(home: page),
  );
}

void main() {
  testWidgets('FriendRequestsPage has two tabs', (tester) async {
    await tester.pumpWidget(
      _buildPage(
        const FriendRequestsPage(),
        overrides: [
          receivedRequestsProvider.overrideWith((ref) => Future.value([])),
          sentRequestsProvider.overrideWith((ref) => Future.value([])),
        ],
      ),
    );

    await tester.pumpAndSettle();
    expect(find.text('收到的申请'), findsOneWidget);
    expect(find.text('发出的申请'), findsOneWidget);
  });

  testWidgets('Received tab shows empty state', (tester) async {
    await tester.pumpWidget(
      _buildPage(
        const FriendRequestsPage(),
        overrides: [
          receivedRequestsProvider.overrideWith((ref) => Future.value([])),
          sentRequestsProvider.overrideWith((ref) => Future.value([])),
        ],
      ),
    );

    await tester.pumpAndSettle();
    expect(find.text('暂无申请'), findsOneWidget);
  });

  testWidgets('Received tab shows pending requests with accept/reject buttons',
      (tester) async {
    await tester.pumpWidget(
      _buildPage(
        const FriendRequestsPage(),
        overrides: [
          receivedRequestsProvider.overrideWith(
            (ref) => Future.value([_receivedRequest]),
          ),
          sentRequestsProvider.overrideWith((ref) => Future.value([])),
        ],
      ),
    );

    await tester.pumpAndSettle();
    expect(find.text('FriendOne'), findsOneWidget);
    expect(find.text('friend@example.com'), findsOneWidget);
    expect(find.text('同意'), findsOneWidget);
    expect(find.text('拒绝'), findsOneWidget);
  });

  testWidgets('Sent tab shows pending requests with withdraw button',
      (tester) async {
    await tester.pumpWidget(
      _buildPage(
        const FriendRequestsPage(),
        overrides: [
          receivedRequestsProvider.overrideWith((ref) => Future.value([])),
          sentRequestsProvider.overrideWith(
            (ref) => Future.value([_sentRequest]),
          ),
        ],
      ),
    );

    await tester.pumpAndSettle();
    await tester.tap(find.text('发出的申请'));
    await tester.pumpAndSettle();

    expect(find.text('FriendOne'), findsOneWidget);
    expect(find.text('friend@example.com'), findsOneWidget);
    expect(find.text('撤回'), findsOneWidget);
  });

  testWidgets('Accept button triggers accept and shows snackbar',
      (tester) async {
    await tester.pumpWidget(
      _buildPage(
        const FriendRequestsPage(),
        overrides: [
          receivedRequestsProvider.overrideWith(
            (ref) => Future.value([_receivedRequest]),
          ),
          sentRequestsProvider.overrideWith((ref) => Future.value([])),
        ],
      ),
    );

    await tester.pumpAndSettle();
    await tester.tap(find.text('同意'));
    await tester.pumpAndSettle();

    // After accept: should show "操作失败" because the service call fails
    // (no real Supabase). This verifies the error path works.
    expect(find.textContaining('操作失败'), findsOneWidget);
  });

  testWidgets('Reject button triggers reject and shows snackbar',
      (tester) async {
    await tester.pumpWidget(
      _buildPage(
        const FriendRequestsPage(),
        overrides: [
          receivedRequestsProvider.overrideWith(
            (ref) => Future.value([_receivedRequest]),
          ),
          sentRequestsProvider.overrideWith((ref) => Future.value([])),
        ],
      ),
    );

    await tester.pumpAndSettle();
    await tester.tap(find.text('拒绝'));
    await tester.pumpAndSettle();

    expect(find.textContaining('操作失败'), findsOneWidget);
  });

  testWidgets('Withdraw button triggers withdraw and shows snackbar',
      (tester) async {
    await tester.pumpWidget(
      _buildPage(
        const FriendRequestsPage(),
        overrides: [
          receivedRequestsProvider.overrideWith((ref) => Future.value([])),
          sentRequestsProvider.overrideWith(
            (ref) => Future.value([_sentRequest]),
          ),
        ],
      ),
    );

    await tester.pumpAndSettle();
    await tester.tap(find.text('发出的申请'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('撤回'));
    await tester.pumpAndSettle();

    expect(find.textContaining('操作失败'), findsOneWidget);
  });
}
