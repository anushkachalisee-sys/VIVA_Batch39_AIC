import '../../../../shared/domain/entities/user_entity.dart';
import '../repositories/listener_profile_repository.dart';

/// Use case for removing a listener's profile avatar from Storage and Firestore.
class RemoveListenerAvatarUseCase {
  final ListenerProfileRepository _repository;

  const RemoveListenerAvatarUseCase(this._repository);

  Future<UserEntity> execute() {
    return _repository.removeAvatar();
  }
}
