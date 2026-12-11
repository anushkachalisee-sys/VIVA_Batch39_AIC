import '../../../../shared/domain/entities/user_entity.dart';
import '../../../../shared/enums/auth_role.dart';
import '../repositories/auth_repository.dart';

/// Use case for registering a new listener or artist user.
class RegisterUseCase {
  final AuthRepository _repository;

  const RegisterUseCase(this._repository);

  Future<UserEntity> execute({
    required String email,
    required String password,
    required String displayName,
    required AuthRole role,
    String? bio,
    String? genre,
    String? artistType,
  }) {
    return _repository.registerWithEmailAndPassword(
      email: email,
      password: password,
      displayName: displayName,
      role: role,
      bio: bio,
      genre: genre,
      artistType: artistType,
    );
  }
}
