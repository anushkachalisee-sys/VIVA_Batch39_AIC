import '../../../../shared/domain/entities/user_entity.dart';
import '../repositories/listener_profile_repository.dart';

/// Use case for completing an existing incomplete listener profile.
class CompleteListenerProfileUseCase {
  final ListenerProfileRepository _repository;

  const CompleteListenerProfileUseCase(this._repository);

  Future<UserEntity> execute({
    required String displayName,
    required String username,
    String? bio,
    String? location,
  }) {
    return _repository.completeListenerProfile(
      displayName: displayName,
      username: username,
      bio: bio,
      location: location,
    );
  }
}
