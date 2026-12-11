import '../repositories/auth_repository.dart';

/// Use case for signing out the current user.
class SignOutUseCase {
  final AuthRepository _repository;

  const SignOutUseCase(this._repository);

  Future<void> execute() {
    return _repository.signOut();
  }
}
