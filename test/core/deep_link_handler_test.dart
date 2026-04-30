import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_mcp_test/core/deep_link_handler.dart';

void main() {
  group('Email verification URL parsing', () {
    test('identifies signup verification URL', () {
      final uri = Uri.parse(
        'io.yourapp://auth-callback?token_hash=abc123&type=signup',
      );
      expect(DeepLinkHandler.isAuthCallback(uri), isTrue);
      expect(DeepLinkHandler.isEmailVerification(uri), isTrue);
      expect(DeepLinkHandler.isPasswordRecovery(uri), isFalse);
    });

    test('identifies password recovery URL', () {
      final uri = Uri.parse(
        'io.yourapp://auth-callback?token_hash=abc123&type=recovery',
      );
      expect(DeepLinkHandler.isAuthCallback(uri), isTrue);
      expect(DeepLinkHandler.isEmailVerification(uri), isFalse);
      expect(DeepLinkHandler.isPasswordRecovery(uri), isTrue);
    });

    test('rejects non-auth URLs', () {
      final uri = Uri.parse('io.yourapp://other');
      expect(DeepLinkHandler.isAuthCallback(uri), isFalse);
    });

    test('rejects URLs from other hosts', () {
      final uri = Uri.parse('https://example.com/callback?token_hash=abc');
      expect(DeepLinkHandler.isAuthCallback(uri), isFalse);
    });

    test('extracts token hash from URL', () {
      final uri = Uri.parse(
        'io.yourapp://auth-callback?token_hash=abc123&type=signup',
      );
      expect(DeepLinkHandler.getTokenHash(uri), 'abc123');
    });
  });
}
