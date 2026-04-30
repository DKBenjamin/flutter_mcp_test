import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:flutter_mcp_test/core/providers.dart';
import 'package:flutter_mcp_test/features/chat/providers/chat_providers.dart';
import 'package:flutter_mcp_test/features/chat/presentation/widgets/conversation_tile.dart';
import 'package:flutter_mcp_test/shared/widgets/empty_state_widget.dart';

class ChatListPage extends ConsumerWidget {
  const ChatListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUserId = ref.watch(currentUserIdProvider);
    final conversationsAsync = ref.watch(conversationsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('消息'),
      ),
      body: conversationsAsync.when(
        data: (conversations) {
          if (conversations.isEmpty || currentUserId == null) {
            return const EmptyStateWidget(
              icon: Icons.chat_bubble_outline,
              title: '暂无会话',
              subtitle: '从好友列表开始聊天吧',
            );
          }
          return ListView.builder(
            itemCount: conversations.length,
            itemBuilder: (_, index) {
              final conversation = conversations[index];
              return ConversationTile(
                conversation: conversation,
                currentUserId: currentUserId,
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, size: 48, color: Colors.red),
              SizedBox(height: 16),
              Text('加载失败'),
            ],
          ),
        ),
      ),
    );
  }
}
