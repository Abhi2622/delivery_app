import 'package:flutter/foundation.dart' hide Category;
import '../../domain/entities/restaurant.dart';
import '../../domain/usecases/get_restaurants_usecase.dart';
import '../../domain/usecases/get_categories_usecase.dart';

enum HomeStatus { initial, loading, loaded, error }

class HomeProvider extends ChangeNotifier {
  final GetRestaurantsUsecase getRestaurantsUsecase;
  final GetCategoriesUsecase getCategoriesUsecase;

  HomeProvider({required this.getRestaurantsUsecase, required this.getCategoriesUsecase});

  HomeStatus _status = HomeStatus.initial;
  List<Restaurant> _restaurants = [];
  List<Category> _categories = [];
  int _selectedCategoryId = 0;
  String _searchQuery = '';
  double? _lat;
  double? _lng;
  String? _error;

  HomeStatus get status => _status;
  List<Restaurant> get restaurants => _restaurants;
  List<Category> get categories => _categories;
  int get selectedCategoryId => _selectedCategoryId;
  String? get error => _error;

  Future<void> loadInitial({double? lat, double? lng}) async {
    _status = HomeStatus.loading;
    notifyListeners();
    _lat = lat;
    _lng = lng;
    try {
      final results = await Future.wait([
        getRestaurantsUsecase(lat: _lat, lng: _lng),
        getCategoriesUsecase(),
      ]);
      _restaurants = (results[0] as ({List<Restaurant> data, int total})).data;
      _categories = results[1] as List<Category>;
      _status = HomeStatus.loaded;
    } catch (e) {
      _error = e.toString();
      _status = HomeStatus.error;
    }
    notifyListeners();
  }

  Future<void> search(String query) async {
    _searchQuery = query;
    await _fetchRestaurants(lat: _lat, lng: _lng);
  }

  Future<void> selectCategory(int categoryId) async {
    _selectedCategoryId = categoryId == _selectedCategoryId ? 0 : categoryId;
    await _fetchRestaurants(lat: _lat, lng: _lng);
  }

  Future<void> _fetchRestaurants({double? lat, double? lng}) async {
    _status = HomeStatus.loading;
    notifyListeners();
    try {
      final result = await getRestaurantsUsecase(
        search: _searchQuery,
        categoryId: _selectedCategoryId > 0 ? _selectedCategoryId : null,
        lat: lat,
        lng: lng,
      );
      _restaurants = result.data;
      _status = HomeStatus.loaded;
    } catch (e) {
      _error = e.toString();
      _status = HomeStatus.error;
    }
    notifyListeners();
  }
}
