class OrderItem {
  final int id;
  final int menuItemId;
  final String name;
  final int quantity;
  final double price;
  const OrderItem({required this.id, required this.menuItemId, required this.name, required this.quantity, required this.price});
}

class Order {
  final int id;
  final int restaurantId;
  final String status;
  final double total;
  final List<OrderItem> items;
  final DateTime createdAt;
  const Order({
    required this.id,
    required this.restaurantId,
    required this.status,
    required this.total,
    required this.items,
    required this.createdAt,
  });
}
