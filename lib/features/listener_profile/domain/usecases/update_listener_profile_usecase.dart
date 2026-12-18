import '../../../../shared/domain/entities/user_entity.dart';
import '../repositories/listener_profile_repository.dart';

/// Use case for partially updating an authenticated listener's profile.
class UpdateListenerProfileUseCase {
  final ListenerProfileRepository _repository;

  const UpdateListenerProfileUseCase(this._repository);

  Future<UserEntity> execute({
    String? displayName,
    String? username,
    String? bio,
    String? location,
  }) {
    return _repository.updateListenerProfile(
      displayName: displayName,
      username: username,
      bio: bio,
      location: location,
    );
  }
}
