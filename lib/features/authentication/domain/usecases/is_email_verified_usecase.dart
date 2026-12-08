import '../repositories/auth_repository.dart';

/// Use case for checking whether the currently signed-in user's email is verified.
class IsEmailVerifiedUseCase {
  final AuthRepository _repository;

  const IsEmailVerifiedUseCase(this._repository);

  Future<bool> execute() {
    return _repository.isEmailVerified();
  }
}
