import '../../domain/entities/order.dart';
import '../../domain/repositories/order_repository.dart';
import '../datasources/order_remote_datasource.dart';

class OrderRepositoryImpl implements OrderRepository {
  final OrderRemoteDatasource _remote;
  OrderRepositoryImpl(this._remote);

  @override
  Future<Order> createOrder({required int restaurantId, required int addressId, required List<Map<String, dynamic>> items}) {
    return _remote.createOrder(restaurantId: restaurantId, addressId: addressId, items: items);
  }

  @override
  Future<({List<Order> data, int total})> getOrders({int page = 1, int limit = 20}) async {
    final result = await _remote.getOrders(page: page, limit: limit);
    return (data: result.data, total: result.total);
  }

  @override
  Future<Order> getOrder(int id) => _remote.getOrder(id);

  @override
  Future<void> cancelOrder(int id) => _remote.cancelOrder(id);
}
