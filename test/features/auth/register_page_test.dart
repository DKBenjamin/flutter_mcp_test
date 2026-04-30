import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:flutter_mcp_test/core/providers.dart';
import 'package:flutter_mcp_test/features/auth/presentation/register_page.dart';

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
  testWidgets('RegisterPage renders fields and button', (tester) async {
    await tester.pumpWidget(_buildPage(const RegisterPage()));

    await tester.pumpAndSettle();

    expect(find.byType(TextFormField), findsNWidgets(3));
    expect(find.text('注册'), findsOneWidget);
  });

  testWidgets('RegisterPage shows confirm password mismatch error',
      (tester) async {
    await tester.pumpWidget(_buildPage(const RegisterPage()));

    await tester.pumpAndSettle();

    final emailField = find.byType(TextFormField).at(0);
    final passwordField = find.byType(TextFormField).at(1);
    final confirmField = find.byType(TextFormField).at(2);

    await tester.enterText(emailField, 'test@example.com');
    await tester.enterText(passwordField, '123456');
    await tester.enterText(confirmField, '654321');

    await tester.tap(find.text('注册'));
    await tester.pumpAndSettle();

    expect(find.text('两次密码不一致'), findsOneWidget);
  });

  testWidgets('RegisterPage has login link', (tester) async {
    await tester.pumpWidget(_buildPage(const RegisterPage()));

    await tester.pumpAndSettle();

    expect(find.text('已有账号？去登录'), findsOneWidget);
  });
}
