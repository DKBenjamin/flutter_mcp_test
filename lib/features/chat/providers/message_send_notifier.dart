import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:flutter_mcp_test/domain/models/message_send_status.dart';

class MessageSendNotifier extends Notifier<Map<String, MessageSendStatus>> {
  @override
  Map<String, MessageSendStatus> build() => {};

  void markSending(String id) {
    state = {...state, id: MessageSendStatus.sending};
  }

  void markSent(String id) {
    state = {...state, id: MessageSendStatus.sent};
  }

  void markFailed(String id) {
    state = {...state, id: MessageSendStatus.failed};
  }

  void remove(String id) {
    state = Map.from(state)..remove(id);
  }
}

final messageSendProvider = NotifierProvider<MessageSendNotifier, Map<String, MessageSendStatus>>(
  MessageSendNotifier.new,
);
