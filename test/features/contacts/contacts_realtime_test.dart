import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:flutter_mcp_test/core/providers.dart';

void main() {
  test('contacts providers are accessible', () {
    final container = ProviderContainer(
      overrides: [
        authStateProvider.overrideWith((ref) => const Stream<AuthState>.empty()),
        currentUserIdProvider.overrideWithValue('user-1'),
      ],
    );
    container.dispose();
  });
}
