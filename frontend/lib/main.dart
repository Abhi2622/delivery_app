import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/config/app_env.dart';
import 'core/errors/crash_reporter.dart';
import 'core/errors/global_error_handler.dart';
import 'core/utils/injection.dart';
import 'core/utils/router.dart';
import 'features/auth/presentation/providers/auth_provider.dart';
import 'features/home/presentation/providers/home_provider.dart';
import 'features/cart/presentation/providers/cart_provider.dart';
import 'features/orders/presentation/providers/order_provider.dart';
import 'core/theme/app_theme.dart';
import 'core/providers/location_provider.dart';
import 'features/profile/presentation/providers/profile_provider.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  final reporter = buildCrashReporter();
  await reporter.init();
  setupGlobalErrorHandling(reporter);

  // Show friendly error screen in release instead of red crash screen
  ErrorWidget.builder = (FlutterErrorDetails details) => AppErrorWidget(details: details);

  await setupDependencies();
  await sl<AuthProvider>().checkAuthState();
  runApp(const DeliveryApp());
}

class DeliveryApp extends StatelessWidget {
  const DeliveryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => sl<AuthProvider>()),
        ChangeNotifierProvider(create: (_) => sl<HomeProvider>()),
        ChangeNotifierProvider(create: (_) => sl<CartProvider>()),
        ChangeNotifierProvider(create: (_) => sl<OrderProvider>()),
        ChangeNotifierProvider(create: (_) => sl<LocationProvider>()),
        ChangeNotifierProvider(create: (_) => sl<ProfileProvider>()),
      ],
      child: MaterialApp.router(
        title: 'Delivery App',
        debugShowCheckedModeBanner: AppEnv.showDebugBanner,
        theme: AppTheme.light,
        routerConfig: appRouter,
      ),
    );
  }
}
