import 'package:flutter_test/flutter_test.dart';
import 'package:delivery_app/features/auth/domain/entities/user.dart';
import 'package:delivery_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:delivery_app/features/auth/domain/usecases/login_usecase.dart';
import 'package:delivery_app/features/auth/domain/usecases/register_usecase.dart';
import 'package:delivery_app/features/auth/domain/usecases/logout_usecase.dart';
import 'package:delivery_app/features/auth/presentation/providers/auth_provider.dart';

// ---------- fake repo ----------

class FakeAuthRepository implements AuthRepository {
  bool shouldFail;
  String failMessage;
  FakeAuthRepository({this.shouldFail = false, this.failMessage = 'error'});

  @override
  Future<({User user, String accessToken, String refreshToken})> login(
      String email, String password) async {
    if (shouldFail) throw Exception(failMessage);
    return (
      user: User(id: 1, name: 'Test', email: email, phone: '', role: 'customer'),
      accessToken: 'access',
      refreshToken: 'refresh',
    );
  }

  @override
  Future<({User user, String accessToken, String refreshToken})> register(
      String name, String email, String phone, String password) async {
    if (shouldFail) throw Exception(failMessage);
    return (
      user: User(id: 2, name: name, email: email, phone: phone, role: 'customer'),
      accessToken: 'access',
      refreshToken: 'refresh',
    );
  }

  @override
  Future<({User user, String accessToken, String refreshToken})> phoneAuth(
      String phone, String name) async {
    if (shouldFail) throw Exception(failMessage);
    return (
      user: User(id: 3, name: name, email: '', phone: phone, role: 'customer'),
      accessToken: 'access',
      refreshToken: 'refresh',
    );
  }

  @override
  Future<void> logout() async {}

  @override
  Future<User?> getCachedUser() async => null;
}

// ---------- helpers ----------

AuthProvider buildProvider({bool shouldFail = false, String failMessage = 'error'}) {
  final repo = FakeAuthRepository(shouldFail: shouldFail, failMessage: failMessage);
  return AuthProvider(
    loginUsecase: LoginUsecase(repo),
    registerUsecase: RegisterUsecase(repo),
    logoutUsecase: LogoutUsecase(repo),
    authRepository: repo,
  );
}

// ---------- tests ----------

void main() {
  group('AuthProvider — register', () {
    test('sets authenticated status on success', () async {
      final provider = buildProvider();
      await provider.register('Alice', 'alice@example.com', '123', 'pass');

      expect(provider.status, AuthStatus.authenticated);
      expect(provider.user?.name, 'Alice');
    });

    test('sets error status on failure', () async {
      final provider =
          buildProvider(shouldFail: true, failMessage: 'email already registered');
      await provider.register('Alice', 'alice@example.com', '', 'pass');

      expect(provider.status, AuthStatus.error);
      expect(provider.errorMessage, contains('already in use'));
    });
  });

  group('AuthProvider — logout', () {
    test('clears user and sets unauthenticated', () async {
      final provider = buildProvider();
      await provider.register('Test', 'test@example.com', '123', 'pass');
      expect(provider.isAuthenticated, isTrue);

      await provider.logout();
      expect(provider.status, AuthStatus.unauthenticated);
      expect(provider.user, isNull);
    });
  });
}
