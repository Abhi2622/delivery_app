import 'package:flutter/foundation.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/utils/injection.dart';
import '../../domain/entities/order.dart';
import '../../domain/usecases/create_order_usecase.dart';
import '../../domain/usecases/get_orders_usecase.dart';

enum OrderStatus { initial, loading, loaded, error }

class OrderProvider extends ChangeNotifier {
  final CreateOrderUsecase createOrderUsecase;
  final GetOrdersUsecase getOrdersUsecase;

  OrderProvider({required this.createOrderUsecase, required this.getOrdersUsecase});

  OrderStatus _status = OrderStatus.initial;
  List<Order> _orders = [];
  Order? _lastCreatedOrder;
  String? _error;

  OrderStatus get status => _status;
  List<Order> get orders => _orders;
  Order? get lastCreatedOrder => _lastCreatedOrder;
  String? get error => _error;

  Future<bool> placeOrder({
    required int restaurantId,
    required int addressId,
    required List<Map<String, dynamic>> items,
  }) async {
    _status = OrderStatus.loading;
    notifyListeners();
    try {
      _lastCreatedOrder = await createOrderUsecase(
        restaurantId: restaurantId,
        addressId: addressId,
        items: items,
      );
      _status = OrderStatus.loaded;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _status = OrderStatus.error;
      notifyListeners();
      return false;
    }
  }

  Future<bool> placeOrderViaPayment({
    required String razorpayOrderId,
    required String razorpayPaymentId,
    required String razorpaySignature,
    required int restaurantId,
    required int addressId,
    required List<Map<String, dynamic>> items,
  }) async {
    _status = OrderStatus.loading;
    notifyListeners();
    try {
      final dio = sl<DioClient>().dio;
      final response = await dio.post('/payments/verify-and-place', data: {
        'razorpay_order_id': razorpayOrderId,
        'razorpay_payment_id': razorpayPaymentId,
        'razorpay_signature': razorpaySignature,
        'restaurant_id': restaurantId,
        'address_id': addressId,
        'items': items,
      });
      // Parse the created order from response if needed
      _status = OrderStatus.loaded;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _status = OrderStatus.error;
      notifyListeners();
      return false;
    }
  }

  Future<void> loadOrders() async {
    _status = OrderStatus.loading;
    notifyListeners();
    try {
      final result = await getOrdersUsecase();
      _orders = result.data;
      _status = OrderStatus.loaded;
    } catch (e) {
      _error = e.toString();
      _status = OrderStatus.error;
    }
    notifyListeners();
  }
}
