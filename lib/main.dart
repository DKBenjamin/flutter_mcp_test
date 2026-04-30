import 'package:app_links/app_links.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_mcp_test/core/constants/supabase_constants.dart';
import 'package:flutter_mcp_test/core/deep_link_handler.dart';
import 'package:flutter_mcp_test/app.dart';

final _appLinks = AppLinks();

Future<void> _setupDeepLinks() async {
  // Handle link when app is cold-started from a deep link
  final initialUri = await _appLinks.getInitialLink();
  if (initialUri != null && DeepLinkHandler.isAuthCallback(initialUri)) {
    await Supabase.instance.client.auth.getSessionFromUrl(initialUri);
  }

  // Handle links while app is running
  _appLinks.uriLinkStream.listen((uri) {
    if (DeepLinkHandler.isAuthCallback(uri)) {
      Supabase.instance.client.auth.getSessionFromUrl(uri);
    }
  });
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: SupabaseConstants.supabaseUrl,
    anonKey: SupabaseConstants.supabaseAnonKey,
  );
  await _setupDeepLinks();
  runApp(const ProviderScope(child: App()));
}
