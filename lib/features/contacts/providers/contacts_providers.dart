import 'package:flutter_mcp_test/core/providers.dart';
import 'package:flutter_mcp_test/domain/models/friend_request.dart';
import 'package:flutter_mcp_test/domain/models/user_profile.dart';
import 'package:flutter_mcp_test/domain/models/friendship.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final friendsProvider = FutureProvider<List<UserProfile>>((ref) async {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return [];
  return ref.read(friendServiceProvider).getFriends();
});

final receivedRequestsProvider = FutureProvider<List<FriendRequest>>((ref) async {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) throw StateError('No user logged in');
  final rawMaps = await ref.read(friendServiceProvider).getReceivedRequests();
  return rawMaps.map((m) => FriendRequest.fromRawMap(m, userId)).toList();
});

final sentRequestsProvider = FutureProvider<List<FriendRequest>>((ref) async {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) throw StateError('No user logged in');
  final rawMaps = await ref.read(friendServiceProvider).getSentRequests();
  return rawMaps.map((m) => FriendRequest.fromRawMap(m, userId)).toList();
});

final userFriendshipStatusProvider =
    FutureProvider.family<FriendshipStatus, String>((ref, otherUserId) async {
  final service = ref.read(friendServiceProvider);
  final isFriend = await service.isFriend(otherUserId);
  if (isFriend) return FriendshipStatus.accepted;

  final sent = await service.getSentRequests();
  if (sent.any((m) => m['friend_id'] == otherUserId)) {
    return FriendshipStatus.pending_sent;
  }

  final received = await service.getReceivedRequests();
  if (received.any((m) => m['profiles']['id'] == otherUserId)) {
    return FriendshipStatus.pending_received;
  }

  return FriendshipStatus.none;
});

final searchUserProvider =
    FutureProvider.family<List<UserProfile>, String>((ref, email) async {
  return ref.read(profileServiceProvider).searchByEmail(email);
});

final userProfileProvider =
    FutureProvider.family<UserProfile, String>((ref, userId) {
  return ref.read(profileServiceProvider).getProfile(userId);
});

final contactsLoadingProvider = StateProvider<bool>((ref) => false);
final contactsErrorProvider = StateProvider<String?>((ref) => null);
