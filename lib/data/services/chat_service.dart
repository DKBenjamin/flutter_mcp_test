import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_mcp_test/domain/models/message.dart';
import 'package:flutter_mcp_test/domain/models/conversation.dart';
import 'package:flutter_mcp_test/core/constants/app_constants.dart';

class ChatService {
  final SupabaseClient _client;

  ChatService(this._client);

  Future<List<Conversation>> getConversations() async {
    final userId = _client.auth.currentUser!.id;
    final response = await _client
        .from('conversations')
        .select('''
          id,
          user1_id,
          user2_id,
          created_at,
          last_message_content:messages!inner(content),
          last_message_content_type:messages!inner(content_type),
          last_message_at:messages!inner(created_at)
        ''')
        .or('user1_id.eq.$userId,user2_id.eq.$userId')
        .order('created_at', ascending: false, referencedTable: 'messages')
        .limit(1, referencedTable: 'messages');

    return (response as List).map((e) => Conversation.fromJson(e)).toList();
  }

  Future<String> getOrCreateConversation(String friendId) async {
    final convId = await _client.rpc(
      'get_or_create_conversation',
      params: {'friend_uuid': friendId},
    );
    return convId as String;
  }

  Future<List<Message>> getMessages(
    String conversationId, {
    int offset = 0,
    int limit = AppConstants.messagesPageSize,
  }) async {
    final response = await _client
        .from('messages')
        .select()
        .eq('conversation_id', conversationId)
        .order('created_at', ascending: false)
        .range(offset, offset + limit - 1);
    return (response as List)
        .map((e) => Message.fromJson(e))
        .toList()
        .reversed
        .toList();
  }

  Future<Message> sendTextMessage(
    String conversationId,
    String text,
  ) async {
    final userId = _client.auth.currentUser!.id;
    final response = await _client.from('messages').insert({
      'conversation_id': conversationId,
      'sender_id': userId,
      'content_type': 'text',
      'content': text,
    }).select().single();
    return Message.fromJson(response);
  }

  Future<Message> sendImageMessage(
    String conversationId,
    String imageUrl,
  ) async {
    final userId = _client.auth.currentUser!.id;
    final response = await _client.from('messages').insert({
      'conversation_id': conversationId,
      'sender_id': userId,
      'content_type': 'image',
      'content': imageUrl,
    }).select().single();
    return Message.fromJson(response);
  }

  Future<Message> sendStickerMessage(
    String conversationId,
    String stickerUrl,
  ) async {
    final userId = _client.auth.currentUser!.id;
    final response = await _client.from('messages').insert({
      'conversation_id': conversationId,
      'sender_id': userId,
      'content_type': 'sticker',
      'content': stickerUrl,
    }).select().single();
    return Message.fromJson(response);
  }

  Future<String> uploadChatImage(String filePath, String fileName) async {
    final userId = _client.auth.currentUser!.id;
    final path = '$userId/$fileName';
    await _client.storage.from('chat-images').upload(path, File(filePath));
    final signedUrl = await _client.storage
        .from('chat-images')
        .createSignedUrl(path, 3600);
    return signedUrl;
  }

  RealtimeChannel subscribeToMessages(
    String conversationId,
    void Function(Message) onNewMessage,
  ) {
    return _client
        .channel('messages:$conversationId')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'messages',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'conversation_id',
            value: conversationId,
          ),
          callback: (payload) {
            onNewMessage(Message.fromJson(payload.newRecord));
          },
        )
        .subscribe();
  }

  Future<void> unsubscribeFromMessages(RealtimeChannel channel) async {
    await _client.removeChannel(channel);
  }
}
