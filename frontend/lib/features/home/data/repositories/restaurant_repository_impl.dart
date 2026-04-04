import '../../domain/entities/restaurant.dart';
import '../../domain/repositories/restaurant_repository.dart';
import '../datasources/restaurant_remote_datasource.dart';

class RestaurantRepositoryImpl implements RestaurantRepository {
  final RestaurantRemoteDatasource _remote;
  RestaurantRepositoryImpl(this._remote);

  @override
  Future<({List<Restaurant> data, int total})> getRestaurants({
    String search = '',
    int? categoryId,
    double? lat,
    double? lng,
    int page = 1,
    int limit = 20,
  }) async {
    final result = await _remote.getRestaurants(search: search, categoryId: categoryId, lat: lat, lng: lng, page: page, limit: limit);
    return (data: result.data, total: result.total);
  }

  @override
  Future<Restaurant> getRestaurant(int id) => _remote.getRestaurant(id);

  @override
  Future<List<MenuItem>> getMenu(int restaurantId) => _remote.getMenu(restaurantId);

  @override
  Future<List<Category>> getCategories() => _remote.getCategories();
}
