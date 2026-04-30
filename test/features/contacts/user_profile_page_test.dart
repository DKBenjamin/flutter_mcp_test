import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:flutter_mcp_test/core/providers.dart';
import 'package:flutter_mcp_test/domain/models/friendship.dart';
import 'package:flutter_mcp_test/domain/models/user_profile.dart';
import 'package:flutter_mcp_test/features/contacts/presentation/user_profile_page.dart';
import 'package:flutter_mcp_test/features/contacts/providers/contacts_providers.dart';

const _testUserId = 'user-1';
const _targetUserId = 'target-1';

final _targetProfile = UserProfile(
  id: _targetUserId,
  email: 'target@example.com',
  nickname: 'TargetUser',
  avatarUrl: null,
  createdAt: DateTime(2025, 4, 1),
  updatedAt: DateTime(2025, 4, 1),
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
  testWidgets('UserProfilePage shows user nickname and email', (tester) async {
    await tester.pumpWidget(
      _buildPage(
        UserProfilePage(userId: _targetUserId),
        overrides: [
          userProfileProvider(_targetUserId).overrideWith(
            (ref) => Future.value(_targetProfile),
          ),
          userFriendshipStatusProvider(_targetUserId).overrideWith(
            (ref) => Future.value(FriendshipStatus.none),
          ),
        ],
      ),
    );

    await tester.pumpAndSettle();
    expect(find.text('TargetUser'), findsWidgets);
    expect(find.text('target@example.com'), findsOneWidget);
  });

  testWidgets('Shows add friend button when no relationship', (tester) async {
    await tester.pumpWidget(
      _buildPage(
        UserProfilePage(userId: _targetUserId),
        overrides: [
          userProfileProvider(_targetUserId).overrideWith(
            (ref) => Future.value(_targetProfile),
          ),
          userFriendshipStatusProvider(_targetUserId).overrideWith(
            (ref) => Future.value(FriendshipStatus.none),
          ),
        ],
      ),
    );

    await tester.pumpAndSettle();
    expect(find.text('添加好友'), findsOneWidget);
  });

  testWidgets('Shows sent request button when already sent', (tester) async {
    await tester.pumpWidget(
      _buildPage(
        UserProfilePage(userId: _targetUserId),
        overrides: [
          userProfileProvider(_targetUserId).overrideWith(
            (ref) => Future.value(_targetProfile),
          ),
          userFriendshipStatusProvider(_targetUserId).overrideWith(
            (ref) => Future.value(FriendshipStatus.pending_sent),
          ),
        ],
      ),
    );

    await tester.pumpAndSettle();
    expect(find.text('已发送申请'), findsOneWidget);
  });

  testWidgets('Shows accept/reject when request received from them',
      (tester) async {
    await tester.pumpWidget(
      _buildPage(
        UserProfilePage(userId: _targetUserId),
        overrides: [
          userProfileProvider(_targetUserId).overrideWith(
            (ref) => Future.value(_targetProfile),
          ),
          userFriendshipStatusProvider(_targetUserId).overrideWith(
            (ref) => Future.value(FriendshipStatus.pending_received),
          ),
        ],
      ),
    );

    await tester.pumpAndSettle();
    expect(find.text('同意'), findsOneWidget);
    expect(find.text('拒绝'), findsOneWidget);
  });

  testWidgets('Shows messaging when already friends', (tester) async {
    await tester.pumpWidget(
      _buildPage(
        UserProfilePage(userId: _targetUserId),
        overrides: [
          userProfileProvider(_targetUserId).overrideWith(
            (ref) => Future.value(_targetProfile),
          ),
          userFriendshipStatusProvider(_targetUserId).overrideWith(
            (ref) => Future.value(FriendshipStatus.accepted),
          ),
        ],
      ),
    );

    await tester.pumpAndSettle();
    expect(find.text('发消息'), findsOneWidget);
    expect(find.text('删除好友'), findsOneWidget);
  });

  testWidgets('Shows loading indicator while profile loads', (tester) async {
    final completer = Completer<UserProfile>();

    await tester.pumpWidget(
      _buildPage(
        UserProfilePage(userId: _targetUserId),
        overrides: [
          userProfileProvider(_targetUserId).overrideWith(
            (ref) => completer.future,
          ),
          userFriendshipStatusProvider(_targetUserId).overrideWith(
            (ref) => Future.value(FriendshipStatus.none),
          ),
        ],
      ),
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    completer.complete(_targetProfile);
  });
}
