import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:flutter_mcp_test/domain/models/message_send_status.dart';
import 'package:flutter_mcp_test/features/chat/providers/message_send_notifier.dart';

final _notifierProvider = NotifierProvider<MessageSendNotifier, Map<String, MessageSendStatus>>(
  MessageSendNotifier.new,
);

void main() {
  test('initial state is empty', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final state = container.read(_notifierProvider);
    expect(state, isEmpty);
  });

  test('markSending adds entry with sending status', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    container.read(_notifierProvider.notifier).markSending('local-1');
    final state = container.read(_notifierProvider);

    expect(state['local-1'], MessageSendStatus.sending);
  });

  test('markSent updates existing entry', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    container.read(_notifierProvider.notifier).markSending('local-1');
    container.read(_notifierProvider.notifier).markSent('local-1');
    final state = container.read(_notifierProvider);

    expect(state['local-1'], MessageSendStatus.sent);
  });

  test('markFailed updates existing entry', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    container.read(_notifierProvider.notifier).markSending('local-1');
    container.read(_notifierProvider.notifier).markFailed('local-1');
    final state = container.read(_notifierProvider);

    expect(state['local-1'], MessageSendStatus.failed);
  });

  test('remove deletes entry', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    container.read(_notifierProvider.notifier).markSending('local-1');
    container.read(_notifierProvider.notifier).remove('local-1');
    final state = container.read(_notifierProvider);

    expect(state.containsKey('local-1'), isFalse);
  });
}
