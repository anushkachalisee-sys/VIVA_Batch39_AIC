import 'dart:typed_data';

import '../../../../shared/domain/entities/user_entity.dart';
import '../../domain/repositories/listener_profile_repository.dart';
import '../datasources/listener_profile_remote_datasource.dart';

/// Data-layer implementation of [ListenerProfileRepository] backed by
/// Cloud Firestore (`users/{uid}` for shared account identity and
/// `listenerProfiles/{uid}` for listener-specific profile data) and
/// Firebase Storage (`user_avatars/{uid}`).
class ListenerProfileRepositoryImpl implements ListenerProfileRepository {
  final ListenerProfileRemoteDataSource remoteDataSource;

  ListenerProfileRepositoryImpl({required this.remoteDataSource});

  @override
  String? getCurrentUserId() => remoteDataSource.getCurrentUserId();

  @override
  Future<UserEntity?> getListenerProfile() async {
    final model = await remoteDataSource.getListenerProfile();
    return model?.toEntity();
  }

  @override
  Future<UserEntity> createListenerProfile({
    required String displayName,
    required String username,
    String? bio,
    String? location,
  }) async {
    final model = await remoteDataSource.createListenerProfile(
      displayName: displayName,
      username: username,
      bio: bio,
      location: location,
    );
    return model.toEntity();
  }

  @override
  Future<UserEntity> completeListenerProfile({
    required String displayName,
    required String username,
    String? bio,
    String? location,
  }) async {
    final model = await remoteDataSource.completeListenerProfile(
      displayName: displayName,
      username: username,
      bio: bio,
      location: location,
    );
    return model.toEntity();
  }

  @override
  Future<UserEntity> updateListenerProfile({
    String? displayName,
    String? username,
    String? bio,
    String? location,
  }) async {
    final model = await remoteDataSource.updateListenerProfile(
      displayName: displayName,
      username: username,
      bio: bio,
      location: location,
    );
    return model.toEntity();
  }

  @override
  Future<UserEntity> uploadAvatar({
    required Uint8List bytes,
    required String fileName,
  }) async {
    final model = await remoteDataSource.uploadAvatar(
      bytes: bytes,
      fileName: fileName,
    );
    return model.toEntity();
  }

  @override
  Future<UserEntity> replaceAvatar({
    required Uint8List bytes,
    required String fileName,
  }) async {
    final model = await remoteDataSource.replaceAvatar(
      bytes: bytes,
      fileName: fileName,
    );
    return model.toEntity();
  }

  @override
  Future<UserEntity> removeAvatar() async {
    final model = await remoteDataSource.removeAvatar();
    return model.toEntity();
  }
}
