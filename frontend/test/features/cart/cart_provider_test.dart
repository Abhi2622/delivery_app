import 'package:flutter_test/flutter_test.dart';
import 'package:delivery_app/features/cart/presentation/providers/cart_provider.dart';
import 'package:delivery_app/features/home/domain/entities/restaurant.dart';

MenuItem _item(int id, double price) => MenuItem(
      id: id,
      restaurantId: 1,
      name: 'Item $id',
      description: '',
      price: price,
      imageUrl: '',
      isAvailable: true,
    );

void main() {
  group('CartProvider', () {
    test('starts empty', () {
      final cart = CartProvider();
      expect(cart.isEmpty, isTrue);
      expect(cart.itemCount, 0);
      expect(cart.total, 0.0);
    });

    test('addItem increments count and total', () {
      final cart = CartProvider();
      cart.addItem(_item(1, 10.0));
      expect(cart.itemCount, 1);
      expect(cart.total, 10.0);
    });

    test('addItem same item increments quantity', () {
      final cart = CartProvider();
      cart.addItem(_item(1, 10.0));
      cart.addItem(_item(1, 10.0));
      expect(cart.itemCount, 2);
      expect(cart.items.length, 1);
      expect(cart.total, 20.0);
    });

    test('removeItem decrements quantity', () {
      final cart = CartProvider();
      cart.addItem(_item(1, 5.0));
      cart.addItem(_item(1, 5.0));
      cart.removeItem(1);
      expect(cart.itemCount, 1);
      expect(cart.total, 5.0);
    });

    test('removeItem removes entry when quantity reaches 0', () {
      final cart = CartProvider();
      cart.addItem(_item(1, 5.0));
      cart.removeItem(1);
      expect(cart.isEmpty, isTrue);
    });

    test('clear empties cart', () {
      final cart = CartProvider();
      cart.addItem(_item(1, 5.0));
      cart.addItem(_item(2, 3.0));
      cart.clear();
      expect(cart.isEmpty, isTrue);
      expect(cart.restaurantId, isNull);
    });

    test('adding item from different restaurant clears previous items', () {
      final cart = CartProvider();
      cart.addItem(_item(1, 5.0));

      final differentRestaurantItem = MenuItem(
        id: 99,
        restaurantId: 99, // different restaurant
        name: 'Other',
        description: '',
        price: 12.0,
        imageUrl: '',
        isAvailable: true,
      );
      cart.addItem(differentRestaurantItem);

      expect(cart.items.length, 1);
      expect(cart.restaurantId, 99);
      expect(cart.total, 12.0);
    });

    test('total calculates correctly for multiple items', () {
      final cart = CartProvider();
      cart.addItem(_item(1, 9.99));
      cart.addItem(_item(1, 9.99));
      cart.addItem(_item(2, 4.50));

      expect(cart.total, closeTo(9.99 * 2 + 4.50, 0.001));
    });
  });
}
