import '../entities/user.dart';
import '../repositories/auth_repository.dart';

class RegisterUsecase {
  final AuthRepository _repository;
  RegisterUsecase(this._repository);

  Future<({User user, String accessToken, String refreshToken})> call(
      String name, String email, String phone, String password) {
    return _repository.register(name, email, phone, password);
  }
}
