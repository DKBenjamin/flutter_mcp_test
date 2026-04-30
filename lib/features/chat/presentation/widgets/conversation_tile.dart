import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timeago/timeago.dart' as timeago;

import 'package:flutter_mcp_test/domain/models/conversation.dart';
import 'package:flutter_mcp_test/features/contacts/providers/contacts_providers.dart';
import 'package:flutter_mcp_test/shared/widgets/avatar_widget.dart';

class ConversationTile extends ConsumerWidget {
  final Conversation conversation;
  final String currentUserId;

  const ConversationTile({
    super.key,
    required this.conversation,
    required this.currentUserId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final otherUserId = conversation.getOtherUserId(currentUserId);
    final profileAsync = ref.watch(userProfileProvider(otherUserId));

    return ListTile(
      leading: profileAsync.maybeWhen(
        data: (profile) => AvatarWidget(
          avatarUrl: profile.avatarUrl,
          nickname: profile.nickname,
        ),
        orElse: () => const AvatarWidget(
          avatarUrl: null,
          nickname: '?',
        ),
      ),
      title: profileAsync.maybeWhen(
        data: (profile) => Text(profile.nickname),
        orElse: () => const Text('...'),
      ),
      subtitle: Text(
        conversation.displayPreview(),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: conversation.lastMessageAt != null
          ? Text(
              timeago.format(conversation.lastMessageAt!, locale: 'zh_cn'),
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            )
          : null,
    );
  }
}
