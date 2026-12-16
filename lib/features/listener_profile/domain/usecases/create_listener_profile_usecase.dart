import '../../../../shared/domain/entities/user_entity.dart';
import '../repositories/listener_profile_repository.dart';

/// Use case for creating a listener profile when no Firestore document exists yet.
class CreateListenerProfileUseCase {
  final ListenerProfileRepository _repository;

  const CreateListenerProfileUseCase(this._repository);

  Future<UserEntity> execute({
    required String displayName,
    required String username,
    String? bio,
    String? location,
  }) {
    return _repository.createListenerProfile(
      displayName: displayName,
      username: username,
      bio: bio,
      location: location,
    );
  }
}
