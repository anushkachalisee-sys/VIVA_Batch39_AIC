import 'dart:async';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/errors/failures.dart';
import '../../domain/entities/artist_view_profile_entity.dart';
import '../models/artist_view_profile_model.dart';

/// Contract for Cloud Firestore operations for US12 Artist View Profile.
abstract class ArtistViewProfileRemoteDataSource {
  /// Fetches an artist profile and its related songs, updates, community,
  /// and upcoming events from Cloud Firestore.
  ///
  /// Returns `null` if no matching artist document exists.
  Future<ArtistViewProfileModel?> getArtistViewProfile({String? artistId});
}

/// Cloud Firestore implementation of [ArtistViewProfileRemoteDataSource].
///
/// Reuses existing `users/{uid}` and `artistProfiles/{uid}` collections and
/// safely queries optional `songs`, `posts`, `communities`, and `events`
/// collections when present.
class ArtistViewProfileRemoteDataSourceImpl
    implements ArtistViewProfileRemoteDataSource {
  static const String usersCollection = 'users';
  static const String artistProfilesCollection = 'artistProfiles';
  static const String songsCollection = 'songs';
  static const String postsCollection = 'posts';
  static const String communitiesCollection = 'communities';
  static const String eventsCollection = 'events';

  final FirebaseFirestore _firestore;
  final FirebaseAuth _firebaseAuth;

  ArtistViewProfileRemoteDataSourceImpl({
    FirebaseFirestore? firestore,
    FirebaseAuth? firebaseAuth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance;

  @override
  Future<ArtistViewProfileModel?> getArtistViewProfile({
    String? artistId,
  }) async {
    return _runOperation(() async {
      final resolvedId = await _resolveArtistId(artistId);
      if (resolvedId == null) {
        return null;
      }

      final results = await Future.wait([
        _firestore.collection(usersCollection).doc(resolvedId).get(),
        _firestore.collection(artistProfilesCollection).doc(resolvedId).get(),
      ]);

      final userDoc = results[0];
      final artistProfileDoc = results[1];

      final userData = userDoc.exists ? userDoc.data() : null;
      final artistProfileData =
          artistProfileDoc.exists ? artistProfileDoc.data() : null;

      if (userData == null && artistProfileData == null) {
        return null;
      }

      // If only a user document exists, ensure it belongs to an artist.
      if (artistProfileData == null && userData != null) {
        final role = userData['role']?.toString().trim().toLowerCase();
        if (role != 'artist') {
          return null;
        }
      }

      final baseProfile = ArtistViewProfileModel.fromFirestore(
        artistId: resolvedId,
        userData: userData,
        artistProfileData: artistProfileData,
      );

      final related = await Future.wait([
        _fetchPopularSongs(
          artistId: resolvedId,
          artistName: baseProfile.name,
          fallbackThumb: baseProfile.avatarAssetPath,
        ),
        _fetchLatestUpdates(
          artistId: resolvedId,
          artistName: baseProfile.name,
          fallbackAvatar: baseProfile.avatarAssetPath,
        ),
        _fetchCommunity(
          artistId: resolvedId,
          artistName: baseProfile.name,
        ),
        _fetchUpcomingEvents(artistId: resolvedId),
      ]);

      final songs = related[0] as List<ArtistSongEntity>;
      final updates = related[1] as List<ArtistUpdateEntity>;
      final community = related[2] as ArtistCommunityEntity?;
      final events = related[3] as List<ArtistEventEntity>;

      return ArtistViewProfileModel.fromFirestore(
        artistId: resolvedId,
        userData: userData,
        artistProfileData: artistProfileData,
        popularSongs: songs,
        latestUpdates: updates,
        community: community,
        upcomingEvents: events,
      );
    });
  }

  Future<String?> _resolveArtistId(String? requestedArtistId) async {
    final trimmed = requestedArtistId?.trim();
    if (trimmed != null && trimmed.isNotEmpty) {
      return trimmed;
    }

    final currentUid = _firebaseAuth.currentUser?.uid;
    if (currentUid != null && currentUid.isNotEmpty) {
      final currentArtistDoc = await _firestore
          .collection(artistProfilesCollection)
          .doc(currentUid)
          .get();
      if (currentArtistDoc.exists && currentArtistDoc.data() != null) {
        return currentUid;
      }

      final currentUserDoc =
          await _firestore.collection(usersCollection).doc(currentUid).get();
      final role = currentUserDoc.data()?['role']?.toString().toLowerCase();
      if (role == 'artist') {
        return currentUid;
      }
    }

    final artistProfileQuery = await _firestore
        .collection(artistProfilesCollection)
        .limit(1)
        .get();
    if (artistProfileQuery.docs.isNotEmpty) {
      return artistProfileQuery.docs.first.id;
    }

    final artistUserQuery = await _firestore
        .collection(usersCollection)
        .where('role', isEqualTo: 'artist')
        .limit(1)
        .get();
    if (artistUserQuery.docs.isNotEmpty) {
      return artistUserQuery.docs.first.id;
    }

    return null;
  }

  Future<List<ArtistSongEntity>> _fetchPopularSongs({
    required String artistId,
    required String artistName,
    required String fallbackThumb,
  }) async {
    final docs = await _safeQueryByArtist(songsCollection, artistId);
    final songs = docs
        .map(
          (doc) => ArtistViewProfileModel.songFromMap(
            doc.data(),
            documentId: doc.id,
            fallbackArtistName: artistName,
            fallbackThumbnailPath: fallbackThumb,
          ),
        )
        .toList();

    songs.sort((a, b) => b.popularityScore.compareTo(a.popularityScore));
    return songs;
  }

  Future<List<ArtistUpdateEntity>> _fetchLatestUpdates({
    required String artistId,
    required String artistName,
    required String fallbackAvatar,
  }) async {
    final docs = await _safeQueryByArtist(postsCollection, artistId);
    final indexed = docs.map((doc) {
      final data = doc.data();
      final createdAt = _extractTimestampMillis(data['createdAt']);
      final entity = ArtistViewProfileModel.updateFromMap(
        data,
        documentId: doc.id,
        fallbackAuthorName: artistName,
        fallbackAvatarPath: fallbackAvatar,
      );
      return (createdAt: createdAt, entity: entity);
    }).toList();

    indexed.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return indexed.map((item) => item.entity).toList();
  }

  Future<ArtistCommunityEntity?> _fetchCommunity({
    required String artistId,
    required String artistName,
  }) async {
    final docs =
        await _safeQueryByArtist(communitiesCollection, artistId, limit: 1);
    if (docs.isEmpty) {
      return null;
    }
    return ArtistViewProfileModel.communityFromMap(
      docs.first.data(),
      documentId: docs.first.id,
      fallbackArtistName: artistName,
    );
  }

  Future<List<ArtistEventEntity>> _fetchUpcomingEvents({
    required String artistId,
  }) async {
    final docs = await _safeQueryByArtist(eventsCollection, artistId);
    return docs
        .map(
          (doc) => ArtistViewProfileModel.eventFromMap(
            doc.data(),
            documentId: doc.id,
          ),
        )
        .toList();
  }

  Future<List<QueryDocumentSnapshot<Map<String, dynamic>>>> _safeQueryByArtist(
    String collection,
    String artistId, {
    int limit = 10,
  }) async {
    try {
      final snapshot = await _firestore
          .collection(collection)
          .where('artistId', isEqualTo: artistId)
          .limit(limit)
          .get();
      if (snapshot.docs.isNotEmpty) {
        return snapshot.docs;
      }

      // Fallback if documents link via `uid` instead of `artistId`.
      final uidSnapshot = await _firestore
          .collection(collection)
          .where('uid', isEqualTo: artistId)
          .limit(limit)
          .get();
      return uidSnapshot.docs;
    } on FirebaseException catch (e) {
      debugPrint(
        'Optional collection "$collection" unavailable for artist $artistId: ${e.code}',
      );
      return const [];
    } catch (e) {
      debugPrint(
        'Failed reading optional collection "$collection" for artist $artistId: $e',
      );
      return const [];
    }
  }

  int _extractTimestampMillis(dynamic value) {
    if (value is Timestamp) return value.millisecondsSinceEpoch;
    if (value is DateTime) return value.millisecondsSinceEpoch;
    if (value is String) {
      return DateTime.tryParse(value)?.millisecondsSinceEpoch ?? 0;
    }
    return 0;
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
        e.message ?? 'Unable to load artist profile right now.',
        code: e.code,
      );
    } on FormatException catch (e) {
      throw ServerFailure(
        'Corrupted artist profile data: ${e.message}',
        code: 'data-loss',
      );
    } catch (e) {
      throw ServerFailure('Failed to load artist profile: $e');
    }
  }
}
