import 'dart:async';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/errors/failures.dart';
import '../models/mood_model.dart';

/// Contract for Cloud Firestore mood retrieval operations.
abstract class MoodFirestoreDataSource {
  /// Retrieves all mood documents from the Firestore `moods` collection.
  Future<List<Mood>> getAllMoods();

  /// Retrieves a single mood document by [moodId] from the Firestore `moods` collection.
  Future<Mood?> getMoodById(String moodId);

  /// Seeds default mood documents into Firestore if they do not already exist.
  Future<void> seedMoods(List<Mood> moods);
}

/// Cloud Firestore implementation of [MoodFirestoreDataSource].
class MoodFirestoreDataSourceImpl implements MoodFirestoreDataSource {
  static const String moodsCollection = 'moods';

  final FirebaseFirestore _firestore;

  MoodFirestoreDataSourceImpl({
    FirebaseFirestore? firestore,
  }) : _firestore = firestore ?? FirebaseFirestore.instance;

  @override
  Future<List<Mood>> getAllMoods() async {
    return _runOperation(() async {
      final snapshot = await _firestore.collection(moodsCollection).get();
      if (snapshot.docs.isEmpty) {
        return const [];
      }

      return snapshot.docs.map((doc) => Mood.fromFirestore(doc)).toList();
    });
  }

  @override
  Future<Mood?> getMoodById(String moodId) async {
    final validatedId = moodId.trim();
    if (validatedId.isEmpty) {
      return null;
    }

    return _runOperation(() async {
      final doc = await _firestore.collection(moodsCollection).doc(validatedId).get();
      if (!doc.exists || doc.data() == null) {
        return null;
      }
      return Mood.fromFirestore(doc);
    });
  }

  @override
  Future<void> seedMoods(List<Mood> moods) async {
    return _runOperation(() async {
      for (final mood in moods) {
        final docRef = _firestore.collection(moodsCollection).doc(mood.id);
        final docSnap = await docRef.get();
        if (!docSnap.exists) {
          await docRef.set(mood.toMap());
        }
      }
    });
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
        e.message ?? 'Unable to load moods right now.',
        code: e.code,
      );
    } on FormatException catch (e) {
      throw ServerFailure(
        'Corrupted mood data: ${e.message}',
        code: 'data-loss',
      );
    } catch (e) {
      throw ServerFailure('Failed to load moods: $e');
    }
  }
}
