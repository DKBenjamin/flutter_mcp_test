import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_mcp_test/domain/models/user_profile.dart';

class FriendService {
  final SupabaseClient _client;

  FriendService(this._client);

  Future<void> sendFriendRequest(String friendId) async {
    final userId = _client.auth.currentUser!.id;
    await _client.from('friendships').insert({
      'user_id': userId,
      'friend_id': friendId,
      'status': 'pending',
    });
  }

  Future<List<Map<String, dynamic>>> getReceivedRequests() async {
    final userId = _client.auth.currentUser!.id;
    final response = await _client
        .from('friendships')
        .select('*, profiles!friendships_friend_id_fkey(*)')
        .eq('friend_id', userId)
        .eq('status', 'pending');
    return (response as List).cast<Map<String, dynamic>>();
  }

  Future<List<Map<String, dynamic>>> getSentRequests() async {
    final userId = _client.auth.currentUser!.id;
    final response = await _client
        .from('friendships')
        .select('*, profiles!friendships_friend_id_fkey(*)')
        .eq('user_id', userId)
        .eq('status', 'pending');
    return (response as List).cast<Map<String, dynamic>>();
  }

  Future<void> acceptRequest(String friendshipId) async {
    await _client
        .from('friendships')
        .update({'status': 'accepted'})
        .eq('id', friendshipId);
  }

  Future<void> rejectRequest(String friendshipId) async {
    await _client
        .from('friendships')
        .update({'status': 'rejected'})
        .eq('id', friendshipId);
  }

  Future<void> withdrawRequest(String friendshipId) async {
    await _client.from('friendships').delete().eq('id', friendshipId);
  }

  Future<List<UserProfile>> getFriends() async {
    final userId = _client.auth.currentUser!.id;
    final sentResponse = await _client
        .from('friendships')
        .select('friend_id, profiles!friendships_friend_id_fkey(*)')
        .eq('user_id', userId)
        .eq('status', 'accepted');
    final receivedResponse = await _client
        .from('friendships')
        .select('user_id, profiles!friendships_user_id_fkey(*)')
        .eq('friend_id', userId)
        .eq('status', 'accepted');

    final friends = <UserProfile>[];
    for (final row in sentResponse) {
      friends.add(UserProfile.fromJson(row['profiles']));
    }
    for (final row in receivedResponse) {
      friends.add(UserProfile.fromJson(row['profiles']));
    }
    return friends;
  }

  Future<void> deleteFriend(String friendId) async {
    final userId = _client.auth.currentUser!.id;
    await _client
        .from('friendships')
        .delete()
        .or('and(user_id.eq.$userId,friend_id.eq.$friendId),and(user_id.eq.$friendId,friend_id.eq.$userId)');
  }

  Future<bool> isFriend(String otherUserId) async {
    final userId = _client.auth.currentUser!.id;
    final response = await _client
        .from('friendships')
        .select('id')
        .eq('status', 'accepted')
        .or('and(user_id.eq.$userId,friend_id.eq.$otherUserId),and(user_id.eq.$otherUserId,friend_id.eq.$userId)');
    return (response as List).isNotEmpty;
  }
}
