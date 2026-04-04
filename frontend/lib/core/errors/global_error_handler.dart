import 'dart:ui';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'crash_reporter.dart';

/// Call once from main() before runApp().
/// Captures all Flutter framework errors, async zone errors, and
/// platform dispatcher errors and routes them to [CrashReporter].
void setupGlobalErrorHandling(CrashReporter reporter) {
  // 1. Flutter framework errors (widget build failures, rendering errors)
  FlutterError.onError = (FlutterErrorDetails details) {
    reporter.recordError(details.exception, details.stack, context: 'FlutterError');
    if (kDebugMode) {
      FlutterError.presentError(details); // still print in debug
    }
  };

  // 2. Async / platform errors that escape the zone
  PlatformDispatcher.instance.onError = (error, stack) {
    reporter.recordError(error, stack, context: 'PlatformDispatcher');
    return true; // mark as handled
  };
}

/// A friendly error screen shown instead of the red crash screen in release.
class AppErrorWidget extends StatelessWidget {
  final FlutterErrorDetails details;
  const AppErrorWidget({super.key, required this.details});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              const Text(
                'Something went wrong',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'We\'ve been notified and are working on a fix.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey),
              ),
              if (kDebugMode) ...[
                const SizedBox(height: 16),
                Text(
                  details.exceptionAsString(),
                  style: const TextStyle(fontSize: 12, color: Colors.red),
                  textAlign: TextAlign.center,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
