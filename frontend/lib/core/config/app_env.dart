/// All compile-time environment values are injected via --dart-define.
/// Run with:
///   flutter run --dart-define-from-file=env/dev.json
///   flutter run --dart-define-from-file=env/staging.json
///   flutter build apk --dart-define-from-file=env/prod.json
class AppEnv {
  AppEnv._();

  static const String name =
      String.fromEnvironment('ENV_NAME', defaultValue: 'development');

  static const String apiBaseUrl =
      String.fromEnvironment('API_BASE_URL', defaultValue: 'http://localhost:8080/api/v1');

  static const bool enableCrashReporting =
      bool.fromEnvironment('ENABLE_CRASH_REPORTING', defaultValue: false);

  static const bool showDebugBanner =
      bool.fromEnvironment('SHOW_DEBUG_BANNER', defaultValue: true);

  static bool get isDev => name == 'development';
  static bool get isStaging => name == 'staging';
  static bool get isProd => name == 'production';
}
