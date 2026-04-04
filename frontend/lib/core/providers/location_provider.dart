import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import '../services/location_service.dart';

class LocationProvider extends ChangeNotifier {
  String? _currentAddress;
  Position? _currentPosition;
  bool _isLoading = false;
  String? _error;

  String? get currentAddress => _currentAddress;
  Position? get currentPosition => _currentPosition;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchCurrentLocation() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final position = await LocationService.getCurrentPosition();
      _currentPosition = position;
      
      final address = await LocationService.getAddressFromLatLng(
        position.latitude,
        position.longitude,
      );
      _currentAddress = address;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void updateAddress(String address, Position position) {
    _currentAddress = address;
    _currentPosition = position;
    notifyListeners();
  }
}
