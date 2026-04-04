import '../entities/order.dart';
import '../repositories/order_repository.dart';

class GetOrdersUsecase {
  final OrderRepository _repository;
  GetOrdersUsecase(this._repository);

  Future<({List<Order> data, int total})> call({int page = 1, int limit = 20}) {
    return _repository.getOrders(page: page, limit: limit);
  }
}
