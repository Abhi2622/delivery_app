import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';

import '../network/dio_client.dart';
import '../../features/auth/data/datasources/auth_remote_datasource.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/login_usecase.dart';
import '../../features/auth/domain/usecases/register_usecase.dart';
import '../../features/auth/domain/usecases/logout_usecase.dart';
import '../../features/auth/presentation/providers/auth_provider.dart';

import '../../features/home/data/datasources/restaurant_remote_datasource.dart';
import '../../features/home/data/repositories/restaurant_repository_impl.dart';
import '../../features/home/domain/repositories/restaurant_repository.dart';
import '../../features/home/domain/usecases/get_restaurants_usecase.dart';
import '../../features/home/domain/usecases/get_categories_usecase.dart';
import '../../features/home/presentation/providers/home_provider.dart';

import '../../features/orders/data/datasources/order_remote_datasource.dart';
import '../../features/orders/data/repositories/order_repository_impl.dart';
import '../../features/orders/domain/repositories/order_repository.dart';
import '../../features/orders/domain/usecases/create_order_usecase.dart';
import '../../features/orders/domain/usecases/get_orders_usecase.dart';
import '../../features/orders/presentation/providers/order_provider.dart';

import '../../features/cart/presentation/providers/cart_provider.dart';
import '../../features/profile/presentation/providers/profile_provider.dart';
import '../providers/location_provider.dart';

final sl = GetIt.instance;

Future<void> setupDependencies() async {
  // Core
  sl.registerLazySingleton<FlutterSecureStorage>(() => const FlutterSecureStorage());
  sl.registerLazySingleton<DioClient>(() => DioClient(sl()));

  // Auth
  sl.registerLazySingleton<AuthRemoteDatasource>(() => AuthRemoteDatasourceImpl(sl<DioClient>().dio));
  sl.registerLazySingleton<AuthRepository>(() => AuthRepositoryImpl(sl(), sl()));
  sl.registerLazySingleton(() => LoginUsecase(sl()));
  sl.registerLazySingleton(() => RegisterUsecase(sl()));
  sl.registerLazySingleton(() => LogoutUsecase(sl()));
  sl.registerLazySingleton(() => AuthProvider(loginUsecase: sl(), registerUsecase: sl(), logoutUsecase: sl(), authRepository: sl()));

  // Home / Restaurants
  sl.registerLazySingleton<RestaurantRemoteDatasource>(() => RestaurantRemoteDatasourceImpl(sl<DioClient>().dio));
  sl.registerLazySingleton<RestaurantRepository>(() => RestaurantRepositoryImpl(sl()));
  sl.registerLazySingleton(() => GetRestaurantsUsecase(sl()));
  sl.registerLazySingleton(() => GetCategoriesUsecase(sl()));
  sl.registerFactory(() => HomeProvider(getRestaurantsUsecase: sl(), getCategoriesUsecase: sl()));

  // Orders
  sl.registerLazySingleton<OrderRemoteDatasource>(() => OrderRemoteDatasourceImpl(sl<DioClient>().dio));
  sl.registerLazySingleton<OrderRepository>(() => OrderRepositoryImpl(sl()));
  sl.registerLazySingleton(() => CreateOrderUsecase(sl()));
  sl.registerLazySingleton(() => GetOrdersUsecase(sl()));
  sl.registerFactory(() => OrderProvider(createOrderUsecase: sl(), getOrdersUsecase: sl()));

  // Cart
  sl.registerLazySingleton(() => CartProvider());

  // Profile
  sl.registerLazySingleton(() => ProfileProvider(sl<DioClient>().dio));

  // Location
  sl.registerLazySingleton(() => LocationProvider());
}
