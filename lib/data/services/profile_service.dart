import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_mcp_test/domain/models/user_profile.dart';

class ProfileService {
  final SupabaseClient _client;

  ProfileService(this._client);

  Future<UserProfile> getProfile(String userId) async {
    final response = await _client
        .from('profiles')
        .select()
        .eq('id', userId)
        .single();
    return UserProfile.fromJson(response);
  }

  Future<UserProfile> getCurrentUserProfile() async {
    final userId = _client.auth.currentUser!.id;
    return getProfile(userId);
  }

  Future<void> updateNickname(String nickname) async {
    final userId = _client.auth.currentUser!.id;
    await _client
        .from('profiles')
        .update({'nickname': nickname})
        .eq('id', userId);
  }

  Future<String> uploadAvatar(String filePath, String fileName) async {
    final userId = _client.auth.currentUser!.id;
    final path = '$userId/$fileName';
    await _client.storage.from('avatars').upload(
          path,
          File(filePath),
          fileOptions: const FileOptions(upsert: true),
        );
    final url = _client.storage.from('avatars').getPublicUrl(path);
    return url;
  }

  Future<void> updateAvatarUrl(String avatarUrl) async {
    final userId = _client.auth.currentUser!.id;
    await _client
        .from('profiles')
        .update({'avatar_url': avatarUrl})
        .eq('id', userId);
  }

  Future<List<UserProfile>> searchByEmail(String email) async {
    final response = await _client
        .rpc('search_by_email', params: {'search_email': email});
    if (response == null) return [];
    return (response as List).map((e) => UserProfile.fromJson(e)).toList();
  }
}
