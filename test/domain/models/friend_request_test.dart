import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_mcp_test/domain/models/friend_request.dart';
import 'package:flutter_mcp_test/domain/models/user_profile.dart';

void main() {
  final testProfile = UserProfile(
    id: 'friend-1',
    email: 'friend@example.com',
    nickname: 'TestFriend',
    avatarUrl: 'https://example.com/avatar.png',
    createdAt: DateTime(2025, 1, 1),
    updatedAt: DateTime(2025, 1, 1),
  );

  final rawMap = {
    'id': 'friendship-1',
    'user_id': 'user-1',
    'friend_id': 'friend-1',
    'status': 'pending',
    'created_at': '2025-06-01T10:00:00Z',
    'updated_at': '2025-06-01T10:00:00Z',
    'profiles': testProfile.toJson(),
  };

  test('FriendRequest.fromRawMap extracts fields correctly', () {
    final request = FriendRequest.fromRawMap(rawMap, 'user-1');

    expect(request.id, 'friendship-1');
    expect(request.friendProfile.id, 'friend-1');
    expect(request.friendProfile.nickname, 'TestFriend');
    expect(request.friendProfile.email, 'friend@example.com');
    expect(request.createdAt, DateTime.utc(2025, 6, 1, 10, 0, 0));
  });

  test('FriendRequest.fromRawMap works with null avatarUrl', () {
    final mapWithoutAvatar = {
      ...rawMap,
      'profiles': {
        ...testProfile.toJson(),
        'avatar_url': null,
      },
    };

    final request = FriendRequest.fromRawMap(mapWithoutAvatar, 'user-1');
    expect(request.friendProfile.avatarUrl, isNull);
  });

  test('FriendRequest.fromRawMap throws on missing profiles', () {
    final mapWithoutProfile = {
      'id': 'friendship-1',
      'user_id': 'user-1',
      'friend_id': 'friend-1',
      'status': 'pending',
      'created_at': '2025-06-01T10:00:00Z',
      'updated_at': '2025-06-01T10:00:00Z',
    };

    expect(
      () => FriendRequest.fromRawMap(mapWithoutProfile, 'user-1'),
      throwsA(isA<TypeError>()),
    );
  });
}
