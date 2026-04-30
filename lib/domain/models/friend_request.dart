import 'package:flutter_mcp_test/domain/models/user_profile.dart';

class FriendRequest {
  final String id;
  final UserProfile friendProfile;
  final DateTime createdAt;

  const FriendRequest({
    required this.id,
    required this.friendProfile,
    required this.createdAt,
  });

  factory FriendRequest.fromRawMap(Map<String, dynamic> raw, String myUserId) {
    final profiles = raw['profiles'] as Map<String, dynamic>;
    return FriendRequest(
      id: raw['id'] as String,
      friendProfile: UserProfile.fromJson(profiles),
      createdAt: DateTime.parse(raw['created_at'] as String),
    );
  }
}
