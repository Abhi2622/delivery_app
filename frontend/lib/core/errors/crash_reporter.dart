import 'package:flutter/foundation.dart';
import '../config/app_env.dart';

/// Abstract interface — swap implementation for Firebase Crashlytics,
/// Sentry, or any other provider without touching call sites.
abstract class CrashReporter {
  Future<void> init();
  void recordError(Object error, StackTrace? stack, {String? context});
  void log(String message);
}

/// No-op reporter used in development / when crash reporting is disabled.
class _ConsoleCrashReporter implements CrashReporter {
  @override
  Future<void> init() async {}

  @override
  void recordError(Object error, StackTrace? stack, {String? context}) {
    debugPrint('[CrashReporter] ERROR${context != null ? ' ($context)' : ''}: $error');
    if (stack != null) debugPrint(stack.toString());
  }

  @override
  void log(String message) => debugPrint('[CrashReporter] $message');
}

/// Singleton — resolved at startup based on AppEnv.enableCrashReporting.
/// Replace _ConsoleCrashReporter with your real provider (e.g. FirebaseCrashlytics).
CrashReporter buildCrashReporter() {
  if (AppEnv.enableCrashReporting) {
    // TODO: return FirebaseCrashlyticsCrashReporter();
    return _ConsoleCrashReporter();
  }
  return _ConsoleCrashReporter();
}
