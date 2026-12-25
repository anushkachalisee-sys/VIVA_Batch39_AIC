import 'dart:async';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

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
/// - `following_artists/{artistUid}`
/// - `favourite_artists/{artistUid}`
///
/// Does not modify `users/{uid}` or `artistProfiles/{uid}` schemas.
class ArtistRelationsRemoteDataSourceImpl
    implements ArtistRelationsRemoteDataSource {
  static const String usersCollection = 'users';
  static const String followingSubcollection = 'following_artists';
  static const String favouriteSubcollection = 'favourite_artists';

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
    await _setRelationship(followingSubcollection, artistId);
  }

  @override
  Future<void> unfollowArtist(String artistId) async {
    await _deleteRelationship(followingSubcollection, artistId);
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
