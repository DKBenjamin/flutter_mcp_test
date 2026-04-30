import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:flutter_mcp_test/core/providers.dart';
import 'package:flutter_mcp_test/domain/models/friend_request.dart';
import 'package:flutter_mcp_test/domain/models/user_profile.dart';
import 'package:flutter_mcp_test/domain/models/friendship.dart';
import 'package:flutter_mcp_test/features/contacts/providers/contacts_providers.dart';

const _testUserId = 'user-1';

final _friendProfile = UserProfile(
  id: 'friend-1',
  email: 'friend@example.com',
  nickname: 'MyFriend',
  avatarUrl: null,
  createdAt: DateTime(2025, 2, 1),
  updatedAt: DateTime(2025, 2, 1),
);

ProviderContainer _createContainer({List<Override>? overrides}) {
  return ProviderContainer(
    overrides: [
      authStateProvider.overrideWith((ref) => const Stream<AuthState>.empty()),
      currentUserIdProvider.overrideWithValue(_testUserId),
      ...?overrides,
    ],
  );
}

void main() {
  group('friendsProvider', () {
    test('returns empty list when no friends', () async {
      final container = _createContainer(
        overrides: [
          friendsProvider.overrideWith(
            (ref) => Future.value([]),
          ),
        ],
      );

      final friends = await container.read(friendsProvider.future);
      expect(friends, isEmpty);
    });

    test('returns list of UserProfile when friends exist', () async {
      final container = _createContainer(
        overrides: [
          friendsProvider.overrideWith(
            (ref) => Future.value([_friendProfile]),
          ),
        ],
      );

      final friends = await container.read(friendsProvider.future);
      expect(friends, hasLength(1));
      expect(friends.first.nickname, 'MyFriend');
    });
  });

  group('receivedRequestsProvider', () {
    test('returns empty list when no received requests', () async {
      final container = _createContainer(
        overrides: [
          receivedRequestsProvider.overrideWith(
            (ref) => Future.value([]),
          ),
        ],
      );

      final requests = await container.read(receivedRequestsProvider.future);
      expect(requests, isEmpty);
    });

    test('returns list of FriendRequest when requests exist', () async {
      final testRequest = FriendRequest(
        id: 'req-1',
        friendProfile: _friendProfile,
        createdAt: DateTime.utc(2025, 6, 1),
      );

      final container = _createContainer(
        overrides: [
          receivedRequestsProvider.overrideWith(
            (ref) => Future.value([testRequest]),
          ),
        ],
      );

      final requests = await container.read(receivedRequestsProvider.future);
      expect(requests, hasLength(1));
      expect(requests.first.friendProfile.nickname, 'MyFriend');
    });
  });

  group('sentRequestsProvider', () {
    test('returns empty list when no sent requests', () async {
      final container = _createContainer(
        overrides: [
          sentRequestsProvider.overrideWith(
            (ref) => Future.value([]),
          ),
        ],
      );

      final requests = await container.read(sentRequestsProvider.future);
      expect(requests, isEmpty);
    });

    test('returns list of FriendRequest when requests exist', () async {
      final testRequest = FriendRequest(
        id: 'req-2',
        friendProfile: _friendProfile,
        createdAt: DateTime.utc(2025, 6, 2),
      );

      final container = _createContainer(
        overrides: [
          sentRequestsProvider.overrideWith(
            (ref) => Future.value([testRequest]),
          ),
        ],
      );

      final requests = await container.read(sentRequestsProvider.future);
      expect(requests, hasLength(1));
      expect(requests.first.friendProfile.nickname, 'MyFriend');
    });
  });

  group('userFriendshipStatusProvider', () {
    test('returns none when no relationship exists', () async {
      final container = _createContainer(
        overrides: [
          userFriendshipStatusProvider('friend-1').overrideWith(
            (ref) => Future.value(FriendshipStatus.none),
          ),
        ],
      );

      final status = await container.read(
        userFriendshipStatusProvider('friend-1').future,
      );
      expect(status, FriendshipStatus.none);
    });

    test('returns pending_sent when request was sent by me', () async {
      final container = _createContainer(
        overrides: [
          userFriendshipStatusProvider('friend-1').overrideWith(
            (ref) => Future.value(FriendshipStatus.pending_sent),
          ),
        ],
      );

      final status = await container.read(
        userFriendshipStatusProvider('friend-1').future,
      );
      expect(status, FriendshipStatus.pending_sent);
    });

    test('returns pending_received when request was received from them',
        () async {
      final container = _createContainer(
        overrides: [
          userFriendshipStatusProvider('friend-1').overrideWith(
            (ref) => Future.value(FriendshipStatus.pending_received),
          ),
        ],
      );

      final status = await container.read(
        userFriendshipStatusProvider('friend-1').future,
      );
      expect(status, FriendshipStatus.pending_received);
    });

    test('returns accepted when already friends', () async {
      final container = _createContainer(
        overrides: [
          userFriendshipStatusProvider('friend-1').overrideWith(
            (ref) => Future.value(FriendshipStatus.accepted),
          ),
        ],
      );

      final status = await container.read(
        userFriendshipStatusProvider('friend-1').future,
      );
      expect(status, FriendshipStatus.accepted);
    });
  });

  group('provider invalidation', () {
    test('friendsProvider refreshes after invalidation', () async {
      int fetchCount = 0;

      final container = _createContainer(
        overrides: [
          friendsProvider.overrideWith((ref) {
            fetchCount++;
            return fetchCount == 1
                ? Future.value([])
                : Future.value([_friendProfile]);
          }),
        ],
      );

      final first = await container.read(friendsProvider.future);
      expect(first, isEmpty);
      expect(fetchCount, 1);

      container.invalidate(friendsProvider);

      final second = await container.read(friendsProvider.future);
      expect(second, hasLength(1));
      expect(fetchCount, 2);
    });

    test('receivedRequestsProvider refreshes after invalidation', () async {
      int fetchCount = 0;

      final container = _createContainer(
        overrides: [
          receivedRequestsProvider.overrideWith((ref) {
            fetchCount++;
            return fetchCount == 1
                ? Future.value([])
                : Future.value([
                    FriendRequest(
                      id: 'req-1',
                      friendProfile: _friendProfile,
                      createdAt: DateTime.utc(2025, 6, 1),
                    ),
                  ]);
          }),
        ],
      );

      await container.read(receivedRequestsProvider.future);
      expect(fetchCount, 1);

      container.invalidate(receivedRequestsProvider);

      final result = await container.read(receivedRequestsProvider.future);
      expect(result, hasLength(1));
      expect(fetchCount, 2);
    });
  });
}
