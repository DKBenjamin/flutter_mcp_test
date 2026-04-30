import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:flutter_mcp_test/features/contacts/providers/contacts_providers.dart';

final contactsRealtimeProvider = Provider<RealtimeChannel>((ref) {
  final supabase = Supabase.instance.client;
  final channel = supabase
      .channel('friendships-changes')
      .onPostgresChanges(
        event: PostgresChangeEvent.all,
        schema: 'public',
        table: 'friendships',
        callback: (payload) {
          ref.invalidate(friendsProvider);
          ref.invalidate(receivedRequestsProvider);
          ref.invalidate(sentRequestsProvider);
          ref.invalidate(userFriendshipStatusProvider);
        },
      )
      .subscribe();

  ref.onDispose(() {
    supabase.removeChannel(channel);
  });

  return channel;
});
