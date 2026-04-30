import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:flutter_mcp_test/core/providers.dart';
import 'package:flutter_mcp_test/features/auth/presentation/login_page.dart';

Widget _buildPage(Widget page) {
  return ProviderScope(
    overrides: [
      authStateProvider.overrideWith((ref) => const Stream<AuthState>.empty()),
      isAuthenticatedProvider.overrideWithValue(false),
    ],
    child: MaterialApp(home: page),
  );
}

void main() {
  testWidgets('LoginPage renders email and password fields', (tester) async {
    await tester.pumpWidget(_buildPage(const LoginPage()));

    await tester.pumpAndSettle();

    expect(find.byType(TextFormField), findsNWidgets(2));
    expect(find.text('登录'), findsOneWidget);
  });

  testWidgets('LoginPage shows email validation error', (tester) async {
    await tester.pumpWidget(_buildPage(const LoginPage()));

    await tester.pumpAndSettle();

    await tester.tap(find.text('登录'));
    await tester.pumpAndSettle();

    expect(find.text('请输入邮箱'), findsOneWidget);
  });

  testWidgets('LoginPage shows invalid email error', (tester) async {
    await tester.pumpWidget(_buildPage(const LoginPage()));

    await tester.pumpAndSettle();

    final emailField = find.byType(TextFormField).first;
    await tester.enterText(emailField, 'not-an-email');

    await tester.tap(find.text('登录'));
    await tester.pumpAndSettle();

    expect(find.text('请输入有效的邮箱地址'), findsOneWidget);
  });

  testWidgets('LoginPage shows password validation error', (tester) async {
    await tester.pumpWidget(_buildPage(const LoginPage()));

    await tester.pumpAndSettle();

    final emailField = find.byType(TextFormField).first;
    await tester.enterText(emailField, 'test@example.com');

    await tester.tap(find.text('登录'));
    await tester.pumpAndSettle();

    expect(find.text('请输入密码'), findsOneWidget);
  });

  testWidgets('LoginPage renders forgot password and register links',
      (tester) async {
    await tester.pumpWidget(_buildPage(const LoginPage()));

    await tester.pumpAndSettle();

    expect(find.text('忘记密码？'), findsOneWidget);
    expect(find.text('没有账号？立即注册'), findsOneWidget);
  });
}
