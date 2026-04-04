import 'package:flutter/foundation.dart';
import '../../../home/domain/entities/restaurant.dart';

class CartItem {
  final MenuItem item;
  int quantity;
  CartItem({required this.item, this.quantity = 1});

  double get subtotal => item.price * quantity;
}

class CartProvider extends ChangeNotifier {
  final List<CartItem> _items = [];
  int? _restaurantId;

  List<CartItem> get items => List.unmodifiable(_items);
  int? get restaurantId => _restaurantId;
  bool get isEmpty => _items.isEmpty;
  int get itemCount => _items.fold(0, (sum, i) => sum + i.quantity);
  double get total => _items.fold(0.0, (sum, i) => sum + i.subtotal);

  int getQuantity(int itemId) {
    final index = _items.indexWhere((ci) => ci.item.id == itemId);
    return index >= 0 ? _items[index].quantity : 0;
  }

  void addItem(MenuItem item) {
    // Clear cart if adding from a different restaurant
    if (_restaurantId != null && _restaurantId != item.restaurantId) {
      _items.clear();
    }
    _restaurantId = item.restaurantId;

    final index = _items.indexWhere((ci) => ci.item.id == item.id);
    if (index >= 0) {
      _items[index].quantity++;
    } else {
      _items.add(CartItem(item: item));
    }
    notifyListeners();
  }

  void removeItem(int itemId) {
    final index = _items.indexWhere((ci) => ci.item.id == itemId);
    if (index < 0) return;
    if (_items[index].quantity > 1) {
      _items[index].quantity--;
    } else {
      _items.removeAt(index);
    }
    if (_items.isEmpty) _restaurantId = null;
    notifyListeners();
  }

  void clear() {
    _items.clear();
    _restaurantId = null;
    notifyListeners();
  }
}
