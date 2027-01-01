import 'dart:async';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/errors/failures.dart';
import '../../../../shared/data/models/user_model.dart';
import '../../../../shared/enums/auth_role.dart';
import '../../domain/validators/listener_profile_validator.dart';
import '../models/listener_profile_model.dart';

/// Contract for Cloud Firestore and Firebase Storage operations for US04.
///
/// Shared account identity (`displayName`, `photoUrl`, `email`, `role`,
/// `isProfileComplete`) is stored in `users/{uid}`, while listener-specific
/// profile data (`username`, `bio`, `location`, `isListenerProfileComplete`)
/// is stored in `listenerProfiles/{uid}` with backward-compatible reads from
/// legacy `users/{uid}` fields.
abstract class ListenerProfileRemoteDataSource {
  /// Returns the currently signed-in user's UID, or `null` if unauthenticated.
  String? getCurrentUserId();

  /// Retrieves the authenticated listener's composed profile from
  /// `users/{uid}` and `listenerProfiles/{uid}`.
  Future<UserModel?> getListenerProfile();

  /// Creates a new listener account (`users/{uid}`) and listener profile
  /// (`listenerProfiles/{uid}`) atomically when neither exists.
  Future<UserModel> createListenerProfile({
    required String displayName,
    required String username,
    String? bio,
    String? location,
  });

  /// Completes an existing incomplete listener profile by updating `users/{uid}`
  /// (`displayName`) and creating/updating `listenerProfiles/{uid}`.
  Future<UserModel> completeListenerProfile({
    required String displayName,
    required String username,
    String? bio,
    String? location,
  });

  /// Partially updates allowed listener profile fields across `users/{uid}`
  /// (`displayName`) and `listenerProfiles/{uid}` (`username`, `bio`,
  /// `location`, `isListenerProfileComplete`).
  Future<UserModel> updateListenerProfile({
    String? displayName,
    String? username,
    String? bio,
    String? location,
  });

  /// Uploads an avatar image to Firebase Storage (`user_avatars/{uid}`) and
  /// updates `photoUrl` in `users/{uid}`.
  Future<UserModel> uploadAvatar({
    required Uint8List bytes,
    required String fileName,
  });

  /// Replaces an existing avatar image safely in Firebase Storage and
  /// synchronizes `photoUrl` in `users/{uid}`.
  Future<UserModel> replaceAvatar({
    required Uint8List bytes,
    required String fileName,
  });

  /// Removes the listener's avatar from Firebase Storage and clears `photoUrl`
  /// in `users/{uid}`.
  Future<UserModel> removeAvatar();
}

/// Firebase Firestore + Firebase Storage implementation of
/// [ListenerProfileRemoteDataSource].
class ListenerProfileRemoteDataSourceImpl
    implements ListenerProfileRemoteDataSource {
  static const String usersCollection = 'users';
  static const String listenerProfilesCollection = 'listenerProfiles';
  static const String avatarsFolder = 'user_avatars';

  final FirebaseAuth _firebaseAuth;
  final FirebaseFirestore _firestore;
  final FirebaseStorage _storage;

  ListenerProfileRemoteDataSourceImpl({
    FirebaseAuth? firebaseAuth,
    FirebaseFirestore? firestore,
    FirebaseStorage? storage,
  })  : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance,
        _storage = storage ?? FirebaseStorage.instance;

  @override
  String? getCurrentUserId() => _firebaseAuth.currentUser?.uid;

  @override
  Future<UserModel?> getListenerProfile() async {
    final currentUser = _requireCurrentUser();
    return _runOperation(() async {
      final results = await Future.wait([
        _userDocRef(currentUser.uid).get(),
        _listenerProfileDocRef(currentUser.uid).get(),
      ]);

      final userSnapshot = results[0];
      final listenerSnapshot = results[1];

      if (!userSnapshot.exists || userSnapshot.data() == null) {
        return null;
      }

      final userModel = UserModel.fromFirestore(userSnapshot);
      _ensureListenerRole(userModel);

      final listenerProfile =
          (listenerSnapshot.exists && listenerSnapshot.data() != null)
              ? ListenerProfileModel.fromFirestore(listenerSnapshot)
              : null;

      return composeProfile(
        user: userModel,
        listenerProfile: listenerProfile,
      );
    });
  }

  @override
  Future<UserModel> createListenerProfile({
    required String displayName,
    required String username,
    String? bio,
    String? location,
  }) async {
    final currentUser = _requireCurrentUser();
    final validatedDisplayName =
        ListenerProfileValidator.validateDisplayName(displayName);
    final validatedUsername =
        ListenerProfileValidator.validateUsername(username);
    final validatedBio = ListenerProfileValidator.validateBio(bio);
    final validatedLocation =
        ListenerProfileValidator.validateLocation(location);

    return _runOperation(() async {
      final userRef = _userDocRef(currentUser.uid);
      final listenerRef = _listenerProfileDocRef(currentUser.uid);
      final results = await Future.wait([userRef.get(), listenerRef.get()]);
      final existingUserSnapshot = results[0];
      final existingListenerSnapshot = results[1];

      if (existingUserSnapshot.exists && existingUserSnapshot.data() != null) {
        final existing = UserModel.fromFirestore(existingUserSnapshot);
        _ensureListenerRole(existing);
        throw const ValidationFailure(
          'Listener profile already exists. Please update your profile instead.',
          code: 'already-exists',
        );
      }

      if (existingListenerSnapshot.exists &&
          existingListenerSnapshot.data() != null) {
        throw const ValidationFailure(
          'Listener profile already exists. Please update your profile instead.',
          code: 'already-exists',
        );
      }

      final batch = _firestore.batch();
      batch.set(
        userRef,
        buildCreateUserPayload(
          uid: currentUser.uid,
          email: currentUser.email ?? '',
          displayName: validatedDisplayName,
          photoUrl: currentUser.photoURL,
        ),
      );
      batch.set(
        listenerRef,
        buildCreateListenerProfilePayload(
          uid: currentUser.uid,
          username: validatedUsername,
          bio: validatedBio,
          location: validatedLocation,
        ),
      );
      await batch.commit();

      return _fetchComposedListener(currentUser.uid);
    });
  }

  @override
  Future<UserModel> completeListenerProfile({
    required String displayName,
    required String username,
    String? bio,
    String? location,
  }) async {
    final currentUser = _requireCurrentUser();
    final validatedDisplayName =
        ListenerProfileValidator.validateDisplayName(displayName);
    final validatedUsername =
        ListenerProfileValidator.validateUsername(username);
    final hasBio = bio != null;
    final hasLocation = location != null;
    final validatedBio = ListenerProfileValidator.validateBio(bio);
    final validatedLocation =
        ListenerProfileValidator.validateLocation(location);

    return _runOperation(() async {
      final existing = await _requireExistingListener(currentUser.uid);
      final userRef = _userDocRef(currentUser.uid);
      final listenerRef = _listenerProfileDocRef(currentUser.uid);
      final listenerSnapshot = await listenerRef.get();
      final listenerExists =
          listenerSnapshot.exists && listenerSnapshot.data() != null;

      final batch = _firestore.batch();
      batch.update(userRef, {
        'displayName': validatedDisplayName,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      if (listenerExists) {
        batch.update(
          listenerRef,
          buildCompleteListenerProfilePayload(
            uid: currentUser.uid,
            username: validatedUsername,
            bio: hasBio ? validatedBio : null,
            location: hasLocation ? validatedLocation : null,
            includeBio: hasBio,
            includeLocation: hasLocation,
            isNewDocument: false,
          ),
        );
      } else {
        batch.set(
          listenerRef,
          buildCompleteListenerProfilePayload(
            uid: currentUser.uid,
            username: validatedUsername,
            bio: hasBio ? validatedBio : existing.user.bio,
            location: hasLocation ? validatedLocation : existing.user.location,
            includeBio: true,
            includeLocation: true,
            isNewDocument: true,
          ),
        );
      }

      await batch.commit();
      return _fetchComposedListener(currentUser.uid);
    });
  }

  @override
  Future<UserModel> updateListenerProfile({
    String? displayName,
    String? username,
    String? bio,
    String? location,
  }) async {
    final currentUser = _requireCurrentUser();

    if (displayName == null &&
        username == null &&
        bio == null &&
        location == null) {
      throw const ValidationFailure(
        'Please provide at least one profile field to update.',
        code: 'invalid-profile-data',
      );
    }

    final validatedDisplayName = displayName != null
        ? ListenerProfileValidator.validateDisplayName(displayName)
        : null;
    final validatedUsername = username != null
        ? ListenerProfileValidator.validateUsername(username)
        : null;
    final hasBio = bio != null;
    final hasLocation = location != null;
    final validatedBio = ListenerProfileValidator.validateBio(bio);
    final validatedLocation =
        ListenerProfileValidator.validateLocation(location);

    return _runOperation(() async {
      final existing = await _requireExistingListener(currentUser.uid);
      final userRef = _userDocRef(currentUser.uid);
      final listenerRef = _listenerProfileDocRef(currentUser.uid);

      final batch = _firestore.batch();

      if (validatedDisplayName != null) {
        batch.update(userRef, {
          'displayName': validatedDisplayName,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }

      final listenerExists = existing.listenerProfile != null;
      final resultingDisplayName =
          validatedDisplayName ?? existing.composed.displayName;
      final resultingUsername =
          validatedUsername ?? existing.composed.username;
      final shouldMarkComplete =
          !existing.composed.isListenerProfileComplete &&
          resultingDisplayName.trim().isNotEmpty &&
          resultingUsername != null &&
          resultingUsername.trim().isNotEmpty;

      if (listenerExists) {
        final listenerUpdates = buildUpdateListenerProfilePayload(
          uid: currentUser.uid,
          username: validatedUsername,
          bio: validatedBio,
          location: validatedLocation,
          includeBio: hasBio,
          includeLocation: hasLocation,
          markComplete: shouldMarkComplete,
          isNewDocument: false,
        );
        if (listenerUpdates.isNotEmpty) {
          batch.update(listenerRef, listenerUpdates);
        }
      } else {
        // Legacy listener account without listenerProfiles/{uid} yet:
        // materialize listenerProfiles/{uid} while preserving legacy fields.
        final listenerPayload = buildUpdateListenerProfilePayload(
          uid: currentUser.uid,
          username: resultingUsername,
          bio: hasBio ? validatedBio : existing.user.bio,
          location: hasLocation ? validatedLocation : existing.user.location,
          includeBio: true,
          includeLocation: true,
          markComplete:
              existing.composed.isListenerProfileComplete || shouldMarkComplete,
          isNewDocument: true,
        );
        batch.set(listenerRef, listenerPayload);
      }

      await batch.commit();
      return _fetchComposedListener(currentUser.uid);
    });
  }

  @override
  Future<UserModel> uploadAvatar({
    required Uint8List bytes,
    required String fileName,
  }) {
    return _uploadAndSetAvatar(bytes: bytes, fileName: fileName);
  }

  @override
  Future<UserModel> replaceAvatar({
    required Uint8List bytes,
    required String fileName,
  }) {
    return _uploadAndSetAvatar(bytes: bytes, fileName: fileName);
  }

  @override
  Future<UserModel> removeAvatar() async {
    final currentUser = _requireCurrentUser();

    return _runOperation(() async {
      final existing = await _requireExistingListener(currentUser.uid);
      final previousPhotoUrl = existing.user.photoUrl;

      // Clear photoUrl in Firestore users/{uid} first so a Firestore failure
      // never leaves a dangling URL pointing to a deleted Storage object.
      final userRef = _userDocRef(currentUser.uid);
      if (existing.user.photoUrl != null) {
        await userRef.update({
          'photoUrl': null,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }

      // Only after Firestore succeeds, delete previous Storage file(s) safely
      // and treat non-critical Storage cleanup errors as non-fatal.
      if (previousPhotoUrl != null &&
          previousPhotoUrl.trim().isNotEmpty &&
          _isFirebaseStorageUrl(previousPhotoUrl)) {
        try {
          final previousRef = _storage.refFromURL(previousPhotoUrl);
          await _deleteRefSafely(previousRef);
        } catch (_) {
          // Non-fatal: Firestore photoUrl has already been cleared.
        }
      }

      await _cleanupAvatarFolderSafely(uid: currentUser.uid);

      return _fetchComposedListener(currentUser.uid);
    });
  }

  Future<UserModel> _uploadAndSetAvatar({
    required Uint8List bytes,
    required String fileName,
  }) async {
    final currentUser = _requireCurrentUser();
    final validated = ListenerProfileValidator.validateAvatar(
      bytes: bytes,
      fileName: fileName,
    );

    return _runOperation(() async {
      final existing = await _requireExistingListener(currentUser.uid);
      final previousPhotoUrl = existing.user.photoUrl;

      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final storageRef = _storage.ref().child(
        '$avatarsFolder/${currentUser.uid}/avatar_$timestamp.${validated.extension}',
      );

      // Upload replacement/new image BEFORE touching Firestore or old files.
      try {
        await storageRef.putData(
          validated.bytes,
          SettableMetadata(contentType: validated.contentType),
        );
      } on FirebaseException catch (e) {
        throw _mapStorageException(e);
      }

      final String downloadUrl;
      try {
        downloadUrl = await storageRef.getDownloadURL();
      } on FirebaseException catch (e) {
        await _deleteRefSafely(storageRef);
        throw _mapStorageException(e);
      }

      final userRef = _userDocRef(currentUser.uid);
      try {
        await userRef.update({
          'photoUrl': downloadUrl,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      } catch (e) {
        // Roll back newly uploaded file so previous avatar remains intact.
        await _deleteRefSafely(storageRef);
        rethrow;
      }

      // Remove previous avatar file(s) only after upload and Firestore update succeed.
      await _cleanupReplacedAvatarSafely(
        uid: currentUser.uid,
        previousPhotoUrl: previousPhotoUrl,
        keepFullPath: storageRef.fullPath,
      );

      return _fetchComposedListener(currentUser.uid);
    });
  }

  DocumentReference<Map<String, dynamic>> _userDocRef(String uid) {
    return _firestore.collection(usersCollection).doc(uid);
  }

  DocumentReference<Map<String, dynamic>> _listenerProfileDocRef(String uid) {
    return _firestore.collection(listenerProfilesCollection).doc(uid);
  }

  User _requireCurrentUser() {
    final user = _firebaseAuth.currentUser;
    if (user == null) {
      throw const AuthFailure(
        'Please sign in to access or update your profile.',
        code: 'unauthenticated',
      );
    }
    return user;
  }

  Future<({UserModel user, ListenerProfileModel? listenerProfile, UserModel composed})>
      _requireExistingListener(String uid) async {
    final results = await Future.wait([
      _userDocRef(uid).get(),
      _listenerProfileDocRef(uid).get(),
    ]);
    final userSnapshot = results[0];
    final listenerSnapshot = results[1];

    if (!userSnapshot.exists || userSnapshot.data() == null) {
      throw const AuthFailure(
        'Listener profile not found. Please create your profile first.',
        code: 'user-profile-not-found',
      );
    }
    final userModel = UserModel.fromFirestore(userSnapshot);
    _ensureListenerRole(userModel);

    final listenerProfile =
        (listenerSnapshot.exists && listenerSnapshot.data() != null)
            ? ListenerProfileModel.fromFirestore(listenerSnapshot)
            : null;

    return (
      user: userModel,
      listenerProfile: listenerProfile,
      composed: composeProfile(
        user: userModel,
        listenerProfile: listenerProfile,
      ),
    );
  }

  Future<UserModel> _fetchComposedListener(String uid) async {
    final results = await Future.wait([
      _userDocRef(uid).get(),
      _listenerProfileDocRef(uid).get(),
    ]);
    final userSnapshot = results[0];
    final listenerSnapshot = results[1];

    final userModel = UserModel.fromFirestore(userSnapshot);
    final listenerProfile =
        (listenerSnapshot.exists && listenerSnapshot.data() != null)
            ? ListenerProfileModel.fromFirestore(listenerSnapshot)
            : null;

    return composeProfile(
      user: userModel,
      listenerProfile: listenerProfile,
    );
  }

  /// Composes a [UserModel] from `users/{uid}` and optional
  /// `listenerProfiles/{uid}`, falling back to legacy `users/{uid}` listener
  /// fields when `listenerProfiles/{uid}` does not exist yet.
  @visibleForTesting
  static UserModel composeProfile({
    required UserModel user,
    ListenerProfileModel? listenerProfile,
  }) {
    if (listenerProfile == null) {
      return user;
    }
    return listenerProfile.mergeWithUser(user);
  }

  /// Builds the `users/{uid}` payload for [createListenerProfile].
  @visibleForTesting
  static Map<String, dynamic> buildCreateUserPayload({
    required String uid,
    required String email,
    required String displayName,
    String? photoUrl,
  }) {
    return {
      'uid': uid,
      'email': email,
      'role': AuthRole.listener.name,
      'displayName': displayName,
      'photoUrl': photoUrl,
      // Keep US05 music preferences onboarding completion flag separate.
      'isProfileComplete': false,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  /// Builds the `listenerProfiles/{uid}` payload for [createListenerProfile].
  @visibleForTesting
  static Map<String, dynamic> buildCreateListenerProfilePayload({
    required String uid,
    required String username,
    String? bio,
    String? location,
  }) {
    return {
      'uid': uid,
      'username': username,
      'bio': bio,
      'location': location,
      'isListenerProfileComplete': true,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  /// Builds the `listenerProfiles/{uid}` payload for [completeListenerProfile].
  @visibleForTesting
  static Map<String, dynamic> buildCompleteListenerProfilePayload({
    required String uid,
    required String username,
    String? bio,
    String? location,
    required bool includeBio,
    required bool includeLocation,
    required bool isNewDocument,
  }) {
    final payload = <String, dynamic>{
      'username': username,
      'isListenerProfileComplete': true,
      'updatedAt': FieldValue.serverTimestamp(),
    };
    if (isNewDocument) {
      payload['uid'] = uid;
      payload['createdAt'] = FieldValue.serverTimestamp();
    }
    if (includeBio) {
      payload['bio'] = bio;
    }
    if (includeLocation) {
      payload['location'] = location;
    }
    return payload;
  }

  /// Builds the `listenerProfiles/{uid}` payload for [updateListenerProfile].
  @visibleForTesting
  static Map<String, dynamic> buildUpdateListenerProfilePayload({
    required String uid,
    String? username,
    String? bio,
    String? location,
    required bool includeBio,
    required bool includeLocation,
    required bool markComplete,
    required bool isNewDocument,
  }) {
    final payload = <String, dynamic>{};

    if (isNewDocument) {
      payload['uid'] = uid;
      payload['createdAt'] = FieldValue.serverTimestamp();
      payload['isListenerProfileComplete'] = markComplete;
    } else if (markComplete) {
      payload['isListenerProfileComplete'] = true;
    }

    if (username != null) {
      payload['username'] = username;
    }
    if (includeBio) {
      payload['bio'] = bio;
    }
    if (includeLocation) {
      payload['location'] = location;
    }

    if (payload.isNotEmpty) {
      payload['updatedAt'] = FieldValue.serverTimestamp();
    }
    return payload;
  }

  void _ensureListenerRole(UserModel user) {
    if (user.role != AuthRole.listener) {
      throw const AuthFailure(
        'Only listener accounts can manage a listener profile.',
        code: 'permission-denied',
      );
    }
  }

  bool _isFirebaseStorageUrl(String url) {
    final trimmed = url.trim().toLowerCase();
    return trimmed.startsWith('gs://') ||
        trimmed.contains('firebasestorage.googleapis.com') ||
        trimmed.contains('firebasestorage.app');
  }

  Future<void> _deleteRefSafely(Reference ref) async {
    try {
      await ref.delete();
    } catch (_) {
      // Best-effort cleanup; ignore errors.
    }
  }

  Future<void> _cleanupReplacedAvatarSafely({
    required String uid,
    required String? previousPhotoUrl,
    required String keepFullPath,
  }) async {
    if (previousPhotoUrl != null &&
        previousPhotoUrl.trim().isNotEmpty &&
        _isFirebaseStorageUrl(previousPhotoUrl)) {
      try {
        final previousRef = _storage.refFromURL(previousPhotoUrl);
        if (previousRef.fullPath != keepFullPath) {
          await previousRef.delete();
        }
      } catch (_) {
        // Non-fatal: replacement upload and Firestore URL update already succeeded.
      }
    }

    await _cleanupAvatarFolderSafely(uid: uid, keepFullPath: keepFullPath);
  }

  Future<void> _cleanupAvatarFolderSafely({
    required String uid,
    String? keepFullPath,
  }) async {
    try {
      final result = await _storage.ref('$avatarsFolder/$uid').listAll();
      for (final item in result.items) {
        if (keepFullPath == null || item.fullPath != keepFullPath) {
          await _deleteRefSafely(item);
        }
      }
    } catch (_) {
      // Non-fatal: ignore if listing is unsupported or folder does not exist.
    }
  }

  Future<T> _runOperation<T>(Future<T> Function() operation) async {
    try {
      return await operation();
    } on Failure {
      rethrow;
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(
        e.message ?? 'Authentication check failed.',
        code: e.code,
      );
    } on FirebaseException catch (e) {
      if (e.plugin == 'firebase_storage') {
        throw _mapStorageException(e);
      }
      throw _mapFirestoreException(e);
    } on SocketException {
      throw const ServerFailure(
        'Network connection failed. Please check your internet and try again.',
        code: 'network-request-failed',
      );
    } on TimeoutException {
      throw const ServerFailure(
        'The request timed out. Please try again.',
        code: 'timeout',
      );
    } on FormatException catch (e) {
      throw ServerFailure(
        'Saved user profile data is invalid: ${e.message}',
        code: 'data-loss',
      );
    } catch (e) {
      throw ServerFailure('Unexpected profile error: $e');
    }
  }

  StorageFailure _mapStorageException(FirebaseException e) {
    final normalizedCode = e.code.trim().toLowerCase();
    final prefixedCode = normalizedCode.startsWith('storage/')
        ? normalizedCode
        : 'storage/$normalizedCode';

    switch (prefixedCode) {
      case 'storage/unauthorized':
      case 'storage/unauthenticated':
        return StorageFailure(
          'You do not have permission to modify this avatar.',
          code: prefixedCode,
        );
      case 'storage/canceled':
        return StorageFailure(
          'Image upload was canceled.',
          code: prefixedCode,
        );
      case 'storage/object-not-found':
        return StorageFailure(
          'The avatar image could not be found.',
          code: prefixedCode,
        );
      case 'storage/quota-exceeded':
      case 'storage/retry-limit-exceeded':
        return StorageFailure(
          'Avatar upload failed due to storage limits or retries. Please try again.',
          code: prefixedCode,
        );
      default:
        return StorageFailure(
          'Avatar storage operation failed. Please check your connection and try again.',
          code: prefixedCode,
        );
    }
  }

  ServerFailure _mapFirestoreException(FirebaseException e) {
    switch (e.code) {
      case 'permission-denied':
        return const ServerFailure(
          'You do not have permission to access or update this profile.',
          code: 'permission-denied',
        );
      case 'unauthenticated':
        return const ServerFailure(
          'Your session has expired. Please sign in and try again.',
          code: 'unauthenticated',
        );
      case 'not-found':
        return const ServerFailure(
          'Listener profile could not be found.',
          code: 'not-found',
        );
      case 'unavailable':
        return const ServerFailure(
          'Unable to reach the server. Please check your internet connection.',
          code: 'unavailable',
        );
      case 'deadline-exceeded':
        return const ServerFailure(
          'The request timed out. Please try again.',
          code: 'deadline-exceeded',
        );
      default:
        return ServerFailure(
          'Unable to sync profile with Firestore right now. Please try again.',
          code: e.code,
        );
    }
  }
}
