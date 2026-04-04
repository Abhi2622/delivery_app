class Category {
  final int id;
  final String name;
  final String icon;
  const Category({required this.id, required this.name, required this.icon});
}

class Restaurant {
  final int id;
  final String name;
  final Category category;
  final double rating;
  final String imageUrl;
  final bool isOpen;
  const Restaurant({
    required this.id,
    required this.name,
    required this.category,
    required this.rating,
    required this.imageUrl,
    required this.isOpen,
    this.distance,
  });
  final double? distance;
}

class MenuItem {
  final int id;
  final int restaurantId;
  final String name;
  final String description;
  final double price;
  final String imageUrl;
  final bool isAvailable;
  const MenuItem({
    required this.id,
    required this.restaurantId,
    required this.name,
    required this.description,
    required this.price,
    required this.imageUrl,
    required this.isAvailable,
  });
}
