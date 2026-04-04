import 'package:dio/dio.dart';
import '../../../../core/constants/api_constants.dart';
import '../models/user_model.dart';

abstract class AuthRemoteDatasource {
  Future<({UserModel user, String accessToken, String refreshToken})> login(String email, String password);
  Future<({UserModel user, String accessToken, String refreshToken})> register(String name, String email, String phone, String password);
  Future<({UserModel user, String accessToken, String refreshToken})> phoneAuth(String phone, String name);
  Future<void> logout();
}

class AuthRemoteDatasourceImpl implements AuthRemoteDatasource {
  final Dio _dio;
  AuthRemoteDatasourceImpl(this._dio);

  @override
  Future<({UserModel user, String accessToken, String refreshToken})> login(String email, String password) async {
    final response = await _dio.post(ApiConstants.login, data: {'email': email, 'password': password});
    return (
      user: UserModel.fromJson(response.data['user']),
      accessToken: response.data['access_token'] as String,
      refreshToken: response.data['refresh_token'] as String,
    );
  }

  @override
  Future<({UserModel user, String accessToken, String refreshToken})> register(
      String name, String email, String phone, String password) async {
    final response = await _dio.post(ApiConstants.register, data: {
      'name': name,
      'email': email,
      'phone': phone,
      'password': password,
    });
    return (
      user: UserModel.fromJson(response.data['user']),
      accessToken: response.data['access_token'] as String,
      refreshToken: response.data['refresh_token'] as String,
    );
  }

  @override
  Future<({UserModel user, String accessToken, String refreshToken})> phoneAuth(String phone, String name) async {
    final response = await _dio.post('/auth/phone', data: {'phone': phone, 'name': name});
    return (
      user: UserModel.fromJson(response.data['user']),
      accessToken: response.data['access_token'] as String,
      refreshToken: response.data['refresh_token'] as String,
    );
  }

  @override
  Future<void> logout() async {
    await _dio.post(ApiConstants.logout);
  }
}
