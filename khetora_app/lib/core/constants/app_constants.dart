class AppConstants {
  AppConstants._();

  static const String appName = 'Khetora';
  /// DEBUG-ONLY test numbers -> fixed OTP, must match backend's DEV_TEST_PHONE_OTPS exactly.
  static const Map<String, String> devTestPhoneOtps = {
    '7307185487': '123456',
    '9999999999': '123456',
    '8888888888': '123456',
  };

  /// Base URL for the Django REST API. Point this at your deployed backend,
  /// e.g. https://api.khetora.com/api/v1 - mirroring how tcagro.com is served
  /// behind Nginx/Certbot on your VPS.
  static const String apiBaseUrl = 'http://10.132.38.117/api/v1';

  /// WebSocket base URL for realtime chat (Django Channels/Daphne behind Nginx).
  static const String wsBaseUrl = 'ws://10.132.38.117/ws';

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 20);

  static const int defaultPageSize = 20;
  static const double defaultSearchRadiusKm = 25;

  // Hive box names
  static const String hiveAuthBox = 'auth_box';
  static const String hiveCacheBox = 'cache_box';
  static const String hiveSettingsBox = 'settings_box';

  // Secure storage keys
  static const String keyAccessToken = 'access_token';
  static const String keyRefreshToken = 'refresh_token';

  static const List<String> supportedLanguages = ['en', 'hi', 'pa'];
}
