import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_mcp_test/core/providers.dart';
import 'package:flutter_mcp_test/core/theme/app_theme.dart';
import 'package:flutter_mcp_test/features/auth/presentation/login_page.dart';
import 'package:flutter_mcp_test/features/auth/presentation/register_page.dart';
import 'package:flutter_mcp_test/features/auth/presentation/forgot_password_page.dart';
import 'package:flutter_mcp_test/features/chat/presentation/chat_list_page.dart';
import 'package:flutter_mcp_test/features/chat/presentation/chat_page.dart';
import 'package:flutter_mcp_test/features/contacts/presentation/contacts_page.dart';
import 'package:flutter_mcp_test/features/contacts/presentation/friend_requests_page.dart';
import 'package:flutter_mcp_test/features/contacts/presentation/search_user_page.dart';
import 'package:flutter_mcp_test/features/contacts/presentation/user_profile_page.dart';
import 'package:flutter_mcp_test/features/profile/presentation/profile_page.dart';
import 'package:flutter_mcp_test/features/profile/presentation/edit_profile_page.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorKey = GlobalKey<NavigatorState>();

GoRouter _createRouter(Ref ref) {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/chat',
    redirect: (context, state) {
      final isAuthenticated = ref.read(isAuthenticatedProvider);
      final isAuthRoute = state.matchedLocation == '/login' ||
          state.matchedLocation == '/register' ||
          state.matchedLocation == '/forgot-password';

      if (!isAuthenticated && !isAuthRoute) return '/login';
      if (isAuthenticated && isAuthRoute) return '/chat';
      return null;
    },
    routes: [
      GoRoute(
        path: '/edit-profile',
        builder: (context, state) => const EditProfilePage(),
      ),
      GoRoute(
        path: '/contacts/search',
        builder: (context, state) => const SearchUserPage(),
      ),
      GoRoute(
        path: '/contacts/requests',
        builder: (context, state) => const FriendRequestsPage(),
      ),
      GoRoute(
        path: '/contacts/user/:userId',
        builder: (context, state) => UserProfilePage(
          userId: state.pathParameters['userId']!,
        ),
      ),
      GoRoute(
        path: '/chat/conversation/:conversationId',
        builder: (context, state) {
          final friendId = state.uri.queryParameters['friendId'] ?? '';
          return ChatPage(
            conversationId: state.pathParameters['conversationId']!,
            friendId: friendId,
          );
        },
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterPage(),
      ),
      GoRoute(
        path: '/forgot-password',
        builder: (context, state) => const ForgotPasswordPage(),
      ),
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) {
          return MainScaffold(child: child);
        },
        routes: [
          GoRoute(
            path: '/chat',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: ChatListPage(),
            ),
          ),
          GoRoute(
            path: '/contacts',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: ContactsPage(),
            ),
          ),
          GoRoute(
            path: '/profile',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: ProfilePage(),
            ),
          ),
        ],
      ),
    ],
  );
}

final routerProvider = Provider<GoRouter>((ref) {
  return _createRouter(ref);
});

class MainScaffold extends StatelessWidget {
  final Widget child;

  const MainScaffold({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: child,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex(context),
        onTap: (index) => _onTap(context, index),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.chat_bubble_outline),
            activeIcon: Icon(Icons.chat_bubble),
            label: '消息',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.people_outline),
            activeIcon: Icon(Icons.people),
            label: '好友',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: '我的',
          ),
        ],
      ),
    );
  }

  int _currentIndex(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;
    if (location == '/chat') return 0;
    if (location == '/contacts') return 1;
    if (location == '/profile') return 2;
    return 0;
  }

  void _onTap(BuildContext context, int index) {
    switch (index) {
      case 0:
        context.go('/chat');
      case 1:
        context.go('/contacts');
      case 2:
        context.go('/profile');
    }
  }
}

class App extends ConsumerWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    return MaterialApp.router(
      title: '轻聊',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      routerConfig: router,
      debugShowCheckedModeBanner: false,
    );
  }
}
