import '../entities/restaurant.dart';
import '../repositories/restaurant_repository.dart';

class GetRestaurantsUsecase {
  final RestaurantRepository _repository;
  GetRestaurantsUsecase(this._repository);

  Future<({List<Restaurant> data, int total})> call({
    String search = '',
    int? categoryId,
    double? lat,
    double? lng,
    int page = 1,
    int limit = 20,
  }) {
    return _repository.getRestaurants(search: search, categoryId: categoryId, lat: lat, lng: lng, page: page, limit: limit);
  }
}
