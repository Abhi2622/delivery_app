import '../../domain/entities/restaurant.dart';

class CategoryModel extends Category {
  const CategoryModel({required super.id, required super.name, required super.icon});

  factory CategoryModel.fromJson(Map<String, dynamic> j) => CategoryModel(
        id: j['id'] as int,
        name: j['name'] as String,
        icon: (j['icon'] ?? '') as String,
      );
}

class RestaurantModel extends Restaurant {
  const RestaurantModel({
    required super.id,
    required super.name,
    required super.category,
    required super.rating,
    required super.imageUrl,
    required super.isOpen,
    super.distance,
  });

  factory RestaurantModel.fromJson(Map<String, dynamic> j) => RestaurantModel(
        id: j['id'] as int,
        name: j['name'] as String,
        category: CategoryModel.fromJson(j['category'] as Map<String, dynamic>),
        rating: (j['rating'] as num).toDouble(),
        imageUrl: (j['image_url'] ?? '') as String,
        isOpen: (j['is_open'] ?? true) as bool,
        distance: j['distance'] != null ? (j['distance'] as num).toDouble() : null,
      );
}

class MenuItemModel extends MenuItem {
  const MenuItemModel({
    required super.id,
    required super.restaurantId,
    required super.name,
    required super.description,
    required super.price,
    required super.imageUrl,
    required super.isAvailable,
  });

  factory MenuItemModel.fromJson(Map<String, dynamic> j) => MenuItemModel(
        id: j['id'] as int,
        restaurantId: j['restaurant_id'] as int,
        name: j['name'] as String,
        description: (j['description'] ?? '') as String,
        price: (j['price'] as num).toDouble(),
        imageUrl: (j['image_url'] ?? '') as String,
        isAvailable: (j['is_available'] ?? true) as bool,
      );
}
