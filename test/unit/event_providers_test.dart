import 'package:flutter_test/flutter_test.dart';
import 'package:viva/core/errors/failures.dart';
import 'package:viva/features/events/data/models/event_model.dart';
import 'package:viva/features/events/domain/repositories/event_repository.dart';
import 'package:viva/features/events/presentation/providers/artist_event_provider.dart';
import 'package:viva/features/events/presentation/providers/event_provider.dart';
import 'package:viva/features/music_discovery/domain/entities/artist_relations_entity.dart';
import 'package:viva/features/music_discovery/domain/repositories/artist_relations_repository.dart';
import 'package:viva/features/music_preferences/domain/entities/music_preference_entity.dart';
import 'package:viva/features/music_preferences/domain/repositories/music_preference_repository.dart';

class _FakeEventRepository implements EventRepository {
  final Map<String, EventModel> _store = {};
  final Set<String> _bookmarks = {};
  int createCalls = 0;
  int updateCalls = 0;
  Object? errorToThrow;
  String authenticatedArtistId = 'artist_uid_42';
  String authenticatedArtistName = 'Sajjan Raj Vaidya';

  void seed(EventModel event) {
    _store[event.eventId] = event;
  }

  @override
  Future<EventModel> createEvent(
    EventModel event, {
    bool isDraft = false,
  }) async {
    createCalls += 1;
    if (errorToThrow != null) throw errorToThrow!;

    final id = 'fs_evt_$createCalls';
    final saved = event.copyWith(
      eventId: id,
      artistId: authenticatedArtistId,
      artistName: authenticatedArtistName,
      isDraft: isDraft,
      availabilityStatus: isDraft ? 'Draft Saved' : 'Tickets Available',
      createdAt: DateTime(2026, 11, 1),
      updatedAt: DateTime(2026, 11, 1),
    );
    _store[id] = saved;
    return saved;
  }

  @override
  Future<EventModel> updateEvent(EventModel event) async {
    updateCalls += 1;
    if (errorToThrow != null) throw errorToThrow!;
    if (!_store.containsKey(event.eventId)) {
      throw const ServerFailure('Event not found', code: 'not-found');
    }
    final updated = event.copyWith(
      artistId: authenticatedArtistId,
      artistName: authenticatedArtistName,
      updatedAt: DateTime(2026, 11, 2),
    );
    _store[event.eventId] = updated;
    return updated;
  }

  @override
  Future<EventModel> publishDraft(String eventId) async {
    if (errorToThrow != null) throw errorToThrow!;
    final existing = _store[eventId]!;
    final published = existing.copyWith(
      isDraft: false,
      availabilityStatus: 'Tickets Available',
    );
    _store[eventId] = published;
    return published;
  }

  @override
  Future<List<EventModel>> getPublishedEvents() async {
    if (errorToThrow != null) throw errorToThrow!;
    return _store.values
        .map((e) => e.copyWith(isBookmarked: _bookmarks.contains(e.eventId)))
        .toList();
  }

  @override
  Future<List<EventModel>> getEventsByArtist({
    String? artistId,
    bool includeDrafts = false,
  }) async {
    if (errorToThrow != null) throw errorToThrow!;
    final target = artistId ?? authenticatedArtistId;
    return _store.values
        .where((e) => e.artistId == target && (includeDrafts || !e.isDraft))
        .toList();
  }

  @override
  Future<EventModel?> getEventById(String eventId) async {
    if (errorToThrow != null) throw errorToThrow!;
    return _store[eventId];
  }

  @override
  Future<bool> toggleBookmark(String eventId) async {
    if (errorToThrow != null) throw errorToThrow!;
    if (_bookmarks.contains(eventId)) {
      _bookmarks.remove(eventId);
      return false;
    }
    _bookmarks.add(eventId);
    return true;
  }

  @override
  Future<Set<String>> getBookmarkedEventIds() async {
    return Set<String>.from(_bookmarks);
  }
}

class _FakeArtistRelationsRepository implements ArtistRelationsRepository {
  Set<String> followedIds = {};
  Object? errorToThrow;

  @override
  Future<Set<String>> getFollowedArtistIds() async {
    if (errorToThrow != null) throw errorToThrow!;
    return Set<String>.from(followedIds);
  }

  @override
  Future<Set<String>> getFavouriteArtistIds() async => {};

  @override
  Future<ArtistRelationsEntity> getUserArtistRelations() async {
    return ArtistRelationsEntity(
      followedArtistIds: await getFollowedArtistIds(),
      favouriteArtistIds: const {},
    );
  }

  @override
  Future<void> followArtist(String artistId) async {}

  @override
  Future<void> unfollowArtist(String artistId) async {}

  @override
  Future<void> addFavouriteArtist(String artistId) async {}

  @override
  Future<void> removeFavouriteArtist(String artistId) async {}
}

class _FakeMusicPreferenceRepository implements MusicPreferenceRepository {
  String? currentUserId = 'listener_1';
  MusicPreference? preference;
  Object? errorToThrow;

  @override
  String? getCurrentUserId() => currentUserId;

  @override
  Future<MusicPreference?> getMusicPreferencesByUserId(String userId) async {
    if (errorToThrow != null) throw errorToThrow!;
    return preference;
  }

  @override
  Future<void> saveMusicPreferences(MusicPreference preferences) async {}

  @override
  Future<void> updateMusicPreferences(MusicPreference preferences) async {}
}

void main() {
  group('ArtistEventProvider', () {
    test('zero-arg constructor preserves in-memory publishing for widget tests',
        () async {
      final provider = ArtistEventProvider();
      final published = await provider.publishEvent();

      expect(published, isNotNull);
      expect(provider.isPublished, isTrue);
      expect(provider.errorMessage, isNull);
    });

    test('persists draft, updates same Firestore doc on publish, and uses dynamic metadata',
        () async {
      final repo = _FakeEventRepository();
      final provider = ArtistEventProvider(repository: repo);
      provider.syncAuthenticatedArtist(
        artistId: 'artist_uid_42',
        artistName: 'Sajjan Raj Vaidya',
      );
      provider.setEventTitle('Kathmandu Acoustic Night');
      provider.setEventDate(DateTime(2026, 12, 12));
      provider.setVenue('Patan Durbar Square, Lalitpur');

      final draft = await provider.saveDraft();
      expect(draft, isNotNull);
      expect(draft!.eventId, 'fs_evt_1');
      expect(draft.artistId, 'artist_uid_42');
      expect(draft.artistName, 'Sajjan Raj Vaidya');
      expect(draft.monthGroup, 'December');
      expect(draft.location, 'Lalitpur');
      expect(draft.isDraft, isTrue);
      expect(provider.draftEvents.length, 1);

      final published = await provider.publishEvent();
      expect(published, isNotNull);
      expect(published!.eventId, 'fs_evt_1');
      expect(published.isDraft, isFalse);
      expect(repo.createCalls, 1);
      expect(repo.updateCalls, 1);
      expect(provider.isPublished, isTrue);
      expect(provider.draftEvents, isEmpty);
    });

    test('sets errorMessage and returns null when publishing fails', () async {
      final repo = _FakeEventRepository()
        ..errorToThrow = const AuthFailure('Only artists can create events.');
      final provider = ArtistEventProvider(repository: repo);

      final result = await provider.publishEvent();
      expect(result, isNull);
      expect(provider.isPublished, isFalse);
      expect(provider.isSubmitting, isFalse);
      expect(provider.errorMessage, 'Only artists can create events.');
    });
  });

  group('EventProvider', () {
    test('zero-arg constructor initializes 3 sample events', () {
      final provider = EventProvider();
      expect(provider.events.length, 3);
      expect(provider.featuredEvent, isNotNull);
    });

    test('loadEvents fetches published events and excludes drafts', () async {
      final repo = _FakeEventRepository();
      repo.seed(
        EventModel(
          eventId: 'pub_1',
          artistId: 'artist_1',
          eventName: 'Winter Live',
          artistName: 'Luna Rae',
          eventImage: 'assets/images/artists/lana_del_rey.jpg',
          eventDate: '10 Dec',
          eventTime: '7:00 PM',
          venue: 'Patan, Lalitpur',
          location: 'Lalitpur',
          category: 'Concerts',
          description: 'Live show',
          ticketPrice: 1500,
          monthGroup: 'December',
          isDraft: false,
          eventDateTime: DateTime(2026, 12, 10, 19, 0),
        ),
      );
      repo.seed(
        EventModel(
          eventId: 'draft_1',
          artistId: 'artist_1',
          eventName: 'Secret Draft',
          artistName: 'Luna Rae',
          eventImage: 'assets/images/artists/lana_del_rey.jpg',
          eventDate: '15 Dec',
          eventTime: '8:00 PM',
          venue: 'Thamel, Kathmandu',
          location: 'Kathmandu',
          category: 'Concerts',
          description: 'Draft show',
          ticketPrice: 1000,
          monthGroup: 'December',
          isDraft: true,
          eventDateTime: DateTime(2026, 12, 15, 20, 0),
        ),
      );

      final provider = EventProvider(
        repository: repo,
        nowProvider: () => DateTime(2026, 12, 1, 10, 0),
      );
      await provider.loadEvents();

      expect(provider.hasLoaded, isTrue);
      expect(provider.events.length, 1);
      expect(provider.events.first.eventId, 'pub_1');
      expect(provider.errorMessage, isNull);
    });

    test('excludes past and cancelled events and computes This Week dynamically',
        () async {
      final now = DateTime(2027, 3, 10, 12, 0);
      final repo = _FakeEventRepository();

      // Upcoming this week (in 3 days)
      repo.seed(
        EventModel(
          eventId: 'evt_this_week',
          artistId: 'a1',
          eventName: 'This Week Show',
          artistName: 'Barsha Tamang',
          eventImage: 'assets/images/artists/lana_del_rey.jpg',
          eventDate: '13 Mar',
          eventTime: '7:00 PM',
          venue: 'Patan, Lalitpur',
          location: 'Lalitpur',
          category: 'Concerts',
          description: 'Upcoming this week',
          ticketPrice: 1200,
          monthGroup: 'March',
          isThisWeek: false, // stale false flag should be ignored dynamically
          eventDateTime: DateTime(2027, 3, 13, 19, 0),
        ),
      );
      // Upcoming later (in 20 days)
      repo.seed(
        EventModel(
          eventId: 'evt_later',
          artistId: 'a2',
          eventName: 'Later Show',
          artistName: 'Sajjan Raj Vaidya',
          eventImage: 'assets/images/artists/sza.jpg',
          eventDate: '30 Mar',
          eventTime: '7:00 PM',
          venue: 'Thamel, Kathmandu',
          location: 'Kathmandu',
          category: 'Concerts',
          description: 'Later this month',
          ticketPrice: 1500,
          monthGroup: 'March',
          isThisWeek: true, // stale true flag should be ignored dynamically
          eventDateTime: DateTime(2027, 3, 30, 19, 0),
        ),
      );
      // Past event
      repo.seed(
        EventModel(
          eventId: 'evt_past',
          artistId: 'a1',
          eventName: 'Past Show',
          artistName: 'Barsha Tamang',
          eventImage: 'assets/images/artists/lana_del_rey.jpg',
          eventDate: '01 Mar',
          eventTime: '7:00 PM',
          venue: 'Thamel, Kathmandu',
          location: 'Kathmandu',
          category: 'Concerts',
          description: 'Past event',
          ticketPrice: 1000,
          monthGroup: 'March',
          eventDateTime: DateTime(2027, 3, 1, 19, 0),
        ),
      );
      // Cancelled event
      repo.seed(
        EventModel(
          eventId: 'evt_cancelled',
          artistId: 'a1',
          eventName: 'Cancelled Show',
          artistName: 'Barsha Tamang',
          eventImage: 'assets/images/artists/lana_del_rey.jpg',
          eventDate: '15 Mar',
          eventTime: '7:00 PM',
          venue: 'Thamel, Kathmandu',
          location: 'Kathmandu',
          category: 'Concerts',
          description: 'Cancelled',
          ticketPrice: 1000,
          monthGroup: 'March',
          status: EventModel.statusCancelled,
          eventDateTime: DateTime(2027, 3, 15, 19, 0),
        ),
      );

      final provider = EventProvider(
        repository: repo,
        nowProvider: () => now,
      );
      await provider.loadEvents();

      expect(
        provider.upcomingEvents.map((e) => e.eventId).toList(),
        ['evt_this_week', 'evt_later'],
      );
      expect(
        provider.discoverEvents.map((e) => e.eventId).toList(),
        ['evt_this_week', 'evt_later'],
      );

      provider.setSelectedCategory('This week');
      expect(
        provider.discoverEvents.map((e) => e.eventId).toList(),
        ['evt_this_week'],
      );

      provider.setLocationFilter('All');
      provider.setDateFilter('This week');
      expect(
        provider.filteredEvents.map((e) => e.eventId).toList(),
        ['evt_this_week'],
      );
    });

    test('matches followed artists and preferred genres without treating category as genre',
        () async {
      final now = DateTime(2027, 4, 1, 10, 0);
      final repo = _FakeEventRepository();
      final relationsRepo = _FakeArtistRelationsRepository()
        ..followedIds = {'artist_followed'};
      final prefsRepo = _FakeMusicPreferenceRepository()
        ..preference = const MusicPreference(
          userId: 'listener_1',
          genres: ['Indie', 'Concerts'],
          languages: ['English'],
          artists: [],
          moods: [],
        );

      repo.seed(
        EventModel(
          eventId: 'evt_followed_only',
          artistId: 'artist_followed',
          eventName: 'Followed Artist Live',
          artistName: 'Barsha Tamang',
          eventImage: 'assets/images/artists/lana_del_rey.jpg',
          eventDate: '10 Apr',
          eventTime: '7:00 PM',
          venue: 'Patan, Lalitpur',
          location: 'Lalitpur',
          category: 'Live music',
          genres: const ['Acoustic'],
          description: 'Followed artist show',
          ticketPrice: 1200,
          monthGroup: 'April',
          eventDateTime: DateTime(2027, 4, 10, 19, 0),
        ),
      );
      repo.seed(
        EventModel(
          eventId: 'evt_genre_match',
          artistId: 'artist_other',
          eventName: 'Indie Night',
          artistName: 'Sajjan Raj Vaidya',
          eventImage: 'assets/images/artists/sza.jpg',
          eventDate: '08 Apr',
          eventTime: '8:00 PM',
          venue: 'Thamel, Kathmandu',
          location: 'Kathmandu',
          category: 'Live music',
          genres: const ['indie', 'Folk'],
          description: 'Genre matched show',
          ticketPrice: 1500,
          monthGroup: 'April',
          eventDateTime: DateTime(2027, 4, 8, 20, 0),
        ),
      );
      // Category is 'Concerts', genres is empty -> must NOT match preferred genre 'Concerts'
      repo.seed(
        EventModel(
          eventId: 'evt_category_only',
          artistId: 'artist_unmatched',
          eventName: 'Unmatched Concert',
          artistName: 'Other Artist',
          eventImage: 'assets/images/artists/the_weekend.jpg',
          eventDate: '06 Apr',
          eventTime: '6:00 PM',
          venue: 'Thamel, Kathmandu',
          location: 'Kathmandu',
          category: 'Concerts',
          genres: const [],
          description: 'No genres field',
          ticketPrice: 2000,
          monthGroup: 'April',
          eventDateTime: DateTime(2027, 4, 6, 18, 0),
        ),
      );

      final provider = EventProvider(
        repository: repo,
        artistRelationsRepository: relationsRepo,
        musicPreferenceRepository: prefsRepo,
        nowProvider: () => now,
      );
      await provider.loadEvents();

      expect(
        provider.followedArtistEvents.map((e) => e.eventId).toList(),
        ['evt_followed_only'],
      );
      expect(
        provider.recommendedEvents.map((e) => e.eventId).toList(),
        ['evt_followed_only', 'evt_genre_match'],
      );
      expect(
        provider.matchesPreferredGenre(
          provider.upcomingEvents
              .firstWhere((e) => e.eventId == 'evt_category_only'),
        ),
        isFalse,
      );
    });

    test('basic discovery still works when signed out, missing preferences, or personalization fails',
        () async {
      final now = DateTime(2027, 5, 1, 10, 0);
      final repo = _FakeEventRepository();
      repo.seed(
        EventModel(
          eventId: 'evt_pub',
          artistId: 'artist_1',
          eventName: 'Spring Fest',
          artistName: 'Barsha Tamang',
          eventImage: 'assets/images/artists/lana_del_rey.jpg',
          eventDate: '15 May',
          eventTime: '6:00 PM',
          venue: 'Thamel, Kathmandu',
          location: 'Kathmandu',
          category: 'Festivals',
          genres: const ['Pop'],
          description: 'Open festival',
          ticketPrice: 1000,
          monthGroup: 'May',
          eventDateTime: DateTime(2027, 5, 15, 18, 0),
        ),
      );

      // 1. Signed-out user
      final signedOutRelations = _FakeArtistRelationsRepository()
        ..errorToThrow = const AuthFailure('Not signed in');
      final signedOutPrefs = _FakeMusicPreferenceRepository()
        ..currentUserId = null;

      final signedOutProvider = EventProvider(
        repository: repo,
        artistRelationsRepository: signedOutRelations,
        musicPreferenceRepository: signedOutPrefs,
        nowProvider: () => now,
      );
      await signedOutProvider.loadEvents();
      expect(signedOutProvider.errorMessage, isNull);
      expect(signedOutProvider.upcomingEvents.length, 1);
      expect(signedOutProvider.followedArtistEvents, isEmpty);
      expect(signedOutProvider.recommendedEvents, isEmpty);

      // 2. Missing preferences (null)
      final emptyPrefsProvider = EventProvider(
        repository: repo,
        artistRelationsRepository: _FakeArtistRelationsRepository(),
        musicPreferenceRepository: _FakeMusicPreferenceRepository()
          ..preference = null,
        nowProvider: () => now,
      );
      await emptyPrefsProvider.loadEvents();
      expect(emptyPrefsProvider.errorMessage, isNull);
      expect(emptyPrefsProvider.upcomingEvents.length, 1);
      expect(emptyPrefsProvider.recommendedEvents, isEmpty);

      // 3. Personalization request failures
      final failingPersonalizationProvider = EventProvider(
        repository: repo,
        artistRelationsRepository: _FakeArtistRelationsRepository()
          ..errorToThrow = const ServerFailure('Network error'),
        musicPreferenceRepository: _FakeMusicPreferenceRepository()
          ..errorToThrow = const ServerFailure('Prefs unavailable'),
        nowProvider: () => now,
      );
      await failingPersonalizationProvider.loadEvents();
      expect(failingPersonalizationProvider.errorMessage, isNull);
      expect(failingPersonalizationProvider.upcomingEvents.length, 1);
      expect(failingPersonalizationProvider.followedArtistEvents, isEmpty);
      expect(failingPersonalizationProvider.recommendedEvents, isEmpty);
    });

    test('toggleBookmark persists via repository and rolls back on failure',
        () async {
      final repo = _FakeEventRepository();
      repo.seed(
        EventModel(
          eventId: 'pub_1',
          artistId: 'artist_1',
          eventName: 'Winter Live',
          artistName: 'Luna Rae',
          eventImage: 'assets/images/artists/lana_del_rey.jpg',
          eventDate: '10 Dec',
          eventTime: '7:00 PM',
          venue: 'Thamel, Kathmandu',
          location: 'Kathmandu',
          category: 'Concerts',
          description: 'Live show',
          ticketPrice: 1500,
          monthGroup: 'December',
          isDraft: false,
          eventDateTime: DateTime(2026, 12, 10, 19, 0),
        ),
      );

      final provider = EventProvider(
        repository: repo,
        nowProvider: () => DateTime(2026, 12, 1, 10, 0),
      );
      await provider.loadEvents();

      await provider.toggleBookmark('pub_1');
      expect(provider.events.first.isBookmarked, isTrue);

      repo.errorToThrow = const AuthFailure('Please log in to bookmark events.');
      await provider.toggleBookmark('pub_1');
      expect(provider.events.first.isBookmarked, isTrue);
      expect(provider.errorMessage, 'Please log in to bookmark events.');
    });
  });
}
