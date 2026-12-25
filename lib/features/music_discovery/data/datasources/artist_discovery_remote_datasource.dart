import 'dart:async';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/errors/failures.dart';
import '../models/discovered_artist_model.dart';

/// Contract for Cloud Firestore artist discovery operations.
abstract class ArtistDiscoveryRemoteDataSource {
  /// Retrieves registered artist accounts from `users` (`role == 'artist'`)
  /// enriched with their corresponding `artistProfiles/{uid}` documents.
  Future<List<DiscoveredArtistModel>> getArtists();
}

/// Cloud Firestore implementation of [ArtistDiscoveryRemoteDataSource].
class ArtistDiscoveryRemoteDataSourceImpl
    implements ArtistDiscoveryRemoteDataSource {
  static const String usersCollection = 'users';
  static const String artistProfilesCollection = 'artistProfiles';

  final FirebaseFirestore _firestore;

  ArtistDiscoveryRemoteDataSourceImpl({
    FirebaseFirestore? firestore,
  }) : _firestore = firestore ?? FirebaseFirestore.instance;

  @override
  Future<List<DiscoveredArtistModel>> getArtists() async {
    return _runOperation(() async {
      final usersSnapshot = await _firestore
          .collection(usersCollection)
          .where('role', isEqualTo: 'artist')
          .get();

      if (usersSnapshot.docs.isEmpty) {
        return const [];
      }

      // Deduplicate by Firestore document UID.
      final uniqueDocs = <String, QueryDocumentSnapshot<Map<String, dynamic>>>{};
      for (final doc in usersSnapshot.docs) {
        final uid = doc.id.trim();
        if (uid.isNotEmpty) {
          uniqueDocs.putIfAbsent(uid, () => doc);
        }
      }

      final models = await Future.wait(
        uniqueDocs.entries.map((entry) async {
          final uid = entry.key;
          final userData = entry.value.data();
          final artistProfileData = await _fetchOptionalArtistProfile(uid);

          return DiscoveredArtistModel.fromFirestore(
            uid: uid,
            userData: userData,
            artistProfileData: artistProfileData,
          );
        }),
      );

      models.sort(
        (a, b) => a.displayName
            .toLowerCase()
            .compareTo(b.displayName.toLowerCase()),
      );
      return models;
    });
  }

  Future<Map<String, dynamic>?> _fetchOptionalArtistProfile(String uid) async {
    try {
      final doc = await _firestore
          .collection(artistProfilesCollection)
          .doc(uid)
          .get();
      if (!doc.exists) {
        return null;
      }
      return doc.data();
    } on FirebaseException catch (e) {
      debugPrint(
        'Optional artistProfiles/$uid unavailable during discovery: ${e.code}',
      );
      return null;
    } catch (e) {
      debugPrint('Failed reading optional artistProfiles/$uid: $e');
      return null;
    }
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
        e.message ?? 'Unable to load artists right now.',
        code: e.code,
      );
    } on FormatException catch (e) {
      throw ServerFailure(
        'Corrupted artist discovery data: ${e.message}',
        code: 'data-loss',
      );
    } catch (e) {
      throw ServerFailure('Failed to load artists: $e');
    }
  }
}
