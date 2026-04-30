import 'package:flutter/material.dart';
import 'package:timeago/timeago.dart' as timeago;

import 'package:flutter_mcp_test/domain/models/message.dart';

class MessageBubble extends StatelessWidget {
  final Message message;
  final bool isMine;

  const MessageBubble({
    super.key,
    required this.message,
    required this.isMine,
  });

  @override
  Widget build(BuildContext context) {
    final alignment = isMine ? MainAxisAlignment.end : MainAxisAlignment.start;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Row(
        mainAxisAlignment: alignment,
        children: [
          if (message.isText) _TextBubble(message: message, isMine: isMine),
          if (message.isImage) _ImageBubble(message: message),
          if (message.isSticker) _StickerBubble(message: message),
        ],
      ),
    );
  }
}

class _TextBubble extends StatelessWidget {
  final Message message;
  final bool isMine;

  const _TextBubble({required this.message, required this.isMine});

  @override
  Widget build(BuildContext context) {
    final color = isMine
        ? Theme.of(context).colorScheme.primaryContainer
        : Theme.of(context).colorScheme.surfaceContainerHighest;

    return Column(
      crossAxisAlignment:
          isMine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Container(
          constraints: const BoxConstraints(maxWidth: 280),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(message.content),
        ),
        const SizedBox(height: 2),
        Text(
          timeago.format(message.createdAt, locale: 'zh'),
          style: TextStyle(
            fontSize: 10,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }
}

class _ImageBubble extends StatelessWidget {
  final Message message;

  const _ImageBubble({required this.message});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Image.network(
        message.content,
        width: 200,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;
          return const SizedBox(
            width: 200,
            height: 150,
            child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
          );
        },
        errorBuilder: (_, __, ___) => const SizedBox(
          width: 200,
          height: 150,
          child: Icon(Icons.broken_image, size: 48),
        ),
      ),
    );
  }
}

class _StickerBubble extends StatelessWidget {
  final Message message;

  const _StickerBubble({required this.message});

  @override
  Widget build(BuildContext context) {
    return Image.network(
      message.content,
      width: 120,
      height: 120,
      fit: BoxFit.contain,
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return const SizedBox(
          width: 120,
          height: 120,
          child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
        );
      },
      errorBuilder: (_, __, ___) => const SizedBox(
        width: 120,
        height: 120,
        child: Icon(Icons.broken_image, size: 32),
      ),
    );
  }
}
