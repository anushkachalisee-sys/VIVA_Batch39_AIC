import '../repositories/auth_repository.dart';

/// Use case for sending an email verification to the currently signed-in user.
class SendEmailVerificationUseCase {
  final AuthRepository _repository;

  const SendEmailVerificationUseCase(this._repository);

  Future<void> execute() {
    return _repository.sendEmailVerification();
  }
}
