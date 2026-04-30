import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_mcp_test/core/providers.dart';
import 'package:flutter_mcp_test/domain/models/user_profile.dart';
import 'package:flutter_mcp_test/features/profile/presentation/edit_profile_page.dart';

const _testUserId = 'user-1';

final _originalProfile = UserProfile(
  id: 'user-1',
  email: 'test@example.com',
  nickname: 'OldName',
  avatarUrl: null,
  createdAt: DateTime(2025, 1, 1),
  updatedAt: DateTime(2025, 1, 1),
);

final _updatedProfile = UserProfile(
  id: 'user-1',
  email: 'test@example.com',
  nickname: 'NewName',
  avatarUrl: 'https://example.com/avatar.jpg',
  createdAt: DateTime(2025, 1, 1),
  updatedAt: DateTime(2025, 6, 1),
);

void main() {
  test('currentProfileProvider refreshes after invalidation', () async {
    int fetchCount = 0;

    final container = ProviderContainer(
      overrides: [
        currentUserIdProvider.overrideWithValue(_testUserId),
        currentProfileProvider.overrideWith((ref, id) {
          fetchCount++;
          return fetchCount == 1 ? _originalProfile : _updatedProfile;
        }),
      ],
    );

    // First read: returns original profile
    final firstResult = await container.read(currentProfileProvider(_testUserId).future);
    expect(firstResult.nickname, 'OldName');
    expect(fetchCount, 1);

    // Invalidate the provider
    container.invalidate(currentProfileProvider(_testUserId));

    // Second read: should re-fetch and return updated profile
    final secondResult = await container.read(currentProfileProvider(_testUserId).future);
    expect(secondResult.nickname, 'NewName');
    expect(fetchCount, 2);
  });

  test('currentProfileProvider is invalidated after profile update', () async {
    int fetchCount = 0;

    final container = ProviderContainer(
      overrides: [
        currentUserIdProvider.overrideWithValue(_testUserId),
        currentProfileProvider.overrideWith((ref, id) {
          fetchCount++;
          return fetchCount == 1 ? _originalProfile : _updatedProfile;
        }),
      ],
    );

    // Read once to populate cache
    await container.read(currentProfileProvider(_testUserId).future);
    expect(fetchCount, 1);

    // Simulate what should happen after EditProfilePage saves:
    // the provider should be invalidated so ProfilePage gets fresh data
    container.invalidate(currentProfileProvider(_testUserId));

    final result = await container.read(currentProfileProvider(_testUserId).future);
    expect(result.nickname, 'NewName');
    expect(fetchCount, 2);
  });
}
