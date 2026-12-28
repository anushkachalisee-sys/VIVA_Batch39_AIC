import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/errors/failures.dart';
import '../../domain/entities/search_query_params.dart';
import '../../domain/entities/search_result_entity.dart';
import '../models/search_result_model.dart';

/// Contract for Cloud Firestore search and search-history operations.
abstract class SearchRemoteDataSource {
  /// Searches across artists, communities, and events matching [params].
  Future<List<SearchResultModel>> searchItems(SearchQueryParams params);

  /// Retrieves the authenticated user's recent search history.
  Future<List<String>> getSearchHistory();

  /// Persists [query] in the authenticated user's recent search history.
  Future<void> saveSearchQuery(String query);

  /// Removes a single [query] from the authenticated user's search history.
  Future<void> removeSearchHistoryItem(String query);

  /// Clears all entries from the authenticated user's search history.
  Future<void> clearSearchHistory();
}

/// Cloud Firestore implementation of [SearchRemoteDataSource].
///
/// Reuses existing `users`, `artistProfiles`, `communities`, and `events`
/// collections with bounded queries and client-side matching/sorting
/// (since Firestore does not support native full-text substring search).
class SearchRemoteDataSourceImpl implements SearchRemoteDataSource {
  static const String usersCollection = 'users';
  static const String artistProfilesCollection = 'artistProfiles';
  static const String communitiesCollection = 'communities';
  static const String eventsCollection = 'events';
  static const String searchHistorySubcollection = 'searchHistory';

  static const int maxResultsPerCollection = 50;
  static const int maxHistoryItems = 20;
  static const int maxBatchDeleteSize = 400;

  final FirebaseFirestore? _firestoreOverride;
  final FirebaseAuth? _firebaseAuthOverride;
  final DateTime Function() _now;

  SearchRemoteDataSourceImpl({
    FirebaseFirestore? firestore,
    FirebaseAuth? firebaseAuth,
    DateTime Function()? nowProvider,
  })  : _firestoreOverride = firestore,
        _firebaseAuthOverride = firebaseAuth,
        _now = nowProvider ?? DateTime.now;

  FirebaseFirestore get _firestore =>
      _firestoreOverride ?? FirebaseFirestore.instance;

  FirebaseAuth get _firebaseAuth =>
      _firebaseAuthOverride ?? FirebaseAuth.instance;

  @override
  Future<List<SearchResultModel>> searchItems(SearchQueryParams params) async {
    return _runOperation(() async {
      final futures = <Future<List<SearchResultModel>>>[];

      switch (params.category) {
        case SearchCategoryFilter.artists:
          futures.add(_fetchArtists());
          break;
        case SearchCategoryFilter.communities:
          futures.add(_fetchCommunities());
          break;
        case SearchCategoryFilter.events:
          futures.add(_fetchEvents());
          break;
        case SearchCategoryFilter.all:
          futures.add(_fetchArtists());
          futures.add(_fetchCommunities());
          futures.add(_fetchEvents());
          break;
      }

      final batches = await Future.wait(futures);
      final combined = batches.expand((items) => items).toList();

      final filtered = _applyQueryAndFilters(combined, params);
      return _applySorting(filtered, params);
    });
  }

  @override
  Future<List<String>> getSearchHistory() async {
    return _runOperation(() async {
      final uid = _firebaseAuth.currentUser?.uid;
      if (uid == null || uid.trim().isEmpty) {
        return const <String>[];
      }

      final snapshot = await _firestore
          .collection(usersCollection)
          .doc(uid)
          .collection(searchHistorySubcollection)
          .orderBy('updatedAt', descending: true)
          .limit(maxHistoryItems)
          .get();

      return snapshot.docs
          .map((doc) => doc.data()['query']?.toString().trim() ?? '')
          .where((query) => query.isNotEmpty)
          .toList();
    });
  }

  @override
  Future<void> saveSearchQuery(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return;

    return _runOperation(() async {
      final uid = _firebaseAuth.currentUser?.uid;
      if (uid == null || uid.trim().isEmpty) {
        return;
      }

      final normalized = _normalizeHistoryQuery(trimmed);
      final docId = buildHistoryDocId(trimmed);
      final historyCollection = _firestore
          .collection(usersCollection)
          .doc(uid)
          .collection(searchHistorySubcollection);

      await historyCollection.doc(docId).set(
        {
          'query': trimmed,
          'normalizedQuery': normalized,
          'updatedAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );

      await _pruneSearchHistory(historyCollection);
    });
  }

  @override
  Future<void> removeSearchHistoryItem(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return;

    return _runOperation(() async {
      final uid = _firebaseAuth.currentUser?.uid;
      if (uid == null || uid.trim().isEmpty) {
        return;
      }

      final docId = buildHistoryDocId(trimmed);
      await _firestore
          .collection(usersCollection)
          .doc(uid)
          .collection(searchHistorySubcollection)
          .doc(docId)
          .delete();
    });
  }

  @override
  Future<void> clearSearchHistory() async {
    return _runOperation(() async {
      final uid = _firebaseAuth.currentUser?.uid;
      if (uid == null || uid.trim().isEmpty) {
        return;
      }

      final collectionRef = _firestore
          .collection(usersCollection)
          .doc(uid)
          .collection(searchHistorySubcollection);

      while (true) {
        final snapshot = await collectionRef.limit(maxBatchDeleteSize).get();
        if (snapshot.docs.isEmpty) break;

        await deleteInBatches<QueryDocumentSnapshot<Map<String, dynamic>>>(
          snapshot.docs,
          (chunk) async {
            final batch = _firestore.batch();
            for (final doc in chunk) {
              batch.delete(doc.reference);
            }
            await batch.commit();
          },
        );

        if (snapshot.docs.length < maxBatchDeleteSize) break;
      }
    });
  }

  Future<void> _pruneSearchHistory(
    CollectionReference<Map<String, dynamic>> historyCollection,
  ) async {
    final snapshot = await historyCollection
        .orderBy('updatedAt', descending: true)
        .get();

    final excessIds = computeExcessHistoryIds(
      snapshot.docs.map((doc) => doc.id).toList(),
    );
    if (excessIds.isEmpty) {
      return;
    }

    await deleteInBatches<String>(
      excessIds,
      (chunk) async {
        final batch = _firestore.batch();
        for (final docId in chunk) {
          batch.delete(historyCollection.doc(docId));
        }
        await batch.commit();
      },
    );
  }

  @visibleForTesting
  static List<String> computeExcessHistoryIds(List<String> orderedIdsDesc) {
    if (orderedIdsDesc.length <= maxHistoryItems) {
      return const <String>[];
    }
    return orderedIdsDesc.sublist(maxHistoryItems);
  }

  @visibleForTesting
  static Future<void> deleteInBatches<T>(
    List<T> items,
    Future<void> Function(List<T> chunk) onBatch,
  ) async {
    for (var i = 0; i < items.length; i += maxBatchDeleteSize) {
      final end = (i + maxBatchDeleteSize < items.length)
          ? i + maxBatchDeleteSize
          : items.length;
      await onBatch(items.sublist(i, end));
    }
  }

  Future<List<SearchResultModel>> _fetchArtists() async {
    final usersSnapshot = await _firestore
        .collection(usersCollection)
        .where('role', isEqualTo: 'artist')
        .limit(maxResultsPerCollection)
        .get();

    if (usersSnapshot.docs.isEmpty) {
      return const <SearchResultModel>[];
    }

    final uniqueDocs = <String, QueryDocumentSnapshot<Map<String, dynamic>>>{};
    for (final doc in usersSnapshot.docs) {
      final uid = doc.id.trim();
      if (uid.isNotEmpty) {
        uniqueDocs.putIfAbsent(uid, () => doc);
      }
    }

    return Future.wait(
      uniqueDocs.entries.map((entry) async {
        final uid = entry.key;
        final userData = entry.value.data();
        final artistProfileData = await _fetchOptionalArtistProfile(uid);
        return SearchResultModel.fromArtistFirestore(
          uid: uid,
          userData: userData,
          artistProfileData: artistProfileData,
        );
      }),
    );
  }

  Future<Map<String, dynamic>?> _fetchOptionalArtistProfile(String uid) async {
    try {
      final doc = await _firestore
          .collection(artistProfilesCollection)
          .doc(uid)
          .get();
      return doc.exists ? doc.data() : null;
    } on FirebaseException catch (e) {
      debugPrint(
        'Optional artistProfiles/$uid unavailable during search: ${e.code}',
      );
      return null;
    } catch (e) {
      debugPrint('Failed reading optional artistProfiles/$uid: $e');
      return null;
    }
  }

  Future<List<SearchResultModel>> _fetchCommunities() async {
    final docs = await _safeQueryCollection(communitiesCollection);
    return docs
        .map(
          (doc) => SearchResultModel.fromCommunityFirestore(
            documentId: doc.id,
            data: doc.data(),
          ),
        )
        .toList();
  }

  Future<List<SearchResultModel>> _fetchEvents() async {
    final docs = await _safeQueryCollection(eventsCollection);
    return docs
        .where((doc) => doc.data()['isDraft'] != true)
        .map(
          (doc) => SearchResultModel.fromEventFirestore(
            documentId: doc.id,
            data: doc.data(),
          ),
        )
        .toList();
  }

  Future<List<QueryDocumentSnapshot<Map<String, dynamic>>>>
      _safeQueryCollection(String collection) async {
    return runOptionalCollectionRead(
      collectionName: collection,
      fallback: const <QueryDocumentSnapshot<Map<String, dynamic>>>[],
      action: () async {
        final snapshot = await _firestore
            .collection(collection)
            .limit(maxResultsPerCollection)
            .get();
        return snapshot.docs;
      },
    );
  }

  @visibleForTesting
  Future<T> runOptionalCollectionRead<T>({
    required String collectionName,
    required T fallback,
    required Future<T> Function() action,
  }) async {
    try {
      return await action();
    } on FirebaseException catch (e) {
      if (e.code == 'not-found') {
        debugPrint(
          'Optional collection "$collectionName" not found during search.',
        );
        return fallback;
      }
      rethrow;
    }
  }

  @visibleForTesting
  Future<T> runSearchOperation<T>(Future<T> Function() action) {
    return _runOperation(action);
  }

  @visibleForTesting
  List<SearchResultModel> filterAndSortResults(
    List<SearchResultModel> items,
    SearchQueryParams params,
  ) {
    final filtered = _applyQueryAndFilters(items, params);
    return _applySorting(filtered, params);
  }

  List<SearchResultModel> _applyQueryAndFilters(
    List<SearchResultModel> items,
    SearchQueryParams params,
  ) {
    final query = params.normalizedQuery;
    final activeFilters = params.filters
        .map((f) => f.trim().toLowerCase())
        .where((f) => f.isNotEmpty)
        .toSet();

    return items.where((item) {
      final matchesQuery = query.isEmpty || _matchesSearchQuery(item, query);
      if (!matchesQuery) return false;

      if (activeFilters.isEmpty) return true;
      return activeFilters.every((filter) => _matchesFilter(item, filter));
    }).toList();
  }

  bool _matchesSearchQuery(SearchResultModel item, String query) {
    if (item.title.toLowerCase().contains(query)) return true;
    if (item.subtitle?.toLowerCase().contains(query) ?? false) return true;
    if (item.category.label.toLowerCase().contains(query)) return true;
    if (item.genre?.toLowerCase().contains(query) ?? false) return true;
    if (item.location?.toLowerCase().contains(query) ?? false) return true;
    return item.tags.any((tag) => tag.toLowerCase().contains(query));
  }

  bool _matchesFilter(SearchResultModel item, String normalizedFilter) {
    if (normalizedFilter == 'verified only') {
      return item.isVerified;
    }
    if (normalizedFilter == 'live tonight') {
      if (item.category != SearchResultCategory.event) {
        return false;
      }
      final eventDate = item.eventDate;
      if (eventDate == null) {
        return false;
      }
      final localEventDate = eventDate.toLocal();
      final today = _now().toLocal();
      return localEventDate.year == today.year &&
          localEventDate.month == today.month &&
          localEventDate.day == today.day;
    }
    return item.tags.any((tag) => tag.toLowerCase() == normalizedFilter) ||
        (item.genre?.toLowerCase().contains(normalizedFilter) ?? false);
  }

  List<SearchResultModel> _applySorting(
    List<SearchResultModel> items,
    SearchQueryParams params,
  ) {
    final sorted = List<SearchResultModel>.from(items);
    switch (params.sortBy) {
      case SearchSortOption.popularity:
        sorted.sort((a, b) => b.popularity.compareTo(a.popularity));
        break;
      case SearchSortOption.newestFirst:
        sorted.sort((a, b) {
          final aDate = _sortDate(a);
          final bDate = _sortDate(b);
          if (aDate == null && bDate == null) return 0;
          if (aDate == null) return 1;
          if (bDate == null) return -1;
          return bDate.compareTo(aDate);
        });
        break;
      case SearchSortOption.oldestFirst:
        sorted.sort((a, b) {
          final aDate = _sortDate(a);
          final bDate = _sortDate(b);
          if (aDate == null && bDate == null) return 0;
          if (aDate == null) return 1;
          if (bDate == null) return -1;
          return aDate.compareTo(bDate);
        });
        break;
      case SearchSortOption.alphabetical:
        sorted.sort(
          (a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()),
        );
        break;
      case SearchSortOption.relevance:
        final query = params.normalizedQuery;
        if (query.isEmpty) {
          sorted.sort((a, b) => b.popularity.compareTo(a.popularity));
        } else {
          sorted.sort((a, b) {
            final scoreDiff =
                _relevanceScore(b, query).compareTo(_relevanceScore(a, query));
            if (scoreDiff != 0) return scoreDiff;
            return b.popularity.compareTo(a.popularity);
          });
        }
        break;
    }
    return sorted;
  }

  DateTime? _sortDate(SearchResultModel item) {
    if (item.category == SearchResultCategory.event) {
      return item.eventDate ?? item.createdAt;
    }
    return item.createdAt;
  }

  int _relevanceScore(SearchResultModel item, String query) {
    final title = item.title.toLowerCase();
    if (title == query) return 4;
    if (title.startsWith(query)) return 3;
    if (title.contains(query)) return 2;
    if (item.genre?.toLowerCase().contains(query) ?? false) return 1;
    return 0;
  }

  static String _normalizeHistoryQuery(String query) {
    return query.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
  }

  /// Generates a deterministic Firestore document ID for [query] using
  /// dual 32-bit FNV-1a digests over the normalized UTF-8 bytes.
  @visibleForTesting
  static String buildHistoryDocId(String query) {
    final normalized = _normalizeHistoryQuery(query);
    final rawSlug = normalized
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');
    final slugPrefix = rawSlug.isEmpty
        ? 'q'
        : (rawSlug.length > 24 ? rawSlug.substring(0, 24) : rawSlug);

    final bytes = utf8.encode(normalized);
    var h1 = 0x811c9dc5;
    var h2 = 0x01000193;
    for (final byte in bytes) {
      h1 ^= byte;
      h1 = (h1 * 0x01000193) & 0xffffffff;
      h2 = ((h2 + byte) * 0x9e3779b1) & 0xffffffff;
    }

    final hex1 = h1.toRadixString(16).padLeft(8, '0');
    final hex2 = h2.toRadixString(16).padLeft(8, '0');
    return '${slugPrefix}_$hex1$hex2';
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
        e.message ?? 'Unable to complete search right now.',
        code: e.code,
      );
    } on FormatException catch (e) {
      throw ServerFailure(
        'Corrupted search data: ${e.message}',
        code: 'data-loss',
      );
    } catch (e) {
      throw ServerFailure('Failed to complete search: $e');
    }
  }
}
