import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';
import '../models/user_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDatasource _remote;
  final FlutterSecureStorage _storage;

  AuthRepositoryImpl(this._remote, this._storage);

  @override
  Future<({User user, String accessToken, String refreshToken})> login(String email, String password) async {
    final result = await _remote.login(email, password);
    await _saveTokens(result.accessToken, result.refreshToken);
    return (user: result.user as User, accessToken: result.accessToken, refreshToken: result.refreshToken);
  }

  @override
  Future<({User user, String accessToken, String refreshToken})> register(
      String name, String email, String phone, String password) async {
    final result = await _remote.register(name, email, phone, password);
    await _saveTokens(result.accessToken, result.refreshToken);
    return (user: result.user as User, accessToken: result.accessToken, refreshToken: result.refreshToken);
  }

  @override
  Future<({User user, String accessToken, String refreshToken})> phoneAuth(String phone, String name) async {
    final result = await _remote.phoneAuth(phone, name);
    await _saveTokens(result.accessToken, result.refreshToken);
    return (user: result.user as User, accessToken: result.accessToken, refreshToken: result.refreshToken);
  }

  @override
  Future<void> logout() async {
    try {
      await _remote.logout();
    } finally {
      await _storage.deleteAll();
    }
  }

  @override
  Future<User?> getCachedUser() async {
    final token = await _storage.read(key: 'access_token');
    return token != null ? null : null; // Extend later with local user cache
  }

  Future<void> _saveTokens(String access, String refresh) async {
    await _storage.write(key: 'access_token', value: access);
    await _storage.write(key: 'refresh_token', value: refresh);
  }
}
