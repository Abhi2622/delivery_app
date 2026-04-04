import '../entities/restaurant.dart';
import '../repositories/restaurant_repository.dart';

class GetCategoriesUsecase {
  final RestaurantRepository _repository;
  GetCategoriesUsecase(this._repository);

  Future<List<Category>> call() => _repository.getCategories();
}
