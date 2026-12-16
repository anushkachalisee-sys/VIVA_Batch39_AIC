import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';

import '../../../../core/errors/failures.dart';
import '../../../../shared/data/models/user_model.dart';
import '../../../../shared/enums/auth_role.dart';
import '../../domain/validators/listener_profile_validator.dart';

/// Contract for Cloud Firestore and Firebase Storage operations for US04.
abstract class ListenerProfileRemoteDataSource {
  /// Returns the currently signed-in user's UID, or `null` if unauthenticated.
  String? getCurrentUserId();

  /// Retrieves the authenticated listener's profile from `users/{uid}`.
  Future<UserModel?> getListenerProfile();

  /// Creates a new listener profile document at `users/{uid}`.
  Future<UserModel> createListenerProfile({
    required String displayName,
    required String username,
    String? bio,
    String? location,
  });

  /// Completes an existing incomplete listener profile document at `users/{uid}`.
  Future<UserModel> completeListenerProfile({
    required String displayName,
    required String username,
    String? bio,
    String? location,
  });

  /// Partially updates allowed listener profile fields in `users/{uid}`.
  Future<UserModel> updateListenerProfile({
    String? displayName,
    String? username,
    String? bio,
    String? location,
  });

  /// Uploads an avatar image to Firebase Storage and updates `users/{uid}`.
  Future<UserModel> uploadAvatar({
    required Uint8List bytes,
    required String fileName,
  });

  /// Replaces an existing avatar image safely in Firebase Storage and Firestore.
  Future<UserModel> replaceAvatar({
    required Uint8List bytes,
    required String fileName,
  });

  /// Removes the listener's avatar from Firebase Storage and clears `photoUrl`.
  Future<UserModel> removeAvatar();
}

/// Firebase Firestore + Firebase Storage implementation of
/// [ListenerProfileRemoteDataSource].
class ListenerProfileRemoteDataSourceImpl
    implements ListenerProfileRemoteDataSource {
  static const String usersCollection = 'users';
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
      final snapshot = await _userDocRef(currentUser.uid).get();
      if (!snapshot.exists || snapshot.data() == null) {
        return null;
      }
      final model = UserModel.fromFirestore(snapshot);
      _ensureListenerRole(model);
      return model;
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
      final docRef = _userDocRef(currentUser.uid);
      final existingSnapshot = await docRef.get();

      if (existingSnapshot.exists && existingSnapshot.data() != null) {
        final existing = UserModel.fromFirestore(existingSnapshot);
        _ensureListenerRole(existing);
        throw const ValidationFailure(
          'Listener profile already exists. Please update your profile instead.',
          code: 'already-exists',
        );
      }

      await docRef.set({
        'uid': currentUser.uid,
        'email': currentUser.email ?? '',
        'role': AuthRole.listener.name,
        'displayName': validatedDisplayName,
        'username': validatedUsername,
        'bio': validatedBio,
        'location': validatedLocation,
        'photoUrl': currentUser.photoURL,
        // Keep US05 music preferences onboarding completion flag separate.
        'isProfileComplete': false,
        'isListenerProfileComplete': true,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      final createdSnapshot = await docRef.get();
      return UserModel.fromFirestore(createdSnapshot);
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
      await _requireExistingListener(currentUser.uid);

      final updates = <String, dynamic>{
        'displayName': validatedDisplayName,
        'username': validatedUsername,
        'isListenerProfileComplete': true,
        'updatedAt': FieldValue.serverTimestamp(),
      };
      if (hasBio) {
        updates['bio'] = validatedBio;
      }
      if (hasLocation) {
        updates['location'] = validatedLocation;
      }

      final docRef = _userDocRef(currentUser.uid);
      await docRef.update(updates);

      final updatedSnapshot = await docRef.get();
      return UserModel.fromFirestore(updatedSnapshot);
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

      final updates = <String, dynamic>{
        'updatedAt': FieldValue.serverTimestamp(),
      };

      if (validatedDisplayName != null) {
        updates['displayName'] = validatedDisplayName;
      }
      if (validatedUsername != null) {
        updates['username'] = validatedUsername;
      }
      if (hasBio) {
        updates['bio'] = validatedBio;
      }
      if (hasLocation) {
        updates['location'] = validatedLocation;
      }

      final resultingDisplayName = validatedDisplayName ?? existing.displayName;
      final resultingUsername = validatedUsername ?? existing.username;
      if (!existing.isListenerProfileComplete &&
          resultingDisplayName.trim().isNotEmpty &&
          resultingUsername != null &&
          resultingUsername.trim().isNotEmpty) {
        updates['isListenerProfileComplete'] = true;
      }

      final docRef = _userDocRef(currentUser.uid);
      await docRef.update(updates);

      final updatedSnapshot = await docRef.get();
      return UserModel.fromFirestore(updatedSnapshot);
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
      final previousPhotoUrl = existing.photoUrl;

      // Clear photoUrl in Firestore first so a Firestore failure never leaves
      // a dangling URL pointing to a deleted Storage object.
      final docRef = _userDocRef(currentUser.uid);
      if (existing.photoUrl != null) {
        await docRef.update({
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

      final updatedSnapshot = await docRef.get();
      return UserModel.fromFirestore(updatedSnapshot);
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
      final previousPhotoUrl = existing.photoUrl;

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

      final docRef = _userDocRef(currentUser.uid);
      try {
        await docRef.update({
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

      final updatedSnapshot = await docRef.get();
      return UserModel.fromFirestore(updatedSnapshot);
    });
  }

  DocumentReference<Map<String, dynamic>> _userDocRef(String uid) {
    return _firestore.collection(usersCollection).doc(uid);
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

  Future<UserModel> _requireExistingListener(String uid) async {
    final snapshot = await _userDocRef(uid).get();
    if (!snapshot.exists || snapshot.data() == null) {
      throw const AuthFailure(
        'Listener profile not found. Please create your profile first.',
        code: 'user-profile-not-found',
      );
    }
    final model = UserModel.fromFirestore(snapshot);
    _ensureListenerRole(model);
    return model;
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
