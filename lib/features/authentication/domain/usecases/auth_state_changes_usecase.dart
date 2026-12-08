import '../../../../shared/domain/entities/user_entity.dart';
import '../repositories/auth_repository.dart';

/// Use case for listening to real-time authentication state changes.
class AuthStateChangesUseCase {
  final AuthRepository _repository;

  const AuthStateChangesUseCase(this._repository);

  Stream<UserEntity?> execute() {
    return _repository.authStateChanges;
  }
}
