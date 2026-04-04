import '../entities/order.dart';

abstract class OrderRepository {
  Future<Order> createOrder({
    required int restaurantId,
    required int addressId,
    required List<Map<String, dynamic>> items,
  });
  Future<({List<Order> data, int total})> getOrders({int page, int limit});
  Future<Order> getOrder(int id);
  Future<void> cancelOrder(int id);
}
