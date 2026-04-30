import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_mcp_test/data/services/auth_service.dart';
import 'package:flutter_mcp_test/data/services/profile_service.dart';
import 'package:flutter_mcp_test/data/services/friend_service.dart';
import 'package:flutter_mcp_test/data/services/chat_service.dart';
import 'package:flutter_mcp_test/data/services/sticker_service.dart';
import 'package:flutter_mcp_test/data/services/storage_service.dart';

final supabaseProvider = Provider<SupabaseClient>((ref) {
  return Supabase.instance.client;
});

final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService(ref.watch(supabaseProvider));
});

final profileServiceProvider = Provider<ProfileService>((ref) {
  return ProfileService(ref.watch(supabaseProvider));
});

final friendServiceProvider = Provider<FriendService>((ref) {
  return FriendService(ref.watch(supabaseProvider));
});

final chatServiceProvider = Provider<ChatService>((ref) {
  return ChatService(ref.watch(supabaseProvider));
});

final stickerServiceProvider = Provider<StickerService>((ref) {
  return StickerService(ref.watch(supabaseProvider));
});

final storageServiceProvider = Provider<StorageService>((ref) {
  return StorageService(ref.watch(supabaseProvider));
});

final authStateProvider = StreamProvider<AuthState>((ref) {
  return ref.watch(authServiceProvider).authStateChanges;
});

final currentUserIdProvider = Provider<String?>((ref) {
  final authState = ref.watch(authStateProvider);
  return authState.value?.session?.user.id;
});

final isAuthenticatedProvider = Provider<bool>((ref) {
  final authState = ref.watch(authStateProvider);
  return authState.value?.session?.user != null;
});
