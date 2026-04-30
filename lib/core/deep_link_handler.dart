class DeepLinkHandler {
  DeepLinkHandler._();

  static const _authScheme = 'io.yourapp';
  static const _authHost = 'auth-callback';

  static bool isAuthCallback(Uri uri) {
    return uri.scheme == _authScheme && uri.host == _authHost;
  }

  static bool isEmailVerification(Uri uri) {
    return isAuthCallback(uri) && uri.queryParameters['type'] == 'signup';
  }

  static bool isPasswordRecovery(Uri uri) {
    return isAuthCallback(uri) && uri.queryParameters['type'] == 'recovery';
  }

  static String? getTokenHash(Uri uri) {
    return uri.queryParameters['token_hash'];
  }
}
