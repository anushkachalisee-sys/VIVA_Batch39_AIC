import 'dart:async';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:viva/core/errors/failures.dart';
import 'package:viva/features/artist_view_profile/data/models/artist_view_profile_model.dart';
import 'package:viva/features/events/data/datasources/event_remote_datasource.dart';
import 'package:viva/features/events/data/models/event_model.dart';
import 'package:viva/features/events/data/repositories/event_repository_impl.dart';
import 'package:viva/features/search/data/models/search_result_model.dart';
import 'package:viva/features/search/domain/entities/search_result_entity.dart';

class _FakeEventRemoteDataSource implements EventRemoteDataSource {
  final Map<String, EventModel> _store = {};
  final Set<String> _bookmarks = {};
  String currentArtistId = 'artist_1';
  String currentArtistName = 'Luna Rae';
  bool isAuthenticated = true;
  bool isArtistRole = true;
  Object? errorToThrow;
  int _counter = 0;

  @override
  Future<EventModel> createEvent(
    EventModel event, {
    bool isDraft = false,
  }) async {
    if (errorToThrow != null) throw errorToThrow!;
    if (!isAuthenticated) {
      throw const AuthFailure('User is not authenticated. Please log in.');
    }
    if (!isArtistRole) {
      throw const AuthFailure('Only artists can create or modify events.');
    }

    _counter += 1;
    final id = 'evt_firestore_$_counter';
    final now = DateTime(2026, 10, 1, 12, 0);
    final created = event.copyWith(
      eventId: id,
      artistId: currentArtistId,
      artistName: currentArtistName,
      isDraft: isDraft,
      availabilityStatus: isDraft ? 'Draft Saved' : 'Tickets Available',
      createdAt: now,
      updatedAt: now,
    );
    _store[id] = created;
    return created;
  }

  @override
  Future<EventModel> updateEvent(EventModel event) async {
    if (errorToThrow != null) throw errorToThrow!;
    if (!isAuthenticated) {
      throw const AuthFailure('User is not authenticated. Please log in.');
    }
    if (!isArtistRole) {
      throw const AuthFailure('Only artists can create or modify events.');
    }
    final existing = _store[event.eventId];
    if (existing == null) {
      throw const ServerFailure('Event to update was not found.', code: 'not-found');
    }
    EventRemoteDataSourceImpl.assertEventOwnership(
      existing.artistId,
      currentArtistId,
    );

    final updated = event.copyWith(
      artistId: currentArtistId,
      createdAt: existing.createdAt,
      updatedAt: DateTime(2026, 10, 2, 12, 0),
    );
    _store[event.eventId] = updated;
    return updated;
  }

  @override
  Future<EventModel> publishDraft(String eventId) async {
    if (errorToThrow != null) throw errorToThrow!;
    if (!isAuthenticated) {
      throw const AuthFailure('User is not authenticated. Please log in.');
    }
    if (!isArtistRole) {
      throw const AuthFailure('Only artists can create or modify events.');
    }
    final existing = _store[eventId];
    if (existing == null) {
      throw const ServerFailure('Draft event not found.', code: 'not-found');
    }
    EventRemoteDataSourceImpl.assertEventOwnership(
      existing.artistId,
      currentArtistId,
    );

    final published = existing.copyWith(
      isDraft: false,
      availabilityStatus: 'Tickets Available',
      updatedAt: DateTime(2026, 10, 2, 15, 0),
    );
    _store[eventId] = published;
    return published;
  }

  @override
  Future<List<EventModel>> getPublishedEvents() async {
    if (errorToThrow != null) throw errorToThrow!;
    return _store.values
        .where((e) => !e.isDraft)
        .map((e) => e.copyWith(isBookmarked: _bookmarks.contains(e.eventId)))
        .toList();
  }

  @override
  Future<List<EventModel>> getEventsByArtist({
    String? artistId,
    bool includeDrafts = false,
  }) async {
    if (errorToThrow != null) throw errorToThrow!;
    final targetId = artistId ?? (isAuthenticated ? currentArtistId : null);
    if (targetId == null) {
      throw const AuthFailure('User is not authenticated. Please log in.');
    }
    return _store.values
        .where((e) => e.artistId == targetId && (includeDrafts || !e.isDraft))
        .toList();
  }

  @override
  Future<EventModel?> getEventById(String eventId) async {
    if (errorToThrow != null) throw errorToThrow!;
    final event = _store[eventId];
    if (event == null) return null;
    return event.copyWith(isBookmarked: _bookmarks.contains(eventId));
  }

  @override
  Future<bool> toggleBookmark(String eventId) async {
    if (errorToThrow != null) throw errorToThrow!;
    if (!isAuthenticated) {
      throw const AuthFailure('Please log in to bookmark events.');
    }
    if (_bookmarks.contains(eventId)) {
      _bookmarks.remove(eventId);
      return false;
    }
    _bookmarks.add(eventId);
    return true;
  }

  @override
  Future<Set<String>> getBookmarkedEventIds() async {
    if (errorToThrow != null) throw errorToThrow!;
    if (!isAuthenticated) return {};
    return Set<String>.from(_bookmarks);
  }
}

EventModel _sampleEvent({
  String eventId = 'evt_temp',
  String artistId = '',
  DateTime? eventDateTime,
  DateTime? createdAt,
  DateTime? updatedAt,
}) {
  return EventModel(
    eventId: eventId,
    artistId: artistId,
    eventName: 'Luna Rae — Live in Kathmandu',
    artistName: 'Luna Rae',
    eventImage: 'assets/images/artists/lana_del_rey.jpg',
    eventDate: '18 Oct',
    eventTime: '7:00 PM',
    endTime: '9:00 PM',
    venue: 'Hyatt Regency, Kathmandu',
    location: 'Kathmandu',
    category: 'Concerts',
    description: 'Evening of live music.',
    ticketPrice: 2500.0,
    capacity: 300,
    monthGroup: 'October',
    isFeatured: true,
    eventDateTime: eventDateTime ?? DateTime(2026, 10, 18, 19, 0),
    createdAt: createdAt,
    updatedAt: updatedAt,
  );
}

void main() {
  group('EventModel Firestore & Compatibility', () {
    test('toFirestore writes canonical Timestamps and US12/US25 compatibility keys',
        () {
      final created = DateTime(2026, 10, 1, 10, 0);
      final updated = DateTime(2026, 10, 1, 11, 0);
      final eventDate = DateTime(2026, 10, 18, 19, 0);
      final model = _sampleEvent(
        eventId: 'evt_1',
        artistId: 'artist_1',
        eventDateTime: eventDate,
        createdAt: created,
        updatedAt: updated,
      );

      final firestoreMap = model.toFirestore();
      expect(firestoreMap['eventId'], 'evt_1');
      expect(firestoreMap['artistId'], 'artist_1');
      expect(firestoreMap['eventName'], 'Luna Rae — Live in Kathmandu');
      expect(firestoreMap['title'], 'Luna Rae — Live in Kathmandu');
      expect(firestoreMap['date'], isA<Timestamp>());
      expect((firestoreMap['date'] as Timestamp).toDate(), eventDate);
      expect(firestoreMap['dateTimeLabel'], '18 Oct • 7:00 PM');
      expect(firestoreMap['ticketStatus'], 'Tickets Available');
      expect(firestoreMap['status'], EventModel.statusPublished);
      expect(firestoreMap['genres'], isEmpty);
      expect(firestoreMap['isDraft'], isFalse);
      expect((firestoreMap['createdAt'] as Timestamp).toDate(), created);
      expect((firestoreMap['updatedAt'] as Timestamp).toDate(), updated);

      // Compatibility with US12 ArtistViewProfileModel
      final artistViewEvent = ArtistViewProfileModel.eventFromMap(
        firestoreMap,
        documentId: 'evt_1',
      );
      expect(artistViewEvent.id, 'evt_1');
      expect(artistViewEvent.title, 'Luna Rae — Live in Kathmandu');
      expect(artistViewEvent.venue, 'Hyatt Regency, Kathmandu');
      expect(artistViewEvent.ticketStatus, 'Tickets Available');

      // Compatibility with US25 SearchResultModel
      final searchResult = SearchResultModel.fromEventFirestore(
        documentId: 'evt_1',
        data: firestoreMap,
      );
      expect(searchResult.id, 'evt_1');
      expect(searchResult.category, SearchResultCategory.event);
      expect(searchResult.title, 'Luna Rae — Live in Kathmandu');
      expect(searchResult.eventDate, eventDate);
    });

    test('fromMap safely handles missing and nullable fields', () {
      final parsed = EventModel.fromMap(const {}, documentId: 'doc_empty');
      expect(parsed.eventId, 'doc_empty');
      expect(parsed.artistId, '');
      expect(parsed.eventName, '');
      expect(parsed.eventDateTime, isNull);
      expect(parsed.createdAt, isNull);
      expect(parsed.updatedAt, isNull);
      expect(parsed.isDraft, isFalse);
      expect(parsed.ticketPrice, 15.0);
    });

    test('copyWith can intentionally clear nullable date fields', () {
      final model = _sampleEvent(
        eventDateTime: DateTime(2026, 10, 18),
        createdAt: DateTime(2026, 10, 1),
        updatedAt: DateTime(2026, 10, 2),
      );

      final retained = model.copyWith(eventName: 'Updated Name');
      expect(retained.eventDateTime, DateTime(2026, 10, 18));
      expect(retained.createdAt, DateTime(2026, 10, 1));
      expect(retained.updatedAt, DateTime(2026, 10, 2));

      final cleared = model.copyWith(
        eventDateTime: null,
        createdAt: null,
        updatedAt: null,
      );
      expect(cleared.eventDateTime, isNull);
      expect(cleared.createdAt, isNull);
      expect(cleared.updatedAt, isNull);
    });

    test('parses and serializes genres without treating category as a genre',
        () {
      final model = _sampleEvent().copyWith(genres: ['Indie', 'Pop']);
      expect(model.genres, ['Indie', 'Pop']);

      final json = model.toJson();
      expect(json['genres'], ['Indie', 'Pop']);

      final firestoreMap = model.toFirestore();
      expect(firestoreMap['genres'], ['Indie', 'Pop']);

      final parsedFromFirestore = EventModel.fromMap(
        firestoreMap,
        documentId: 'evt_genres',
      );
      expect(parsedFromFirestore.genres, ['Indie', 'Pop']);

      // Legacy single-string genre support
      final parsedLegacyString = EventModel.fromMap({
        'category': 'Concerts',
        'genre': 'Rock, Alternative',
      });
      expect(parsedLegacyString.genres, ['Rock', 'Alternative']);

      // Older documents without genres default to empty list, never category
      final olderDoc = EventModel.fromMap({
        'eventName': 'Old Concert',
        'category': 'Concerts',
      });
      expect(olderDoc.genres, isEmpty);
    });

    test('handles published, cancelled, legacy cancellation, and Sold Out', () {
      final published = EventModel.fromMap({
        'eventName': 'Active Show',
        'status': 'published',
        'availabilityStatus': 'Sold Out',
        'isDraft': false,
      });
      expect(published.status, EventModel.statusPublished);
      expect(published.availabilityStatus, 'Sold Out');
      expect(published.isCancelled, isFalse);

      // Legacy doc with Sold Out and no status field must not be cancelled
      final legacySoldOut = EventModel.fromMap({
        'eventName': 'Legacy Sold Out',
        'availabilityStatus': 'Sold Out',
        'isDraft': false,
      });
      expect(legacySoldOut.status, EventModel.statusPublished);
      expect(legacySoldOut.isCancelled, isFalse);

      // Explicit cancelled status
      final cancelledStatus = EventModel.fromMap({
        'eventName': 'Cancelled Show',
        'status': 'cancelled',
        'isDraft': false,
      });
      expect(cancelledStatus.status, EventModel.statusCancelled);
      expect(cancelledStatus.isCancelled, isTrue);

      // Legacy cancellation representations
      final legacyAvailCancelled = EventModel.fromMap({
        'eventName': 'Legacy Cancelled',
        'availabilityStatus': 'Cancelled',
        'isDraft': false,
      });
      expect(legacyAvailCancelled.status, EventModel.statusCancelled);
      expect(legacyAvailCancelled.isCancelled, isTrue);

      final legacyBoolCancelled = EventModel.fromMap({
        'eventName': 'Legacy Flag Cancelled',
        'isCancelled': true,
        'isDraft': false,
      });
      expect(legacyBoolCancelled.status, EventModel.statusCancelled);
      expect(legacyBoolCancelled.isCancelled, isTrue);

      // Draft -> published transition via copyWith
      final draft = _sampleEvent().copyWith(isDraft: true);
      expect(draft.status, EventModel.statusDraft);
      final republished = draft.copyWith(isDraft: false);
      expect(republished.status, EventModel.statusPublished);
    });

    test('isUpcoming uses actual eventDateTime and legacy date without hardcoded 2026',
        () {
      final now = DateTime(2028, 6, 15, 14, 0);

      final futureEvent = _sampleEvent(
        eventDateTime: DateTime(2028, 6, 15, 19, 0),
      );
      expect(futureEvent.isUpcoming(now), isTrue);

      final pastEvent = _sampleEvent(
        eventDateTime: DateTime(2028, 6, 15, 13, 0),
      );
      expect(pastEvent.isUpcoming(now), isFalse);

      // Legacy `date` Timestamp mapped to eventDateTime
      final legacyDateFuture = EventModel.fromMap({
        'eventName': 'Legacy Future',
        'date': Timestamp.fromDate(DateTime(2028, 7, 1, 20, 0)),
      });
      expect(legacyDateFuture.isUpcoming(now), isTrue);

      // Label-only date with explicit year in the future (even if > 2026)
      final labelExplicitFuture = EventModel.fromMap({
        'eventName': 'Label Future',
        'eventDate': '20 Jul 2028',
      });
      expect(labelExplicitFuture.isUpcoming(now), isTrue);
      expect(labelExplicitFuture.sortableDate.year, 2028);

      // Label-only date without year uses now.year instead of 2026
      final labelNoYearPast = EventModel.fromMap({
        'eventName': 'Label Past Same Year',
        'eventDate': '10 May',
      });
      expect(labelNoYearPast.isUpcoming(now), isFalse);

      final labelNoYearFuture = EventModel.fromMap({
        'eventName': 'Label Future Same Year',
        'eventDate': '20 Jul',
      });
      expect(labelNoYearFuture.isUpcoming(now), isTrue);
    });
  });

  group('EventRemoteDataSourceImpl Auth, Ownership & Error Mapping', () {
    test('assertArtistRole accepts artist and rejects listener or empty role', () {
      expect(() => EventRemoteDataSourceImpl.assertArtistRole('artist'),
          returnsNormally);
      expect(() => EventRemoteDataSourceImpl.assertArtistRole('Artist'),
          returnsNormally);
      expect(
        () => EventRemoteDataSourceImpl.assertArtistRole('listener'),
        throwsA(isA<AuthFailure>()),
      );
      expect(
        () => EventRemoteDataSourceImpl.assertArtistRole(null),
        throwsA(isA<AuthFailure>()),
      );
    });

    test('assertEventOwnership permits owner and rejects other users', () {
      expect(
        () => EventRemoteDataSourceImpl.assertEventOwnership(
          'artist_1',
          'artist_1',
        ),
        returnsNormally,
      );
      expect(
        () => EventRemoteDataSourceImpl.assertEventOwnership(
          'artist_1',
          'artist_2',
        ),
        throwsA(isA<AuthFailure>()),
      );
      expect(
        () => EventRemoteDataSourceImpl.assertEventOwnership(null, 'artist_1'),
        throwsA(isA<AuthFailure>()),
      );
    });

    test('runEventOperation maps platform exceptions to ServerFailure', () async {
      final datasource = EventRemoteDataSourceImpl();

      await expectLater(
        () => datasource.runEventOperation(() async {
          throw FirebaseException(
            plugin: 'cloud_firestore',
            code: 'permission-denied',
            message: 'Missing permissions',
          );
        }),
        throwsA(
          isA<ServerFailure>()
              .having((f) => f.code, 'code', 'permission-denied'),
        ),
      );

      await expectLater(
        () => datasource.runEventOperation(() async {
          throw const SocketException('No internet');
        }),
        throwsA(
          isA<ServerFailure>()
              .having((f) => f.code, 'code', 'network-request-failed'),
        ),
      );

      await expectLater(
        () => datasource.runEventOperation(() async {
          throw TimeoutException('Timed out');
        }),
        throwsA(
          isA<ServerFailure>().having((f) => f.code, 'code', 'timeout'),
        ),
      );
    });
  });

  group('EventRepositoryImpl', () {
    late _FakeEventRemoteDataSource fakeDataSource;
    late EventRepositoryImpl repository;

    setUp(() {
      fakeDataSource = _FakeEventRemoteDataSource();
      repository = EventRepositoryImpl(remoteDataSource: fakeDataSource);
    });

    test('creates, publishes draft, updates, and queries events', () async {
      final draft = await repository.createEvent(_sampleEvent(), isDraft: true);
      expect(draft.isDraft, isTrue);
      expect(draft.artistId, 'artist_1');
      expect(draft.availabilityStatus, 'Draft Saved');

      // Draft is excluded from published list and default artist profile query
      expect(await repository.getPublishedEvents(), isEmpty);
      expect(await repository.getEventsByArtist(), isEmpty);
      // Draft is included only when includeDrafts is true
      expect((await repository.getEventsByArtist(includeDrafts: true)).length, 1);

      final published = await repository.publishDraft(draft.eventId);
      expect(published.isDraft, isFalse);
      expect(published.availabilityStatus, 'Tickets Available');
      expect((await repository.getPublishedEvents()).length, 1);
      expect((await repository.getEventsByArtist()).length, 1);

      final updated = await repository.updateEvent(
        published.copyWith(venue: 'Dasharath Rangasala'),
      );
      expect(updated.venue, 'Dasharath Rangasala');
    });

    test('blocks unauthenticated, non-artist, and non-owner modifications',
        () async {
      final created = await repository.createEvent(_sampleEvent());

      fakeDataSource.isAuthenticated = false;
      await expectLater(
        () => repository.createEvent(_sampleEvent()),
        throwsA(isA<AuthFailure>()),
      );

      fakeDataSource.isAuthenticated = true;
      fakeDataSource.isArtistRole = false;
      await expectLater(
        () => repository.createEvent(_sampleEvent()),
        throwsA(isA<AuthFailure>()),
      );

      fakeDataSource.isArtistRole = true;
      fakeDataSource.currentArtistId = 'other_artist';
      await expectLater(
        () => repository.updateEvent(created.copyWith(venue: 'Hacked Venue')),
        throwsA(isA<AuthFailure>()),
      );
    });

    test('toggles bookmarks and wraps unexpected errors in ServerFailure',
        () async {
      final created = await repository.createEvent(_sampleEvent());
      expect(await repository.toggleBookmark(created.eventId), isTrue);
      expect(await repository.getBookmarkedEventIds(), contains(created.eventId));
      expect((await repository.getEventById(created.eventId))?.isBookmarked, isTrue);

      expect(await repository.toggleBookmark(created.eventId), isFalse);
      expect(await repository.getBookmarkedEventIds(), isEmpty);

      fakeDataSource.errorToThrow = Exception('Unexpected crash');
      await expectLater(
        () => repository.getPublishedEvents(),
        throwsA(isA<ServerFailure>()),
      );
    });
  });
}
