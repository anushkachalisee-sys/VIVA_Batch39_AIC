import '../../../../shared/domain/entities/user_entity.dart';
import '../repositories/listener_profile_repository.dart';

/// Use case for retrieving the currently authenticated listener's profile.
class GetListenerProfileUseCase {
  final ListenerProfileRepository _repository;

  const GetListenerProfileUseCase(this._repository);

  Future<UserEntity?> execute() {
    return _repository.getListenerProfile();
  }
}
