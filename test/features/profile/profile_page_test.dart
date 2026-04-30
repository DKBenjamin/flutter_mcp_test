import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_mcp_test/core/providers.dart';
import 'package:flutter_mcp_test/domain/models/user_profile.dart';
import 'package:flutter_mcp_test/features/profile/presentation/profile_page.dart';
import 'package:flutter_mcp_test/features/profile/presentation/edit_profile_page.dart';

const _testUserId = 'test-user-1';

final _testProfile = UserProfile(
  id: _testUserId,
  email: 'test@example.com',
  nickname: 'TestUser',
  avatarUrl: null,
  createdAt: DateTime(2025, 1, 1),
  updatedAt: DateTime(2025, 1, 1),
);

ProviderContainer _createContainer() {
  return ProviderContainer(
    overrides: [
      currentUserIdProvider.overrideWithValue(_testUserId),
      currentProfileProvider.overrideWith((ref, id) => _testProfile),
    ],
  );
}

void main() {
  testWidgets('ProfilePage displays user nickname', (tester) async {
    final container = _createContainer();

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          home: ProfilePage(),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('TestUser'), findsOneWidget);
  });

  testWidgets('ProfilePage displays email', (tester) async {
    final container = _createContainer();

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          home: ProfilePage(),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('test@example.com'), findsOneWidget);
  });

  testWidgets('ProfilePage has edit profile button', (tester) async {
    final container = _createContainer();

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          home: ProfilePage(),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('编辑资料'), findsOneWidget);
  });

  testWidgets('ProfilePage has sign out button', (tester) async {
    final container = _createContainer();

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          home: ProfilePage(),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('退出登录'), findsOneWidget);
  });
}
