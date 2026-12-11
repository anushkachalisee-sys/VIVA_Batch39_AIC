import '../../../../shared/domain/entities/user_entity.dart';
import '../repositories/auth_repository.dart';

/// Use case for updating allowed profile fields for an authenticated user.
class UpdateUserProfileUseCase {
  final AuthRepository _repository;

  const UpdateUserProfileUseCase(this._repository);

  Future<UserEntity> execute({
    required String uid,
    String? displayName,
    String? photoUrl,
    bool? isProfileComplete,
  }) {
    return _repository.updateUserProfile(
      uid: uid,
      displayName: displayName,
      photoUrl: photoUrl,
      isProfileComplete: isProfileComplete,
    );
  }
}
