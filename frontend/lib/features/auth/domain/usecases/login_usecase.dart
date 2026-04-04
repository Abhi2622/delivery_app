import '../entities/user.dart';
import '../repositories/auth_repository.dart';

class LoginUsecase {
  final AuthRepository _repository;
  LoginUsecase(this._repository);

  Future<({User user, String accessToken, String refreshToken})> call(String email, String password) {
    return _repository.login(email, password);
  }
}
