import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:io';

class StorageService {
  final SupabaseClient _client;

  StorageService(this._client);

  Future<String> uploadFile({
    required String bucket,
    required String path,
    required String filePath,
    bool upsert = false,
  }) async {
    await _client.storage.from(bucket).upload(
          path,
          File(filePath),
          fileOptions: FileOptions(upsert: upsert),
        );
    return path;
  }

  String getPublicUrl(String bucket, String path) {
    return _client.storage.from(bucket).getPublicUrl(path);
  }

  Future<String> getSignedUrl(String bucket, String path, {int expiresIn = 3600}) async {
    return _client.storage.from(bucket).createSignedUrl(path, expiresIn);
  }

  Future<void> deleteFile(String bucket, String path) async {
    await _client.storage.from(bucket).remove([path]);
  }
}
