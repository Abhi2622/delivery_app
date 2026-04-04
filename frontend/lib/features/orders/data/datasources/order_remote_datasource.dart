import 'package:dio/dio.dart';
import '../../../../core/constants/api_constants.dart';
import '../models/order_model.dart';

abstract class OrderRemoteDatasource {
  Future<OrderModel> createOrder({required int restaurantId, required int addressId, required List<Map<String, dynamic>> items});
  Future<({List<OrderModel> data, int total})> getOrders({int page, int limit});
  Future<OrderModel> getOrder(int id);
  Future<void> cancelOrder(int id);
}

class OrderRemoteDatasourceImpl implements OrderRemoteDatasource {
  final Dio _dio;
  OrderRemoteDatasourceImpl(this._dio);

  @override
  Future<OrderModel> createOrder({required int restaurantId, required int addressId, required List<Map<String, dynamic>> items}) async {
    final response = await _dio.post(ApiConstants.orders, data: {
      'restaurant_id': restaurantId,
      'address_id': addressId,
      'items': items,
    });
    return OrderModel.fromJson(response.data);
  }

  @override
  Future<({List<OrderModel> data, int total})> getOrders({int page = 1, int limit = 20}) async {
    final response = await _dio.get(ApiConstants.orders, queryParameters: {'page': page, 'limit': limit});
    final list = (response.data['data'] as List).map((e) => OrderModel.fromJson(e)).toList();
    return (data: list, total: response.data['total'] as int);
  }

  @override
  Future<OrderModel> getOrder(int id) async {
    final response = await _dio.get('${ApiConstants.orders}/$id');
    return OrderModel.fromJson(response.data);
  }

  @override
  Future<void> cancelOrder(int id) async {
    await _dio.put('${ApiConstants.orders}/$id/cancel');
  }
}
