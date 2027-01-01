import 'dart:async';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:viva/core/errors/failures.dart';
import 'package:viva/features/search/data/datasources/search_remote_datasource.dart';
import 'package:viva/features/search/data/models/search_result_model.dart';
import 'package:viva/features/search/data/repositories/search_repository_impl.dart';
import 'package:viva/features/search/domain/entities/search_query_params.dart';
import 'package:viva/features/search/domain/entities/search_result_entity.dart';

class _FakeSearchRemoteDataSource implements SearchRemoteDataSource {
  List<SearchResultModel> searchResults = const [];
  final List<String> history = <String>[];
  Object? errorToThrow;

  @override
  Future<List<SearchResultModel>> searchItems(SearchQueryParams params) async {
    if (errorToThrow != null) throw errorToThrow!;
    return searchResults;
  }

  @override
  Future<List<String>> getSearchHistory() async {
    if (errorToThrow != null) throw errorToThrow!;
    return List<String>.from(history);
  }

  @override
  Future<void> saveSearchQuery(String query) async {
    if (errorToThrow != null) throw errorToThrow!;
    history.remove(query);
    history.insert(0, query);
  }

  @override
  Future<void> removeSearchHistoryItem(String query) async {
    if (errorToThrow != null) throw errorToThrow!;
    history.remove(query);
  }

  @override
  Future<void> clearSearchHistory() async {
    if (errorToThrow != null) throw errorToThrow!;
    history.clear();
  }
}

void main() {
  group('Firestore error propagation', () {
    test('propagates permission-denied from optional collection as ServerFailure',
        () async {
      final datasource = SearchRemoteDataSourceImpl();

      await expectLater(
        () => datasource.runSearchOperation(
          () => datasource.runOptionalCollectionRead<List<SearchResultModel>>(
            collectionName: 'communities',
            fallback: const [],
            action: () async {
              throw FirebaseException(
                plugin: 'cloud_firestore',
                code: 'permission-denied',
                message: 'Missing or insufficient permissions.',
              );
            },
          ),
        ),
        throwsA(
          isA<ServerFailure>().having(
            (f) => f.code,
            'code',
            'permission-denied',
          ),
        ),
      );
    });

    test('propagates SocketException and TimeoutException as ServerFailure',
        () async {
      final datasource = SearchRemoteDataSourceImpl();

      await expectLater(
        () => datasource.runSearchOperation(
          () => datasource.runOptionalCollectionRead<List<SearchResultModel>>(
            collectionName: 'events',
            fallback: const [],
            action: () async => throw const SocketException('Offline'),
          ),
        ),
        throwsA(
          isA<ServerFailure>().having(
            (f) => f.code,
            'code',
            'network-request-failed',
          ),
        ),
      );

      await expectLater(
        () => datasource.runSearchOperation(
          () async => throw TimeoutException('Timed out'),
        ),
        throwsA(
          isA<ServerFailure>().having((f) => f.code, 'code', 'timeout'),
        ),
      );
    });

    test('returns fallback naturally when optional collection is not-found',
        () async {
      final datasource = SearchRemoteDataSourceImpl();

      final result = await datasource.runSearchOperation(
        () => datasource.runOptionalCollectionRead<List<SearchResultModel>>(
          collectionName: 'communities',
          fallback: const [],
          action: () async {
            throw FirebaseException(
              plugin: 'cloud_firestore',
              code: 'not-found',
            );
          },
        ),
      );

      expect(result, isEmpty);
    });

    test('SearchRepositoryImpl rethrows Failure and maps unexpected errors',
        () async {
      final fakeDataSource = _FakeSearchRemoteDataSource()
        ..errorToThrow = const ServerFailure(
          'Permission denied',
          code: 'permission-denied',
        );
      final repository = SearchRepositoryImpl(remoteDataSource: fakeDataSource);

      await expectLater(
        () => repository.searchItems(const SearchQueryParams()),
        throwsA(
          isA<ServerFailure>().having(
            (f) => f.code,
            'code',
            'permission-denied',
          ),
        ),
      );

      fakeDataSource.errorToThrow = StateError('Unexpected failure');
      await expectLater(
        () => repository.getSearchHistory(),
        throwsA(isA<ServerFailure>()),
      );
    });
  });

  group('SearchResultModel mapping & Live Tonight filter', () {
    test('maps artist, community, and event documents without leaking eventDate',
        () {
      final artist = SearchResultModel.fromArtistFirestore(
        uid: 'artist_1',
        userData: {'displayName': 'Luna Rae', 'isVerified': true},
        artistProfileData: {'genre': 'Indie Pop', 'followersCount': 12400},
      );
      expect(artist.category, SearchResultCategory.artist);
      expect(artist.eventDate, isNull);
      expect(artist.isVerified, isTrue);

      final community = SearchResultModel.fromCommunityFirestore(
        documentId: 'comm_1',
        data: {'name': 'Indie Rock Hub', 'membersCount': 14800},
      );
      expect(community.category, SearchResultCategory.community);
      expect(community.eventDate, isNull);

      final created = DateTime(2026, 12, 1, 10, 0);
      final scheduled = DateTime(2026, 12, 27, 20, 0);
      final event = SearchResultModel.fromEventFirestore(
        documentId: 'evt_1',
        data: {
          'title': 'Kathmandu Acoustic Night',
          'createdAt': created,
          'eventDate': scheduled,
        },
      );
      expect(event.category, SearchResultCategory.event);
      expect(event.createdAt, created);
      expect(event.eventDate, scheduled);
    });

    test('Live Tonight includes today events and excludes past, future, null, and non-events',
        () {
      final now = DateTime(2026, 12, 27, 18, 30);
      final datasource = SearchRemoteDataSourceImpl(nowProvider: () => now);

      final todayEvent = SearchResultModel.fromEventFirestore(
        documentId: 'evt_today',
        data: {
          'title': 'Kathmandu Acoustic Night',
          'eventDate': DateTime(2026, 12, 27, 21, 0),
        },
      );
      final pastEvent = SearchResultModel.fromEventFirestore(
        documentId: 'evt_past',
        data: {
          'title': 'Yesterday Show',
          'eventDate': DateTime(2026, 12, 26, 20, 0),
        },
      );
      final futureEvent = SearchResultModel.fromEventFirestore(
        documentId: 'evt_future',
        data: {
          'title': 'New Year Gala',
          'eventDate': DateTime(2026, 12, 28, 20, 0),
        },
      );
      final noDateEvent = SearchResultModel.fromEventFirestore(
        documentId: 'evt_null',
        data: {'title': 'TBA Event'},
      );
      const artistWithTag = SearchResultModel(
        id: 'artist_1',
        title: 'Tagged Artist',
        category: SearchResultCategory.artist,
        tags: ['Live Tonight'],
      );
      const communityWithTag = SearchResultModel(
        id: 'comm_1',
        title: 'Tagged Community',
        category: SearchResultCategory.community,
        tags: ['Live Tonight'],
      );

      final filtered = datasource.filterAndSortResults(
        [
          todayEvent,
          pastEvent,
          futureEvent,
          noDateEvent,
          artistWithTag,
          communityWithTag,
        ],
        const SearchQueryParams(filters: {'Live Tonight'}),
      );

      expect(filtered.map((e) => e.id).toList(), ['evt_today']);
    });
  });

  group('Event sorting', () {
    test('sorts events by eventDate rather than document createdAt', () {
      final datasource = SearchRemoteDataSourceImpl();

      final createdEarlyEventLate = SearchResultModel.fromEventFirestore(
        documentId: 'evt_late',
        data: {
          'title': 'Late Event',
          'createdAt': DateTime(2026, 1, 1),
          'eventDate': DateTime(2026, 12, 30),
        },
      );
      final createdLateEventEarly = SearchResultModel.fromEventFirestore(
        documentId: 'evt_early',
        data: {
          'title': 'Early Event',
          'createdAt': DateTime(2026, 12, 20),
          'eventDate': DateTime(2026, 12, 10),
        },
      );
      final nullDateEvent = SearchResultModel.fromEventFirestore(
        documentId: 'evt_null',
        data: {'title': 'Undated Event'},
      );

      final newestFirst = datasource.filterAndSortResults(
        [createdLateEventEarly, nullDateEvent, createdEarlyEventLate],
        const SearchQueryParams(sortBy: SearchSortOption.newestFirst),
      );
      expect(
        newestFirst.map((e) => e.id).toList(),
        ['evt_late', 'evt_early', 'evt_null'],
      );

      final oldestFirst = datasource.filterAndSortResults(
        [createdEarlyEventLate, nullDateEvent, createdLateEventEarly],
        const SearchQueryParams(sortBy: SearchSortOption.oldestFirst),
      );
      expect(
        oldestFirst.map((e) => e.id).toList(),
        ['evt_early', 'evt_late', 'evt_null'],
      );
    });
  });

  group('Search history reliability', () {
    test('identical normalized queries generate identical deterministic doc IDs',
        () {
      final id1 = SearchRemoteDataSourceImpl.buildHistoryDocId(
        '  Sajjan   Raj VAIDYA ',
      );
      final id2 = SearchRemoteDataSourceImpl.buildHistoryDocId(
        'sajjan raj vaidya',
      );
      final id3 = SearchRemoteDataSourceImpl.buildHistoryDocId(
        'Indie Rock Hub',
      );

      expect(id1, equals(id2));
      expect(id1, isNot(equals(id3)));
    });

    test('computeExcessHistoryIds and deleteInBatches enforce 20-record cap',
        () async {
      final orderedIds = List<String>.generate(25, (i) => 'doc_$i');
      final excessIds =
          SearchRemoteDataSourceImpl.computeExcessHistoryIds(orderedIds);

      expect(excessIds.length, 5);
      expect(excessIds, ['doc_20', 'doc_21', 'doc_22', 'doc_23', 'doc_24']);

      final remaining = List<String>.from(orderedIds);
      await SearchRemoteDataSourceImpl.deleteInBatches<String>(
        excessIds,
        (chunk) async => remaining.removeWhere(chunk.contains),
      );
      expect(remaining.length, SearchRemoteDataSourceImpl.maxHistoryItems);
    });

    test('deleteInBatches clears more than 400 records across multiple batches',
        () async {
      final allIds = List<String>.generate(450, (i) => 'doc_$i');
      final batchSizes = <int>[];
      final deleted = <String>[];

      await SearchRemoteDataSourceImpl.deleteInBatches<String>(
        allIds,
        (chunk) async {
          batchSizes.add(chunk.length);
          deleted.addAll(chunk);
        },
      );

      expect(batchSizes, [400, 50]);
      expect(deleted.length, 450);
    });
  });
}
