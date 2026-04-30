import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:flutter_mcp_test/core/providers.dart';
import 'package:flutter_mcp_test/domain/models/conversation.dart';
import 'package:flutter_mcp_test/domain/models/message.dart';

final conversationsProvider = FutureProvider<List<Conversation>>((ref) async {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return [];
  return ref.read(chatServiceProvider).getConversations();
});

final messagesProvider = FutureProvider.family<List<Message>, String>(
  (ref, conversationId) async {
    final userId = ref.watch(currentUserIdProvider);
    if (userId == null) return [];
    return ref.read(chatServiceProvider).getMessages(conversationId);
  },
);

final chatRealtimeProvider = Provider.family<RealtimeChannel, String>(
  (ref, conversationId) {
    final channel = ref.read(chatServiceProvider).subscribeToMessages(
      conversationId,
      (newMessage) {
        ref.invalidate(messagesProvider(conversationId));
        ref.invalidate(conversationsProvider);
      },
    );

    ref.onDispose(() async {
      await ref.read(chatServiceProvider).unsubscribeFromMessages(channel);
    });

    return channel;
  },
);

final chatLoadingProvider = StateProvider<bool>((ref) => false);
final chatErrorProvider = StateProvider<String?>((ref) => null);
