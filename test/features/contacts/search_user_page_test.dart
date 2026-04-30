import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:flutter_mcp_test/core/providers.dart';
import 'package:flutter_mcp_test/domain/models/user_profile.dart';
import 'package:flutter_mcp_test/features/contacts/presentation/search_user_page.dart';
import 'package:flutter_mcp_test/features/contacts/providers/contacts_providers.dart';

const _testUserId = 'user-1';

final _searchResult = UserProfile(
  id: 'searched-1',
  email: 'searched@example.com',
  nickname: 'SearchedUser',
  avatarUrl: null,
  createdAt: DateTime(2025, 3, 1),
  updatedAt: DateTime(2025, 3, 1),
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
  testWidgets('SearchUserPage renders email field and search button',
      (tester) async {
    await tester.pumpWidget(
      _buildPage(const SearchUserPage()),
    );

    expect(find.byType(TextFormField), findsOneWidget);
    expect(find.text('搜索'), findsOneWidget);
  });

  testWidgets('SearchUserPage shows email validation error', (tester) async {
    await tester.pumpWidget(
      _buildPage(const SearchUserPage()),
    );

    await tester.tap(find.text('搜索'));
    await tester.pumpAndSettle();

    expect(find.text('请输入邮箱'), findsOneWidget);
  });

  testWidgets('SearchUserPage shows invalid email error', (tester) async {
    await tester.pumpWidget(
      _buildPage(const SearchUserPage()),
    );

    final emailField = find.byType(TextFormField);
    await tester.enterText(emailField, 'not-an-email');
    await tester.tap(find.text('搜索'));
    await tester.pumpAndSettle();

    expect(find.text('请输入有效的邮箱地址'), findsOneWidget);
  });

  testWidgets('SearchUserPage shows result when user found', (tester) async {
    await tester.pumpWidget(
      _buildPage(
        const SearchUserPage(),
        overrides: [
          searchUserProvider('searched@example.com').overrideWith(
            (ref) => Future.value([_searchResult]),
          ),
        ],
      ),
    );

    final emailField = find.byType(TextFormField);
    await tester.enterText(emailField, 'searched@example.com');
    await tester.tap(find.text('搜索'));
    await tester.pumpAndSettle();

    expect(find.text('SearchedUser'), findsOneWidget);
    expect(find.text('添加好友'), findsOneWidget);
  });

  testWidgets('SearchUserPage shows empty state when no user found',
      (tester) async {
    await tester.pumpWidget(
      _buildPage(
        const SearchUserPage(),
        overrides: [
          searchUserProvider('nobody@example.com').overrideWith(
            (ref) => Future.value([]),
          ),
        ],
      ),
    );

    final emailField = find.byType(TextFormField);
    await tester.enterText(emailField, 'nobody@example.com');
    await tester.tap(find.text('搜索'));
    await tester.pumpAndSettle();

    expect(find.text('未找到该用户'), findsOneWidget);
  });
}
