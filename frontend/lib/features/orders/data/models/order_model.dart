import '../../domain/entities/order.dart';

class OrderItemModel extends OrderItem {
  const OrderItemModel({
    required super.id,
    required super.menuItemId,
    required super.name,
    required super.quantity,
    required super.price,
  });

  factory OrderItemModel.fromJson(Map<String, dynamic> j) => OrderItemModel(
        id: j['id'] as int,
        menuItemId: j['menu_item_id'] as int,
        name: j['name'] as String,
        quantity: j['quantity'] as int,
        price: (j['price'] as num).toDouble(),
      );
}

class OrderModel extends Order {
  const OrderModel({
    required super.id,
    required super.restaurantId,
    required super.status,
    required super.total,
    required super.items,
    required super.createdAt,
  });

  factory OrderModel.fromJson(Map<String, dynamic> j) => OrderModel(
        id: j['id'] as int,
        restaurantId: j['restaurant_id'] as int,
        status: j['status'] as String,
        total: (j['total'] as num).toDouble(),
        items: (j['items'] as List? ?? []).map((e) => OrderItemModel.fromJson(e)).toList(),
        createdAt: DateTime.parse(j['created_at'] as String),
      );
}
