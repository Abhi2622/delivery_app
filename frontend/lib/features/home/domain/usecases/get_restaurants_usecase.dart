import '../entities/restaurant.dart';
import '../repositories/restaurant_repository.dart';

class GetRestaurantsUsecase {
  final RestaurantRepository _repository;
  GetRestaurantsUsecase(this._repository);

  Future<({List<Restaurant> data, int total})> call({
    String search = '',
    int? categoryId,
    int page = 1,
    int limit = 20,
  }) {
    return _repository.getRestaurants(search: search, categoryId: categoryId, page: page, limit: limit);
  }
}
