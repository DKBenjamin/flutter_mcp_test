import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:flutter_mcp_test/core/providers.dart';
import 'package:flutter_mcp_test/domain/models/friendship.dart';
import 'package:flutter_mcp_test/domain/models/user_profile.dart';
import 'package:flutter_mcp_test/features/contacts/providers/contacts_providers.dart';
import 'package:flutter_mcp_test/features/chat/presentation/chat_page.dart';
import 'package:flutter_mcp_test/shared/widgets/avatar_widget.dart';

class UserProfilePage extends ConsumerWidget {
  final String userId;

  const UserProfilePage({super.key, required this.userId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(userProfileProvider(userId));
    final statusAsync = ref.watch(userFriendshipStatusProvider(userId));
    final isCurrentUser = userId == ref.watch(currentUserIdProvider);

    return Scaffold(
      appBar: AppBar(
        title: profileAsync.maybeWhen(
          data: (p) => Text(p.nickname),
          orElse: () => const Text('用户资料'),
        ),
      ),
      body: profileAsync.when(
        data: (profile) => _ProfileContent(
          profile: profile,
          statusAsync: statusAsync,
          isCurrentUser: isCurrentUser,
          userId: userId,
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => const Center(child: Text('加载失败')),
      ),
    );
  }
}

class _ProfileContent extends ConsumerWidget {
  final UserProfile profile;
  final AsyncValue<FriendshipStatus> statusAsync;
  final bool isCurrentUser;
  final String userId;

  const _ProfileContent({
    required this.profile,
    required this.statusAsync,
    required this.isCurrentUser,
    required this.userId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      children: [
        const SizedBox(height: 32),
        AvatarWidget(
          avatarUrl: profile.avatarUrl,
          nickname: profile.nickname,
          radius: 40,
        ),
        const SizedBox(height: 16),
        Text(profile.nickname,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Text(profile.email,
            style: const TextStyle(fontSize: 16, color: Colors.grey)),
        const SizedBox(height: 32),
        if (isCurrentUser)
          const Text('这是您的个人资料',
              style: TextStyle(color: Colors.grey))
        else
          statusAsync.when(
            data: (status) => _ActionButtons(
              status: status,
              profile: profile,
              userId: userId,
            ),
            loading: () => const CircularProgressIndicator(),
            error: (_, __) => const SizedBox.shrink(),
          ),
      ],
    );
  }
}

class _ActionButtons extends ConsumerWidget {
  final FriendshipStatus status;
  final UserProfile profile;
  final String userId;

  const _ActionButtons({
    required this.status,
    required this.profile,
    required this.userId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    switch (status) {
      case FriendshipStatus.none:
        return FilledButton.icon(
          onPressed: () async {
            try {
              await ref.read(friendServiceProvider).sendFriendRequest(userId);
              ref.invalidate(userFriendshipStatusProvider(userId));
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('好友申请已发送')),
                );
              }
            } catch (e) {
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('发送失败，请稍后重试')),
                );
              }
            }
          },
          icon: const Icon(Icons.person_add),
          label: const Text('添加好友'),
        );

      case FriendshipStatus.pending_sent:
        return OutlinedButton.icon(
          onPressed: null,
          icon: const Icon(Icons.hourglass_empty),
          label: const Text('已发送申请'),
        );

      case FriendshipStatus.pending_received:
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            FilledButton(
              onPressed: () async {
                try {
                  await ref.read(friendServiceProvider).acceptRequest(userId);
                  ref.invalidate(userFriendshipStatusProvider(userId));
                  ref.invalidate(friendsProvider);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('已同意')),
                    );
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('操作失败')),
                    );
                  }
                }
              },
              child: const Text('同意'),
            ),
            const SizedBox(width: 16),
            OutlinedButton(
              onPressed: () async {
                try {
                  await ref.read(friendServiceProvider).rejectRequest(userId);
                  ref.invalidate(userFriendshipStatusProvider(userId));
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('已拒绝')),
                    );
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('操作失败')),
                    );
                  }
                }
              },
              child: const Text('拒绝'),
            ),
          ],
        );

      case FriendshipStatus.accepted:
        return Column(
          children: [
            FilledButton.icon(
              onPressed: () async {
                try {
                  final convId = await ref
                      .read(chatServiceProvider)
                      .getOrCreateConversation(userId);
                  if (context.mounted) {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => ChatPage(conversationId: convId, friendId: userId),
                      ),
                    );
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('创建会话失败')),
                    );
                  }
                }
              },
              icon: const Icon(Icons.chat),
              label: const Text('发消息'),
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: () => _confirmDeleteFriend(context, ref),
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text('删除好友'),
            ),
          ],
        );

      case FriendshipStatus.rejected:
        return const SizedBox.shrink();
    }
  }

  Future<void> _confirmDeleteFriend(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('确认删除'),
        content: const Text('确定要删除该好友吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('删除'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      try {
        await ref.read(friendServiceProvider).deleteFriend(userId);
        ref.invalidate(friendsProvider);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('已删除好友')),
          );
          context.pop();
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('删除失败')),
          );
        }
      }
    }
  }
}
