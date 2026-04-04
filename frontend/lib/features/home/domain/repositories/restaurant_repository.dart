import '../entities/restaurant.dart';

abstract class RestaurantRepository {
  Future<({List<Restaurant> data, int total})> getRestaurants({String search, int? categoryId, double? lat, double? lng, int page, int limit});
  Future<Restaurant> getRestaurant(int id);
  Future<List<MenuItem>> getMenu(int restaurantId);
  Future<List<Category>> getCategories();
}
