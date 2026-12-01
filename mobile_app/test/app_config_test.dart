import 'package:flutter_test/flutter_test.dart';
import 'package:surviwer/app/config/app_config.dart';

void main() {
  test('Firebase is disabled by default until client configuration exists', () {
    expect(AppConfig.firebaseEnabled, isFalse);
    expect(AppConfig.apiBaseUrl, 'https://surviwer-production.up.railway.app');
  });
}
