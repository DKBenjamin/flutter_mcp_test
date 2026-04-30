import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import 'package:flutter_mcp_test/core/providers.dart';
import 'package:flutter_mcp_test/features/chat/providers/chat_providers.dart';
import 'package:flutter_mcp_test/features/chat/presentation/widgets/message_bubble.dart';
import 'package:flutter_mcp_test/features/chat/presentation/widgets/chat_input.dart';
import 'package:flutter_mcp_test/features/contacts/providers/contacts_providers.dart';
import 'package:flutter_mcp_test/shared/widgets/empty_state_widget.dart';

class ChatPage extends ConsumerStatefulWidget {
  final String conversationId;
  final String friendId;

  const ChatPage({
    super.key,
    required this.conversationId,
    required this.friendId,
  });

  @override
  ConsumerState<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends ConsumerState<ChatPage> {
  final _scrollController = ScrollController();

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
      );
    }
  }

  Future<void> _sendText(String text) async {
    try {
      await ref.read(chatServiceProvider).sendTextMessage(
            widget.conversationId,
            text,
          );
      ref.invalidate(messagesProvider(widget.conversationId));
      ref.invalidate(conversationsProvider);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('发送失败，请稍后重试')),
        );
      }
    }
  }

  Future<void> _sendImage(XFile image) async {
    try {
      final userId = ref.read(currentUserIdProvider);
      final fileName = '${DateTime.now().millisecondsSinceEpoch}_${image.name}';
      final path = '$userId/$fileName';
      await ref.read(storageServiceProvider).uploadFile(
            bucket: 'chat-images',
            path: path,
            filePath: image.path,
          );
      final publicUrl = ref.read(storageServiceProvider).getPublicUrl(
            'chat-images',
            path,
          );
      await ref.read(chatServiceProvider).sendImageMessage(
            widget.conversationId,
            publicUrl,
          );
      ref.invalidate(messagesProvider(widget.conversationId));
      ref.invalidate(conversationsProvider);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('图片发送失败')),
        );
      }
    }
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1920,
      imageQuality: 85,
    );
    if (image == null || !mounted) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('发送图片'),
        content: Image.file(File(image.path), fit: BoxFit.contain),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('发送'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await _sendImage(image);
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final messagesAsync = ref.watch(messagesProvider(widget.conversationId));

    ref.watch(chatRealtimeProvider(widget.conversationId));

    final currentUserId = ref.watch(currentUserIdProvider);

    return Scaffold(
      appBar: AppBar(
        title: Consumer(
          builder: (context, ref, child) {
            final profileAsync = ref.watch(
              userProfileProvider(widget.friendId),
            );
            return profileAsync.maybeWhen(
              data: (profile) => Text(profile.nickname),
              orElse: () => const Text('聊天'),
            );
          },
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: messagesAsync.when(
              data: (messages) {
                if (messages.isEmpty) {
                  return const EmptyStateWidget(
                    icon: Icons.chat_bubble_outline,
                    title: '暂无消息',
                    subtitle: '发送第一条消息吧',
                  );
                }

                WidgetsBinding.instance.addPostFrameCallback(
                  (_) => _scrollToBottom(),
                );

                return ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: messages.length,
                  itemBuilder: (_, index) {
                    final msg = messages[index];
                    return MessageBubble(
                      message: msg,
                      isMine: msg.senderId == currentUserId,
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, __) => const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.error_outline, size: 48, color: Colors.red),
                    SizedBox(height: 16),
                    Text('加载消息失败'),
                  ],
                ),
              ),
            ),
          ),
          ChatInput(
            onSend: _sendText,
            onPickImage: _pickImage,
          ),
        ],
      ),
    );
  }
}
