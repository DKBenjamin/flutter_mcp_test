import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_mcp_test/features/auth/presentation/forgot_password_page.dart';

void main() {
  testWidgets('ForgotPasswordPage renders email field', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: ForgotPasswordPage())),
    );

    await tester.pumpAndSettle();

    expect(find.byType(TextFormField), findsOneWidget);
    expect(find.text('发送重置邮件'), findsOneWidget);
  });

  testWidgets('ForgotPasswordPage shows email validation error',
      (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: ForgotPasswordPage())),
    );

    await tester.pumpAndSettle();

    await tester.tap(find.text('发送重置邮件'));
    await tester.pumpAndSettle();

    expect(find.text('请输入邮箱'), findsOneWidget);
  });

  testWidgets('ForgotPasswordPage shows invalid email error', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: ForgotPasswordPage())),
    );

    await tester.pumpAndSettle();

    final emailField = find.byType(TextFormField);
    await tester.enterText(emailField, 'invalid');

    await tester.tap(find.text('发送重置邮件'));
    await tester.pumpAndSettle();

    expect(find.text('请输入有效的邮箱地址'), findsOneWidget);
  });
}
