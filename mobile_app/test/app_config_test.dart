import 'package:flutter_test/flutter_test.dart';
import 'package:surviwer/app/config/app_config.dart';

void main() {
  test('API bearer authentication uses the configured production origin', () {
    expect(AppConfig.apiBaseUrl, 'https://surviwer-production.up.railway.app');
  });
}
