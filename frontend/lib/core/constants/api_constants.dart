import '../config/app_env.dart';

class ApiConstants {
  ApiConstants._();

  static String get baseUrl => AppEnv.apiBaseUrl;

  // Auth
  static const String register = '/auth/register';
  static const String login = '/auth/login';
  static const String refresh = '/auth/refresh';
  static const String logout = '/auth/logout';

  // Users
  static const String profile = '/users/me';
  static const String addresses = '/users/me/addresses';

  // Restaurants
  static const String restaurants = '/restaurants';
  static const String categories = '/categories';

  // Orders
  static const String orders = '/orders';
}
