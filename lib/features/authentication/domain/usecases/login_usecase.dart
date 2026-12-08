import '../../../../shared/domain/entities/user_entity.dart';
import '../../../../shared/enums/auth_role.dart';
import '../repositories/auth_repository.dart';

/// Use case for logging in a user with email and password.
class LoginUseCase {
  final AuthRepository _repository;

  const LoginUseCase(this._repository);

  Future<UserEntity> execute({
    required String email,
    required String password,
    AuthRole? expectedRole,
  }) {
    return _repository.loginWithEmailAndPassword(
      email: email,
      password: password,
      expectedRole: expectedRole,
    );
  }
}
