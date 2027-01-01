import 'dart:async';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/errors/failures.dart';

/// Contract for Cloud Firestore persistence of a listener's followed and
/// favourite artists.
abstract class ArtistRelationsRemoteDataSource {
  /// Returns the set of Firebase artist UIDs followed by the authenticated listener.
  Future<Set<String>> getFollowedArtistIds();

  /// Returns the set of Firebase artist UIDs favourited by the authenticated listener.
  Future<Set<String>> getFavouriteArtistIds();

  /// Persists a follow relationship at
  /// `users/{listenerUid}/following_artists/{artistUid}`.
  Future<void> followArtist(String artistId);

  /// Deletes the follow relationship at
  /// `users/{listenerUid}/following_artists/{artistUid}`.
  Future<void> unfollowArtist(String artistId);

  /// Persists a favourite relationship at
  /// `users/{listenerUid}/favourite_artists/{artistUid}`.
  Future<void> addFavouriteArtist(String artistId);

  /// Deletes the favourite relationship at
  /// `users/{listenerUid}/favourite_artists/{artistUid}`.
  Future<void> removeFavouriteArtist(String artistId);
}

/// Cloud Firestore implementation of [ArtistRelationsRemoteDataSource].
///
/// Uses subcollections under `users/{listenerUid}`:
/// - `following_artists/{artistUid}` (listener-side source of truth)
/// - `favourite_artists/{artistUid}`
///
/// Also maintains artist-side reverse follower records and follower counts:
/// - `users/{artistUid}/followers/{listenerUid}`
/// - `artistProfiles/{artistUid}.followersCount`
class ArtistRelationsRemoteDataSourceImpl
    implements ArtistRelationsRemoteDataSource {
  static const String usersCollection = 'users';
  static const String artistProfilesCollection = 'artistProfiles';
  static const String followingSubcollection = 'following_artists';
  static const String favouriteSubcollection = 'favourite_artists';
  static const String followersSubcollection = 'followers';

  static final RegExp _numericMockIdPattern = RegExp(r'^\d+$');

  final FirebaseFirestore _firestore;
  final FirebaseAuth _firebaseAuth;

  ArtistRelationsRemoteDataSourceImpl({
    FirebaseFirestore? firestore,
    FirebaseAuth? firebaseAuth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance;

  @override
  Future<Set<String>> getFollowedArtistIds() async {
    return _getRelationshipIds(followingSubcollection);
  }

  @override
  Future<Set<String>> getFavouriteArtistIds() async {
    return _getRelationshipIds(favouriteSubcollection);
  }

  @override
  Future<void> followArtist(String artistId) async {
    final listenerUid = _requireAuthenticatedUid();
    final validatedArtistId = _validateArtistId(artistId);

    await _runOperation(() async {
      await _firestore.runTransaction((transaction) async {
        final store = _FirestoreFollowTransactionStore(
          firestore: _firestore,
          transaction: transaction,
        );
        await runFollowTransaction(
          store: store,
          listenerUid: listenerUid,
          artistId: validatedArtistId,
          timestampValue: FieldValue.serverTimestamp(),
        );
      });
    });
  }

  @override
  Future<void> unfollowArtist(String artistId) async {
    final listenerUid = _requireAuthenticatedUid();
    final validatedArtistId = _validateArtistId(artistId);

    await _runOperation(() async {
      await _firestore.runTransaction((transaction) async {
        final store = _FirestoreFollowTransactionStore(
          firestore: _firestore,
          transaction: transaction,
        );
        await runUnfollowTransaction(
          store: store,
          listenerUid: listenerUid,
          artistId: validatedArtistId,
          timestampValue: FieldValue.serverTimestamp(),
        );
      });
    });
  }

  /// Executes the concurrency-safe follow state machine against [store].
  ///
  /// Performs all reads before writes:
  /// - Neither exists: create both, increment `followersCount` by 1.
  /// - Both exist: no-op.
  /// - Following exists, reverse missing: repair reverse, no increment.
  /// - Reverse exists, following missing: create following, increment by 1.
  @visibleForTesting
  static Future<void> runFollowTransaction({
    required FollowTransactionStore store,
    required String listenerUid,
    required String artistId,
    required Object timestampValue,
  }) async {
    final followingPath =
        '$usersCollection/$listenerUid/$followingSubcollection/$artistId';
    final reversePath =
        '$usersCollection/$artistId/$followersSubcollection/$listenerUid';
    final artistProfilePath = '$artistProfilesCollection/$artistId';

    // Read all documents before any writes.
    final followingDoc = await store.getDoc(followingPath);
    final reverseDoc = await store.getDoc(reversePath);
    final artistProfileDoc = await store.getDoc(artistProfilePath);

    final followingExists = followingDoc.exists;
    final reverseExists = reverseDoc.exists;

    if (followingExists && reverseExists) {
      return;
    }

    if (!followingExists) {
      store.setDoc(followingPath, {
        'artistId': artistId,
        'createdAt': timestampValue,
      });
    }

    if (!reverseExists) {
      store.setDoc(reversePath, {
        'followerId': listenerUid,
        'createdAt': timestampValue,
      });
    }

    // Increment only when the listener-side source-of-truth did not exist.
    if (!followingExists) {
      final currentCount =
          _parseNonNegativeInt(artistProfileDoc.data?['followersCount']);
      store.setDoc(
        artistProfilePath,
        {
          'followersCount': currentCount + 1,
          'updatedAt': timestampValue,
        },
        merge: true,
      );
    }
  }

  /// Executes the concurrency-safe unfollow state machine against [store].
  ///
  /// Performs all reads before writes:
  /// - Following exists: delete both, decrement `followersCount` (min 0).
  /// - Neither exists: no-op.
  /// - Only reverse exists: delete stale reverse, no decrement.
  @visibleForTesting
  static Future<void> runUnfollowTransaction({
    required FollowTransactionStore store,
    required String listenerUid,
    required String artistId,
    required Object timestampValue,
  }) async {
    final followingPath =
        '$usersCollection/$listenerUid/$followingSubcollection/$artistId';
    final reversePath =
        '$usersCollection/$artistId/$followersSubcollection/$listenerUid';
    final artistProfilePath = '$artistProfilesCollection/$artistId';

    // Read all documents before any writes.
    final followingDoc = await store.getDoc(followingPath);
    final reverseDoc = await store.getDoc(reversePath);
    final artistProfileDoc = await store.getDoc(artistProfilePath);

    final followingExists = followingDoc.exists;
    final reverseExists = reverseDoc.exists;

    if (!followingExists && !reverseExists) {
      return;
    }

    if (followingExists) {
      store.deleteDoc(followingPath);
    }
    if (reverseExists) {
      store.deleteDoc(reversePath);
    }

    if (followingExists) {
      final currentCount =
          _parseNonNegativeInt(artistProfileDoc.data?['followersCount']);
      final nextCount = currentCount > 0 ? currentCount - 1 : 0;
      store.setDoc(
        artistProfilePath,
        {
          'followersCount': nextCount,
          'updatedAt': timestampValue,
        },
        merge: true,
      );
    }
  }

  static int _parseNonNegativeInt(dynamic value) {
    int parsed = 0;
    if (value is int) {
      parsed = value;
    } else if (value is num) {
      parsed = value.toInt();
    } else if (value is String) {
      parsed = int.tryParse(value.trim()) ?? 0;
    }
    return parsed < 0 ? 0 : parsed;
  }

  @override
  Future<void> addFavouriteArtist(String artistId) async {
    await _setRelationship(favouriteSubcollection, artistId);
  }

  @override
  Future<void> removeFavouriteArtist(String artistId) async {
    await _deleteRelationship(favouriteSubcollection, artistId);
  }

  Future<Set<String>> _getRelationshipIds(String subcollection) async {
    final listenerUid = _requireAuthenticatedUid();

    return _runOperation(() async {
      final snapshot = await _subcollectionRef(listenerUid, subcollection).get();
      final ids = <String>{};
      for (final doc in snapshot.docs) {
        final rawArtistId = doc.data()['artistId'];
        final candidate = (rawArtistId is String && rawArtistId.trim().isNotEmpty)
            ? rawArtistId.trim()
            : doc.id.trim();
        if (candidate.isNotEmpty && !_numericMockIdPattern.hasMatch(candidate)) {
          ids.add(candidate);
        }
      }
      return ids;
    });
  }

  Future<void> _setRelationship(String subcollection, String artistId) async {
    final listenerUid = _requireAuthenticatedUid();
    final validatedArtistId = _validateArtistId(artistId);

    await _runOperation(() async {
      await _subcollectionRef(listenerUid, subcollection)
          .doc(validatedArtistId)
          .set({
        'artistId': validatedArtistId,
        'createdAt': FieldValue.serverTimestamp(),
      });
    });
  }

  Future<void> _deleteRelationship(String subcollection, String artistId) async {
    final listenerUid = _requireAuthenticatedUid();
    final validatedArtistId = _validateArtistId(artistId);

    await _runOperation(() async {
      await _subcollectionRef(listenerUid, subcollection)
          .doc(validatedArtistId)
          .delete();
    });
  }

  CollectionReference<Map<String, dynamic>> _subcollectionRef(
    String listenerUid,
    String subcollection,
  ) {
    return _firestore
        .collection(usersCollection)
        .doc(listenerUid)
        .collection(subcollection);
  }

  String _requireAuthenticatedUid() {
    final uid = _firebaseAuth.currentUser?.uid.trim();
    if (uid == null || uid.isEmpty) {
      throw const AuthFailure(
        'Please sign in to manage followed and favourite artists.',
        code: 'unauthenticated',
      );
    }
    return uid;
  }

  String _validateArtistId(String artistId) {
    final trimmed = artistId.trim();
    if (trimmed.isEmpty) {
      throw const ValidationFailure(
        'Artist ID cannot be empty.',
        code: 'invalid-argument',
      );
    }
    if (_numericMockIdPattern.hasMatch(trimmed)) {
      throw ValidationFailure(
        'Cannot persist mock numeric artist ID "$trimmed" to Firestore.',
        code: 'invalid-artist-id',
      );
    }
    return trimmed;
  }

  Future<T> _runOperation<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on Failure {
      rethrow;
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
    } on FirebaseException catch (e) {
      throw ServerFailure(
        e.message ?? 'Unable to update artist relationships right now.',
        code: e.code,
      );
    } on FormatException catch (e) {
      throw ServerFailure(
        'Corrupted artist relationship data: ${e.message}',
        code: 'data-loss',
      );
    } catch (e) {
      throw ServerFailure('Failed to update artist relationships: $e');
    }
  }
}

/// Snapshot representation for transactional follow/unfollow operations.
@visibleForTesting
class FollowTransactionSnapshot {
  final bool exists;
  final Map<String, dynamic>? data;

  const FollowTransactionSnapshot({
    required this.exists,
    this.data,
  });
}

/// Abstraction over Firestore [Transaction] for unit-testing follow/unfollow
/// state transitions without a live Firebase backend.
@visibleForTesting
abstract class FollowTransactionStore {
  Future<FollowTransactionSnapshot> getDoc(String path);
  void setDoc(String path, Map<String, dynamic> data, {bool merge = false});
  void deleteDoc(String path);
}

class _FirestoreFollowTransactionStore implements FollowTransactionStore {
  final FirebaseFirestore firestore;
  final Transaction transaction;

  _FirestoreFollowTransactionStore({
    required this.firestore,
    required this.transaction,
  });

  @override
  Future<FollowTransactionSnapshot> getDoc(String path) async {
    final snapshot = await transaction.get(firestore.doc(path));
    return FollowTransactionSnapshot(
      exists: snapshot.exists,
      data: snapshot.data(),
    );
  }

  @override
  void setDoc(String path, Map<String, dynamic> data, {bool merge = false}) {
    final ref = firestore.doc(path);
    if (merge) {
      transaction.set(ref, data, SetOptions(merge: true));
    } else {
      transaction.set(ref, data);
    }
  }

  @override
  void deleteDoc(String path) {
    transaction.delete(firestore.doc(path));
  }
}
