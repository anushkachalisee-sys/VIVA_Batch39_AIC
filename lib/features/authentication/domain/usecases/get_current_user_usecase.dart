import '../../../../shared/domain/entities/user_entity.dart';
import '../repositories/auth_repository.dart';

/// Use case for fetching the currently logged-in user entity.
class GetCurrentUserUseCase {
  final AuthRepository _repository;

  const GetCurrentUserUseCase(this._repository);

  Future<UserEntity?> execute() {
    return _repository.getCurrentUser();
  }
}
