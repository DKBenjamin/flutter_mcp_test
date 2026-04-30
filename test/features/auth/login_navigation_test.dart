import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:flutter_mcp_test/core/providers.dart';
import 'package:flutter_mcp_test/features/auth/presentation/login_page.dart';

ProviderContainer _createContainer() {
  return ProviderContainer(
    overrides: [
      // Override all auth-related providers to bypass Supabase initialization
      authStateProvider.overrideWith((ref) => const Stream<AuthState>.empty()),
      isAuthenticatedProvider.overrideWithValue(false),
    ],
  );
}

void main() {
  testWidgets('LoginPage validates and submits form', (tester) async {
    final container = _createContainer();

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          home: LoginPage(),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.byType(TextFormField), findsNWidgets(2));
    expect(find.text('登录'), findsOneWidget);

    // Enter email and short password (validation only, no auth call)
    final emailField = find.byType(TextFormField).first;
    await tester.enterText(emailField, 'test@example.com');

    final passwordField = find.byType(TextFormField).last;
    await tester.enterText(passwordField, '12345');

    // Tap login - this should trigger validation error for short password
    await tester.tap(find.text('登录'));
    await tester.pumpAndSettle();

    expect(find.text('密码至少6位'), findsOneWidget);
  });

  testWidgets('LoginPage has navigable forgot password link', (tester) async {
    final container = _createContainer();

    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, __) => const LoginPage(),
        ),
        GoRoute(
          path: '/forgot-password',
          builder: (_, __) => const Scaffold(body: Text('ForgotPassword')),
        ),
      ],
    );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          routerConfig: router,
        ),
      ),
    );

    await tester.pumpAndSettle();

    await tester.tap(find.text('忘记密码？'));
    await tester.pumpAndSettle();

    expect(find.text('ForgotPassword'), findsOneWidget);
  });
}
