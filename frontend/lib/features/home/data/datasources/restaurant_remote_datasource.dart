import 'package:dio/dio.dart';
import '../../../../core/constants/api_constants.dart';
import '../models/restaurant_model.dart';

abstract class RestaurantRemoteDatasource {
  Future<({List<RestaurantModel> data, int total})> getRestaurants({String search, int? categoryId, double? lat, double? lng, int page, int limit});
  Future<RestaurantModel> getRestaurant(int id);
  Future<List<MenuItemModel>> getMenu(int restaurantId);
  Future<List<CategoryModel>> getCategories();
}

class RestaurantRemoteDatasourceImpl implements RestaurantRemoteDatasource {
  final Dio _dio;
  RestaurantRemoteDatasourceImpl(this._dio);

  @override
  Future<({List<RestaurantModel> data, int total})> getRestaurants({
    String search = '',
    int? categoryId,
    double? lat,
    double? lng,
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final response = await _dio.get(ApiConstants.restaurants, queryParameters: {
        if (search.isNotEmpty) 'search': search,
        if (categoryId != null) 'category_id': categoryId,
        if (lat != null) 'lat': lat,
        if (lng != null) 'lng': lng,
        'page': page,
        'limit': limit,
      });
      final list = (response.data['data'] as List).map((e) => RestaurantModel.fromJson(e)).toList();
      return (data: list, total: response.data['total'] as int);
    } on DioException catch (e) {
      // ignore: avoid_print
      print('[getRestaurants] DioException: ${e.type} | status: ${e.response?.statusCode} | message: ${e.message} | url: ${e.requestOptions.uri} | response: ${e.response?.data}');
      rethrow;
    } catch (e) {
      // ignore: avoid_print
      print('[getRestaurants] Unexpected error: $e');
      rethrow;
    }
  }

  @override
  Future<RestaurantModel> getRestaurant(int id) async {
    try {
      final response = await _dio.get('${ApiConstants.restaurants}/$id');
      return RestaurantModel.fromJson(response.data);
    } on DioException catch (e) {
      // ignore: avoid_print
      print('[getRestaurant] DioException: ${e.type} | status: ${e.response?.statusCode} | message: ${e.message} | url: ${e.requestOptions.uri} | response: ${e.response?.data}');
      rethrow;
    } catch (e) {
      // ignore: avoid_print
      print('[getRestaurant] Unexpected error: $e');
      rethrow;
    }
  }

  @override
  Future<List<MenuItemModel>> getMenu(int restaurantId) async {
    try {
      final response = await _dio.get('${ApiConstants.restaurants}/$restaurantId/menu');
      return (response.data['items'] as List).map((e) => MenuItemModel.fromJson(e)).toList();
    } on DioException catch (e) {
      // ignore: avoid_print
      print('[getMenu] DioException: ${e.type} | status: ${e.response?.statusCode} | message: ${e.message} | url: ${e.requestOptions.uri} | response: ${e.response?.data}');
      rethrow;
    } catch (e) {
      // ignore: avoid_print
      print('[getMenu] Unexpected error: $e');
      rethrow;
    }
  }

  @override
  Future<List<CategoryModel>> getCategories() async {
    final response = await _dio.get(ApiConstants.categories);
    return (response.data['categories'] as List).map((e) => CategoryModel.fromJson(e)).toList();
  }
}
