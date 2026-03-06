// Fill your OAuth client IDs here. Do NOT commit secrets/publicly share client secrets.
class OAuthConfig {
  // Android: not required here but keep for reference
  static const String androidClientId =
      '<ANDROID_OAUTH_CLIENT_ID.apps.googleusercontent.com>';

  // iOS: REVERSED_CLIENT_ID goes to ios/Runner/Info.plist CFBundleURLTypes
  static const String iOSReversedClientId =
      'com.googleusercontent.apps.YOUR_IOS_CLIENT_ID_PREFIX';

  // Web: set your Web OAuth client ID (e.g. XXXXX.apps.googleusercontent.com)
  static const String webClientId =
      '<YOUR_WEB_CLIENT_ID.apps.googleusercontent.com>';
}
