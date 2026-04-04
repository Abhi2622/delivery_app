import 'package:flutter_test/flutter_test.dart';
import 'package:delivery_app/core/config/app_env.dart';

void main() {
  group('AppEnv', () {
    test('default ENV_NAME is development', () {
      expect(AppEnv.name, 'development');
    });

    test('default apiBaseUrl is localhost', () {
      expect(AppEnv.apiBaseUrl, 'http://localhost:8080/api/v1');
    });

    test('isDev returns true for default config', () {
      expect(AppEnv.isDev, isTrue);
      expect(AppEnv.isStaging, isFalse);
      expect(AppEnv.isProd, isFalse);
    });

    test('enableCrashReporting defaults to false', () {
      expect(AppEnv.enableCrashReporting, isFalse);
    });
  });
}
