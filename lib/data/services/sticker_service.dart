import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_mcp_test/domain/models/sticker.dart';
import 'package:flutter_mcp_test/core/constants/app_constants.dart';

class StickerService {
  final SupabaseClient _client;

  StickerService(this._client);

  Future<List<Sticker>> getMyStickers() async {
    final userId = _client.auth.currentUser!.id;
    final response = await _client
        .from('stickers')
        .select()
        .eq('owner_id', userId)
        .order('created_at', ascending: false);
    return (response as List).map((e) => Sticker.fromJson(e)).toList();
  }

  Future<int> getUploadedStickerCount() async {
    final userId = _client.auth.currentUser!.id;
    final response = await _client
        .from('stickers')
        .select()
        .eq('owner_id', userId)
        .eq('source_type', 'uploaded');
    return (response as List).length;
  }

  Future<Sticker> uploadSticker(String filePath, String fileName) async {
    final userId = _client.auth.currentUser!.id;
    final count = await getUploadedStickerCount();
    if (count >= AppConstants.maxUploadedStickers) {
      throw Exception('上传表情数量已达上限(${AppConstants.maxUploadedStickers}个)');
    }

    final path = '$userId/$fileName';
    await _client.storage.from('stickers').upload(path, File(filePath));
    final url = _client.storage.from('stickers').getPublicUrl(path);

    final response = await _client.from('stickers').insert({
      'owner_id': userId,
      'image_url': url,
      'source_type': 'uploaded',
    }).select().single();
    return Sticker.fromJson(response);
  }

  Future<Sticker> collectSticker(String imageUrl, String sourceMessageId) async {
    final userId = _client.auth.currentUser!.id;
    final response = await _client.from('stickers').insert({
      'owner_id': userId,
      'image_url': imageUrl,
      'source_type': 'collected',
      'source_message_id': sourceMessageId,
    }).select().single();
    return Sticker.fromJson(response);
  }

  Future<void> deleteSticker(String stickerId) async {
    await _client.from('stickers').delete().eq('id', stickerId);
  }
}
