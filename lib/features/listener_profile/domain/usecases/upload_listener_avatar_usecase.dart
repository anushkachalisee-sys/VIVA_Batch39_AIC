import 'dart:typed_data';

import '../../../../shared/domain/entities/user_entity.dart';
import '../repositories/listener_profile_repository.dart';

/// Use case for validating and uploading a listener's profile avatar.
class UploadListenerAvatarUseCase {
  final ListenerProfileRepository _repository;

  const UploadListenerAvatarUseCase(this._repository);

  Future<UserEntity> execute({
    required Uint8List bytes,
    required String fileName,
  }) {
    return _repository.uploadAvatar(
      bytes: bytes,
      fileName: fileName,
    );
  }
}
