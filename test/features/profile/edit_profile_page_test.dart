import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_mcp_test/core/providers.dart';
import 'package:flutter_mcp_test/domain/models/user_profile.dart';
import 'package:flutter_mcp_test/features/profile/presentation/edit_profile_page.dart';

final _testProfile = UserProfile(
  id: _testUserId,
  email: 'test@example.com',
  nickname: 'TestUser',
  avatarUrl: null,
  createdAt: DateTime(2025, 1, 1),
  updatedAt: DateTime(2025, 1, 1),
);

const _testUserId = 'test-user-1';

ProviderContainer _createContainer() {
  return ProviderContainer(
    overrides: [
      currentUserIdProvider.overrideWithValue(_testUserId),
      currentProfileProvider.overrideWith((ref, id) {
        expect(id, _testUserId);
        return _testProfile;
      }),
    ],
  );
}

void main() {
  testWidgets('EditProfilePage displays current nickname field', (tester) async {
    final container = _createContainer();

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          home: EditProfilePage(),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // Should find a TextFormField for nickname
    expect(find.byType(TextFormField), findsOneWidget);
    // Should find save button in AppBar
    expect(find.text('保存'), findsOneWidget);
    // Should find CircleAvatar
    expect(find.byType(CircleAvatar), findsOneWidget);
  });

  testWidgets('EditProfilePage shows validation error for short nickname',
      (tester) async {
    final container = _createContainer();

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          home: EditProfilePage(),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // Clear the field and enter short nickname
    final nicknameField = find.byType(TextFormField);
    await tester.enterText(nicknameField, 'A');

    // Tap save button
    await tester.tap(find.text('保存'));
    await tester.pumpAndSettle();

    expect(find.text('昵称至少2个字符'), findsOneWidget);
  });

  testWidgets('EditProfilePage pre-fills nickname from profile', (tester) async {
    final container = _createContainer();

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          home: EditProfilePage(),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // The text field should be pre-filled with the test profile nickname
    final nicknameField = tester.widget<TextFormField>(find.byType(TextFormField));
    expect(nicknameField.controller?.text, 'TestUser');
  });
}
