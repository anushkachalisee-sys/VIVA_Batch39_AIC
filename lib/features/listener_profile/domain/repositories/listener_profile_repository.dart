import 'dart:typed_data';

import '../../../../shared/domain/entities/user_entity.dart';

/// Domain repository contract for US04 Listener Profile Management & Avatar Setup.
abstract class ListenerProfileRepository {
  /// Returns the currently authenticated user's UID, or `null` if signed out.
  String? getCurrentUserId();

  /// Retrieves the currently authenticated listener's composed profile
  /// (`users/{uid}` + `listenerProfiles/{uid}`).
  ///
  /// Returns `null` if no Firestore profile document exists yet for the user.
  Future<UserEntity?> getListenerProfile();

  /// Creates a new listener profile (`users/{uid}` + `listenerProfiles/{uid}`)
  /// in Firestore when none exists.
  Future<UserEntity> createListenerProfile({
    required String displayName,
    required String username,
    String? bio,
    String? location,
  });

  /// Completes an existing incomplete listener profile across `users/{uid}`
  /// and `listenerProfiles/{uid}` in Firestore.
  Future<UserEntity> completeListenerProfile({
    required String displayName,
    required String username,
    String? bio,
    String? location,
  });

  /// Partially updates allowed listener profile fields across `users/{uid}`
  /// and `listenerProfiles/{uid}` while preserving unrelated user,
  /// authentication, and US05 music preference data.
  Future<UserEntity> updateListenerProfile({
    String? displayName,
    String? username,
    String? bio,
    String? location,
  });

  /// Validates and uploads an avatar image to Firebase Storage, persists the
  /// download URL in `users/{uid}`, and returns the updated [UserEntity].
  Future<UserEntity> uploadAvatar({
    required Uint8List bytes,
    required String fileName,
  });

  /// Validates and uploads a replacement avatar image, updates `users/{uid}`
  /// only after the new upload succeeds, deletes old avatar files, and returns
  /// the updated [UserEntity].
  Future<UserEntity> replaceAvatar({
    required Uint8List bytes,
    required String fileName,
  });

  /// Deletes the listener's avatar from Firebase Storage (if present) and clears
  /// the avatar URL in Firestore `users/{uid}`.
  Future<UserEntity> removeAvatar();
}
