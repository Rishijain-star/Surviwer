abstract final class AppConfig {
  static const apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://surviwer-production.up.railway.app',
  );
  static const firebaseEnabled =
      String.fromEnvironment('FIREBASE_ENABLED', defaultValue: 'false') ==
      'true';
  static const allowOfflineAccess =
      String.fromEnvironment('ALLOW_OFFLINE_ACCESS', defaultValue: 'true') ==
      'true';
  static const apiConnectTimeout = Duration(seconds: 15);
  static const apiReceiveTimeout = Duration(seconds: 30);
}
