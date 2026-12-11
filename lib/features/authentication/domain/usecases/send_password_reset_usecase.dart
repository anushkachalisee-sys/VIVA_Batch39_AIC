import '../repositories/auth_repository.dart';

/// Use case for requesting a password reset email.
class SendPasswordResetUseCase {
  final AuthRepository _repository;

  const SendPasswordResetUseCase(this._repository);

  Future<void> execute({required String email}) {
    return _repository.sendPasswordResetEmail(email: email);
  }
}
