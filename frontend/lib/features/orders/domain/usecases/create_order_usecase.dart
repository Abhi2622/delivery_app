import '../entities/order.dart';
import '../repositories/order_repository.dart';

class CreateOrderUsecase {
  final OrderRepository _repository;
  CreateOrderUsecase(this._repository);

  Future<Order> call({
    required int restaurantId,
    required int addressId,
    required List<Map<String, dynamic>> items,
  }) {
    return _repository.createOrder(restaurantId: restaurantId, addressId: addressId, items: items);
  }
}
