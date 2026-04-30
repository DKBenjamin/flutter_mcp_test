import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_mcp_test/domain/models/message_send_status.dart';

void main() {
  test('MessageSendStatus has correct values', () {
    expect(MessageSendStatus.sending.name, 'sending');
    expect(MessageSendStatus.sent.name, 'sent');
    expect(MessageSendStatus.failed.name, 'failed');
  });

  test('MessageSendStatus.values has 3 entries', () {
    expect(MessageSendStatus.values.length, 3);
  });
}
