import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../../core/errors/failures.dart';
import '../models/music_preference_model.dart';

/// Exception thrown when a Firestore or authentication check fails for music preferences.
class MusicPreferenceDataException implements Failure {
  @override
  final String message;
  @override
  final String? code;

  const MusicPreferenceDataException(this.message, {this.code});

  @override
  String toString() => message;
}

/// Contract for Cloud Firestore persistence of user music preferences.
abstract class MusicPreferenceFirestoreDataSource {
  /// Returns the UID of the currently signed-in Firebase user, or null if signed out.
  String? getCurrentUserId();

  /// Saves music preferences for the authenticated user in Firestore.
  Future<void> saveMusicPreferences(MusicPreferenceModel preference);

  /// Retrieves music preferences by [userId] from Firestore, or null if not saved yet.
  Future<MusicPreferenceModel?> getMusicPreferencesByUserId(String userId);

  /// Updates existing music preferences for the authenticated user in Firestore.
  Future<void> updateMusicPreferences(MusicPreferenceModel preference);
}

/// Cloud Firestore implementation of [MusicPreferenceFirestoreDataSource].
///
/// Stores each user's preferences at `music_preferences/{uid}` so unrelated
/// `users/{uid}` profile and authentication fields are never overwritten.
class MusicPreferenceFirestoreDataSourceImpl
    implements MusicPreferenceFirestoreDataSource {
  static const String collectionName = 'music_preferences';

  final FirebaseFirestore _firestore;
  final FirebaseAuth _firebaseAuth;

  MusicPreferenceFirestoreDataSourceImpl({
    FirebaseFirestore? firestore,
    FirebaseAuth? firebaseAuth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance;

  @override
  String? getCurrentUserId() => _firebaseAuth.currentUser?.uid;

  @override
  Future<void> saveMusicPreferences(MusicPreferenceModel preference) async {
    final validatedUid = _validateAuthenticatedOwnership(preference.userId);
    final payload = preference.copyWith(userId: validatedUid).toFirestore();

    await _runFirestoreOperation(() async {
      await _docRef(validatedUid).set(payload, SetOptions(merge: true));
    });
  }

  @override
  Future<MusicPreferenceModel?> getMusicPreferencesByUserId(
    String userId,
  ) async {
    final validatedUid = _validateAuthenticatedOwnership(userId);

    return _runFirestoreOperation(() async {
      final snapshot = await _docRef(validatedUid).get();
      if (!snapshot.exists || snapshot.data() == null) {
        return null;
      }
      return MusicPreferenceModel.fromFirestore(snapshot);
    });
  }

  @override
  Future<void> updateMusicPreferences(MusicPreferenceModel preference) async {
    final validatedUid = _validateAuthenticatedOwnership(preference.userId);
    final payload = preference.copyWith(userId: validatedUid).toFirestore();

    await _runFirestoreOperation(() async {
      await _docRef(validatedUid).update(payload);
    });
  }

  DocumentReference<Map<String, dynamic>> _docRef(String userId) {
    return _firestore.collection(collectionName).doc(userId);
  }

  String _validateAuthenticatedOwnership(String userId) {
    final currentUser = _firebaseAuth.currentUser;
    if (currentUser == null) {
      throw const MusicPreferenceDataException(
        'Please sign in to save or load your music preferences.',
        code: 'unauthenticated',
      );
    }

    final trimmedUserId = userId.trim();
    if (trimmedUserId.isEmpty) {
      throw const MusicPreferenceDataException(
        'User ID cannot be empty.',
        code: 'invalid-argument',
      );
    }

    if (currentUser.uid != trimmedUserId) {
      throw const MusicPreferenceDataException(
        'You can only access or modify your own music preferences.',
        code: 'permission-denied',
      );
    }

    return trimmedUserId;
  }

  Future<T> _runFirestoreOperation<T>(Future<T> Function() operation) async {
    try {
      return await operation();
    } on MusicPreferenceDataException {
      rethrow;
    } on FirebaseException catch (e) {
      throw _mapFirebaseException(e);
    } on FormatException catch (e) {
      throw MusicPreferenceDataException(
        'Saved music preferences data is invalid: ${e.message}',
        code: 'data-loss',
      );
    } catch (e) {
      throw MusicPreferenceDataException(
        'Unexpected error while accessing music preferences: $e',
      );
    }
  }

  MusicPreferenceDataException _mapFirebaseException(FirebaseException e) {
    switch (e.code) {
      case 'permission-denied':
        return const MusicPreferenceDataException(
          'You do not have permission to access these music preferences.',
          code: 'permission-denied',
        );
      case 'unauthenticated':
        return const MusicPreferenceDataException(
          'Your session has expired. Please sign in and try again.',
          code: 'unauthenticated',
        );
      case 'not-found':
        return const MusicPreferenceDataException(
          'No saved music preferences were found to update. Please save first.',
          code: 'not-found',
        );
      case 'unavailable':
        return const MusicPreferenceDataException(
          'Unable to reach the server. Please check your internet connection.',
          code: 'unavailable',
        );
      case 'deadline-exceeded':
        return const MusicPreferenceDataException(
          'The request timed out. Please try again.',
          code: 'deadline-exceeded',
        );
      default:
        return MusicPreferenceDataException(
          e.message ?? 'Failed to sync music preferences with Firestore.',
          code: e.code,
        );
    }
  }
}
