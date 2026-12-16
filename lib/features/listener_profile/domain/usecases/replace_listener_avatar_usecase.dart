import 'dart:typed_data';

import '../../../../shared/domain/entities/user_entity.dart';
import '../repositories/listener_profile_repository.dart';

/// Use case for safely replacing an existing listener profile avatar.
class ReplaceListenerAvatarUseCase {
  final ListenerProfileRepository _repository;

  const ReplaceListenerAvatarUseCase(this._repository);

  Future<UserEntity> execute({
    required Uint8List bytes,
    required String fileName,
  }) {
    return _repository.replaceAvatar(
      bytes: bytes,
      fileName: fileName,
    );
  }
}
