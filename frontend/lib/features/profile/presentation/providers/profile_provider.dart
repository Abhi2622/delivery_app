import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';
import '../../../home/domain/entities/restaurant.dart';
import '../../../home/data/models/restaurant_model.dart';
import '../../../../core/constants/api_constants.dart';
import '../../domain/entities/address.dart';


class ProfileProvider extends ChangeNotifier {
  final Dio _dio;
  ProfileProvider(this._dio);

  List<Address> _addresses = [];
  List<int> _favoriteIds = [];
  List<Restaurant> _favoriteRestaurants = [];
  bool _isLoading = false;
  String? _error;

  List<Address> get addresses => _addresses;
  List<int> get favoriteIds => _favoriteIds;
  List<Restaurant> get favoriteRestaurants => _favoriteRestaurants;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchAddresses() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _dio.get('/users/me/addresses');
      final list = (response.data['addresses'] as List)
          .map((e) => Address.fromJson(e))
          .toList();
      _addresses = list;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addAddress(String label, String fullAddress, double lat, double lng) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _dio.post('/users/me/addresses', data: {
        'label': label,
        'full_address': fullAddress,
        'lat': lat,
        'lng': lng,
      });
      await fetchAddresses();
    } catch (e) {
      _error = e.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> deleteAddress(int id) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _dio.delete('/users/me/addresses/$id');
      _addresses.removeWhere((a) => a.id == id);
    } catch (e) {
      _error = e.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateProfile(String name, String phone) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _dio.put(ApiConstants.profile, data: {
        'name': name,
        'phone': phone,
      });
    } catch (e) {
      _error = e.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> toggleFavorite(int restaurantId) async {
    try {
      await _dio.post('/users/me/favorites/$restaurantId');
      if (_favoriteIds.contains(restaurantId)) {
        _favoriteIds.remove(restaurantId);
      } else {
        _favoriteIds.add(restaurantId);
      }
      notifyListeners();
    } catch (e) {
      _error = e.toString();
    }
  }

  Future<bool> isFavorite(int restaurantId) async {
    try {
      final response = await _dio.get('/users/me/favorites/$restaurantId');
      return response.data['is_favorite'] as bool;
    } catch (_) {
      return false;
    }
  }

  Future<void> fetchFavorites() async {
    try {
      final response = await _dio.get('/users/me/favorites');
      final list = (response.data['data'] as List).map((e) => RestaurantModel.fromJson(e)).toList();
      _favoriteRestaurants = list;
      _favoriteIds = list.map((r) => r.id).toList();
      notifyListeners();
    } catch (e) {
      _error = e.toString();
    }
  }
}
