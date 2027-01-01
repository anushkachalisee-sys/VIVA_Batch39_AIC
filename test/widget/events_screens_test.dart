import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:viva/app/routes/app_routes.dart';
import 'package:viva/app/theme/app_theme.dart';
import 'package:viva/core/errors/failures.dart';
import 'package:viva/core/services/external_url_service.dart';
import 'package:viva/features/events/data/models/event_model.dart';
import 'package:viva/features/events/domain/repositories/event_repository.dart';
import 'package:viva/features/events/presentation/pages/event_detail_screen.dart';
import 'package:viva/features/events/presentation/pages/event_location_screen.dart';
import 'package:viva/features/events/presentation/pages/events_discover_screen.dart';
import 'package:viva/features/events/presentation/pages/upcoming_events_screen.dart';
import 'package:viva/features/events/presentation/providers/event_provider.dart';
import 'package:viva/features/music_discovery/domain/entities/artist_relations_entity.dart';
import 'package:viva/features/music_discovery/domain/repositories/artist_relations_repository.dart';
import 'package:viva/features/music_preferences/domain/entities/music_preference_entity.dart';
import 'package:viva/features/music_preferences/domain/repositories/music_preference_repository.dart';

class _WidgetFakeEventRepository implements EventRepository {
  Completer<List<EventModel>>? pendingLoad;
  Completer<EventModel?>? pendingGetById;
  List<EventModel> eventsToReturn = [];
  EventModel? eventByIdToReturn;
  Object? errorToThrow;

  @override
  Future<List<EventModel>> getPublishedEvents() async {
    if (pendingLoad != null) {
      return pendingLoad!.future;
    }
    if (errorToThrow != null) throw errorToThrow!;
    return List<EventModel>.from(eventsToReturn);
  }

  @override
  Future<EventModel> createEvent(EventModel event, {bool isDraft = false}) =>
      throw UnimplementedError();

  @override
  Future<EventModel> updateEvent(EventModel event) =>
      throw UnimplementedError();

  @override
  Future<EventModel> publishDraft(String eventId) =>
      throw UnimplementedError();

  @override
  Future<List<EventModel>> getEventsByArtist({
    String? artistId,
    bool includeDrafts = false,
  }) async =>
      const [];

  @override
  Future<EventModel?> getEventById(String eventId) async {
    if (pendingGetById != null) {
      return pendingGetById!.future;
    }
    if (errorToThrow != null) throw errorToThrow!;
    if (eventByIdToReturn != null && eventByIdToReturn!.eventId == eventId) {
      return eventByIdToReturn;
    }
    for (final e in eventsToReturn) {
      if (e.eventId == eventId) return e;
    }
    return null;
  }

  @override
  Future<bool> toggleBookmark(String eventId) async => true;

  @override
  Future<Set<String>> getBookmarkedEventIds() async => const {};
}

class _WidgetFakeArtistRelationsRepository
    implements ArtistRelationsRepository {
  Set<String> followedIds = {};

  @override
  Future<Set<String>> getFollowedArtistIds() async => Set.from(followedIds);

  @override
  Future<Set<String>> getFavouriteArtistIds() async => const {};

  @override
  Future<ArtistRelationsEntity> getUserArtistRelations() async =>
      ArtistRelationsEntity(
        followedArtistIds: followedIds,
        favouriteArtistIds: const {},
      );

  @override
  Future<void> followArtist(String artistId) async {}

  @override
  Future<void> unfollowArtist(String artistId) async {}

  @override
  Future<void> addFavouriteArtist(String artistId) async {}

  @override
  Future<void> removeFavouriteArtist(String artistId) async {}
}

class _WidgetFakeMusicPreferenceRepository
    implements MusicPreferenceRepository {
  List<String> genres = [];

  @override
  String? getCurrentUserId() => 'listener_1';

  @override
  Future<MusicPreference?> getMusicPreferencesByUserId(String userId) async =>
      MusicPreference(
        userId: userId,
        genres: genres,
        languages: const ['English'],
        artists: const [],
        moods: const [],
      );

  @override
  Future<void> saveMusicPreferences(MusicPreference preferences) async {}

  @override
  Future<void> updateMusicPreferences(MusicPreference preferences) async {}
}

Widget _wrapWithApp(
  Widget home, {
  EventProvider? provider,
  EventRepository? eventRepository,
  ExternalUrlService? urlService,
}) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider<EventProvider>.value(
        value: provider ?? EventProvider(),
      ),
      if (eventRepository != null)
        Provider<EventRepository>.value(value: eventRepository),
      if (urlService != null)
        Provider<ExternalUrlService>.value(value: urlService),
    ],
    child: MaterialApp(
      theme: AppTheme.darkTheme,
      routes: AppRoutes.routes,
      home: home,
    ),
  );
}

void main() {
  testWidgets('EventsDiscoverScreen renders all Figma sections without layout errors', (tester) async {
    await tester.pumpWidget(_wrapWithApp(const EventsDiscoverScreen()));
    await tester.pumpAndSettle();

    expect(find.text('LIVE MUSIC / KATHMANDU'), findsOneWidget);
    expect(find.text('Discover events'), findsOneWidget);
    expect(find.text('Luna Rae — Live in Kathmandu'), findsOneWidget);
    expect(find.text('Neon Valley Festival'), findsOneWidget);
    expect(find.text('The Wild Hours — Afterglow'), findsOneWidget);
    expect(find.text('Going to a show?'), findsOneWidget);
    expect(find.text('Find a buddy'), findsOneWidget);
  });

  testWidgets('EventsDiscoverScreen renders cleanly on compact 320px width', (tester) async {
    tester.view.physicalSize = const Size(320, 720);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_wrapWithApp(const EventsDiscoverScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Discover events'), findsOneWidget);
    expect(find.text('Find a buddy'), findsOneWidget);
  });

  testWidgets('EventsDiscoverScreen filters by category chip and search query', (tester) async {
    await tester.pumpWidget(_wrapWithApp(const EventsDiscoverScreen()));
    await tester.pumpAndSettle();

    // Tap Festivals chip -> Luna Rae (Concerts) hidden, Neon Valley Festival visible
    await tester.tap(find.text('Festivals'));
    await tester.pumpAndSettle();
    expect(find.text('Luna Rae — Live in Kathmandu'), findsNothing);
    expect(find.text('Neon Valley Festival'), findsOneWidget);

    // Tap Nearby chip -> all back
    await tester.tap(find.text('Nearby'));
    await tester.pumpAndSettle();
    expect(find.text('Luna Rae — Live in Kathmandu'), findsOneWidget);

    // Search for "Purple Haze" -> only The Wild Hours — Afterglow remains
    await tester.enterText(find.byType(TextField), 'Purple Haze');
    await tester.pumpAndSettle();
    expect(find.text('The Wild Hours — Afterglow'), findsOneWidget);
    expect(find.text('Neon Valley Festival'), findsNothing);
  });

  testWidgets('Navigates from Discover to Upcoming and filters/sorts/bookmarks', (tester) async {
    await tester.pumpWidget(_wrapWithApp(const EventsDiscoverScreen()));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('See all'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('See all'));
    await tester.pumpAndSettle();

    expect(find.text('EVENTS / KATHMANDU'), findsOneWidget);
    expect(find.text('Upcoming events'), findsOneWidget);
    expect(find.text('3 upcoming events'), findsOneWidget);
    expect(find.text('October'), findsOneWidget);
    expect(find.text('November'), findsOneWidget);

    // Change Date filter to 'This week' -> 2 events in October
    await tester.tap(find.text('Any date'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('This week').last);
    await tester.pumpAndSettle();
    expect(find.text('2 upcoming events'), findsOneWidget);
    expect(find.text('November'), findsNothing);

    // Change Sort to 'Latest first' -> Neon Valley Festival (24 Oct) comes before Luna Rae (18 Oct)
    await tester.tap(find.text('Soonest first'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Latest first').last);
    await tester.pumpAndSettle();
    final neonY = tester.getTopLeft(find.text('Neon Valley Festival')).dy;
    final lunaY = tester.getTopLeft(find.text('Luna Rae — Live in Kathmandu')).dy;
    expect(neonY, lessThan(lunaY));
  });

  testWidgets('EventDetailScreen renders supplied EventModel, toggles bookmark, and launches external ticket link', (tester) async {
    final launchedUris = <Uri>[];
    final urlService = UrlLauncherExternalUrlService(
      canLaunchUrlFn: (_) async => true,
      launchUrlFn: (uri, {mode = LaunchMode.platformDefault}) async {
        launchedUris.add(uri);
        return true;
      },
    );
    final provider = EventProvider();
    final eventWithUrl = provider.featuredEvent!.copyWith(
      ticketUrl: 'https://tickets.example.com/luna-rae',
    );
    provider.upsertPublishedEvent(eventWithUrl);

    await tester.pumpWidget(
      _wrapWithApp(
        EventDetailScreen(event: eventWithUrl),
        provider: provider,
        urlService: urlService,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Event Details'), findsOneWidget);
    expect(find.text('LIVE CONCERT'), findsOneWidget);
    expect(find.text('Luna Rae — Live in Kathmandu'), findsOneWidget);
    expect(find.text('NPR 2,500'), findsWidgets);
    expect(find.text('Get Tickets'), findsOneWidget);

    // Toggle bookmark from app bar and wait for SnackBar to dismiss
    await tester.tap(find.byIcon(Icons.bookmark_border));
    await tester.pumpAndSettle();
    expect(provider.featuredEvent!.isBookmarked, isTrue);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    // Launch external ticket link via Get Tickets button
    await tester.ensureVisible(find.text('Get Tickets').last);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ElevatedButton, 'Get Tickets'));
    await tester.pumpAndSettle();

    expect(launchedUris.length, 1);
    expect(
      launchedUris.first.toString(),
      'https://tickets.example.com/luna-rae',
    );
  });

  testWidgets('EventLocationScreen renders venue details, map preview, and Open in Maps controls', (tester) async {
    final provider = EventProvider();
    final event = provider.featuredEvent!;
    await tester.pumpWidget(
      _wrapWithApp(EventLocationScreen(event: event), provider: provider),
    );
    await tester.pumpAndSettle();

    expect(find.text('Venue & Location'), findsWidgets);
    expect(find.text('Venue Map Preview'), findsOneWidget);
    expect(find.text('Open in Google Maps'), findsOneWidget);
    expect(find.text('Location Information'), findsOneWidget);
    expect(find.text('Directions & Access'), findsOneWidget);
    expect(find.text(event.venue), findsWidgets);

    // Zoom controls test
    await tester.tap(find.byTooltip('Zoom In'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Zoom Out'));
    await tester.pumpAndSettle();
  });

  testWidgets('EventsDiscoverScreen renders For You and Following Artists sections and handles compact width',
      (tester) async {
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final now = DateTime(2027, 4, 1, 10, 0);
    final repo = _WidgetFakeEventRepository()
      ..eventsToReturn = [
        EventModel(
          eventId: 'evt_followed',
          artistId: 'artist_1',
          eventName: 'Barsha Live in Patan',
          artistName: 'Barsha Tamang',
          eventImage: 'assets/images/artists/lana_del_rey.jpg',
          eventDate: '12 Apr',
          eventTime: '7:00 PM',
          venue: 'Patan, Lalitpur',
          location: 'Lalitpur',
          category: 'Concerts',
          genres: const ['Indie'],
          description: 'Followed & genre matched',
          ticketPrice: 1500,
          isFeatured: true,
          monthGroup: 'April',
          eventDateTime: DateTime(2027, 4, 12, 19, 0),
        ),
        EventModel(
          eventId: 'evt_general',
          artistId: 'artist_2',
          eventName: 'Kathmandu Acoustic Night',
          artistName: 'Sajjan Raj Vaidya',
          eventImage: 'assets/images/artists/sza.jpg',
          eventDate: '18 Apr',
          eventTime: '6:30 PM',
          venue: 'Thamel, Kathmandu',
          location: 'Kathmandu',
          category: 'Live music',
          genres: const ['Folk'],
          description: 'General upcoming event',
          ticketPrice: 1200,
          isFeatured: false,
          monthGroup: 'April',
          eventDateTime: DateTime(2027, 4, 18, 18, 30),
        ),
      ];
    final relationsRepo = _WidgetFakeArtistRelationsRepository()
      ..followedIds = {'artist_1'};
    final prefsRepo = _WidgetFakeMusicPreferenceRepository()
      ..genres = ['Indie'];

    final provider = EventProvider(
      repository: repo,
      artistRelationsRepository: relationsRepo,
      musicPreferenceRepository: prefsRepo,
      nowProvider: () => now,
    );

    await tester.pumpWidget(
      _wrapWithApp(const EventsDiscoverScreen(), provider: provider),
    );
    await tester.pumpAndSettle();

    expect(find.text('For You'), findsOneWidget);
    expect(find.text('Following Artists'), findsOneWidget);
    expect(find.text('Barsha Live in Patan'), findsWidgets);
    expect(find.text('Kathmandu Acoustic Night'), findsOneWidget);
  });

  testWidgets('EventsDiscoverScreen hides For You and Following Artists when personalization is empty',
      (tester) async {
    final now = DateTime(2027, 4, 1, 10, 0);
    final repo = _WidgetFakeEventRepository()
      ..eventsToReturn = [
        EventModel(
          eventId: 'evt_general',
          artistId: 'artist_2',
          eventName: 'Kathmandu Acoustic Night',
          artistName: 'Sajjan Raj Vaidya',
          eventImage: 'assets/images/artists/sza.jpg',
          eventDate: '18 Apr',
          eventTime: '6:30 PM',
          venue: 'Thamel, Kathmandu',
          location: 'Kathmandu',
          category: 'Live music',
          genres: const ['Folk'],
          description: 'General upcoming event',
          ticketPrice: 1200,
          isFeatured: true,
          monthGroup: 'April',
          eventDateTime: DateTime(2027, 4, 18, 18, 30),
        ),
      ];

    final provider = EventProvider(
      repository: repo,
      artistRelationsRepository: _WidgetFakeArtistRelationsRepository(),
      musicPreferenceRepository: _WidgetFakeMusicPreferenceRepository(),
      nowProvider: () => now,
    );

    await tester.pumpWidget(
      _wrapWithApp(const EventsDiscoverScreen(), provider: provider),
    );
    await tester.pumpAndSettle();

    expect(find.text('For You'), findsNothing);
    expect(find.text('Following Artists'), findsNothing);
    expect(find.text('Kathmandu Acoustic Night'), findsOneWidget);
  });

  testWidgets('EventsDiscoverScreen shows loading state without false empty state and handles error retry',
      (tester) async {
    final completer = Completer<List<EventModel>>();
    final repo = _WidgetFakeEventRepository()..pendingLoad = completer;
    final provider = EventProvider(
      repository: repo,
      nowProvider: () => DateTime(2027, 4, 1, 10, 0),
    );

    await tester.pumpWidget(
      _wrapWithApp(const EventsDiscoverScreen(), provider: provider),
    );
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Loading events...'), findsOneWidget);
    expect(find.text('No events match your search or category.'), findsNothing);

    // Complete with error -> error state + Retry
    repo.pendingLoad = null;
    repo.errorToThrow = const ServerFailure('Unable to reach events server.');
    completer.completeError(const ServerFailure('Unable to reach events server.'));
    await tester.pumpAndSettle();

    expect(find.text('Unable to reach events server.'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);

    // Retry succeeds
    repo.errorToThrow = null;
    repo.eventsToReturn = [
      EventModel(
        eventId: 'evt_recovered',
        artistId: 'artist_1',
        eventName: 'Recovered Show',
        artistName: 'Barsha Tamang',
        eventImage: 'assets/images/artists/lana_del_rey.jpg',
        eventDate: '12 Apr',
        eventTime: '7:00 PM',
        venue: 'Thamel, Kathmandu',
        location: 'Kathmandu',
        category: 'Concerts',
        description: 'Recovered',
        ticketPrice: 1500,
        isFeatured: true,
        monthGroup: 'April',
        eventDateTime: DateTime(2027, 4, 12, 19, 0),
      ),
    ];

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('Recovered Show'), findsOneWidget);
    expect(find.text('Retry'), findsNothing);
  });

  testWidgets('UpcomingEventsScreen shows loading state and error retry',
      (tester) async {
    final completer = Completer<List<EventModel>>();
    final repo = _WidgetFakeEventRepository()..pendingLoad = completer;
    final provider = EventProvider(
      repository: repo,
      nowProvider: () => DateTime(2027, 4, 1, 10, 0),
    );

    await tester.pumpWidget(
      _wrapWithApp(const UpcomingEventsScreen(), provider: provider),
    );
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Loading upcoming events...'), findsOneWidget);
    expect(find.text('No upcoming events match your filter criteria.'), findsNothing);

    repo.pendingLoad = null;
    repo.errorToThrow = const ServerFailure('Network error loading upcoming.');
    completer.completeError(const ServerFailure('Network error loading upcoming.'));
    await tester.pumpAndSettle();

    expect(find.text('Network error loading upcoming.'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);

    repo.errorToThrow = null;
    repo.eventsToReturn = [
      EventModel(
        eventId: 'evt_up',
        artistId: 'artist_1',
        eventName: 'Kathmandu Live Night',
        artistName: 'Barsha Tamang',
        eventImage: 'assets/images/artists/lana_del_rey.jpg',
        eventDate: '14 Apr',
        eventTime: '7:00 PM',
        venue: 'Thamel, Kathmandu',
        location: 'Kathmandu',
        category: 'Concerts',
        description: 'Live show',
        ticketPrice: 1500,
        monthGroup: 'April',
        eventDateTime: DateTime(2027, 4, 14, 19, 0),
      ),
    ];

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('Kathmandu Live Night'), findsOneWidget);
    expect(find.text('1 upcoming event'), findsOneWidget);
  });

  testWidgets('EventDetailScreen loads by eventId via AppRoutes with loading, error/retry, and success states', (tester) async {
    final repo = _WidgetFakeEventRepository();
    final completer = Completer<EventModel?>();
    repo.pendingGetById = completer;

    final loadedEvent = EventModel(
      eventId: 'evt_remote_1',
      artistId: 'artist_1',
      eventName: 'Patan Acoustic Sessions',
      artistName: 'Sajjan Raj Vaidya',
      eventImage: 'assets/images/artists/lana_del_rey.jpg',
      eventDate: '22 Nov',
      eventTime: '6:00 PM',
      venue: 'Patan Museum Courtyard',
      location: 'Lalitpur',
      category: 'Live music',
      description: 'An intimate evening in Patan.',
      ticketPrice: 1500,
      ticketUrl: 'https://tickets.example.com/patan',
      monthGroup: 'November',
    );

    await tester.pumpWidget(
      _wrapWithApp(
        Builder(
          builder: (context) => Center(
            child: ElevatedButton(
              onPressed: () {
                Navigator.pushNamed(
                  context,
                  AppRoutes.eventDetail,
                  arguments: 'evt_remote_1',
                );
              },
              child: const Text('Open Event'),
            ),
          ),
        ),
        eventRepository: repo,
      ),
    );

    await tester.tap(find.text('Open Event'));
    await tester.pump();
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Loading event details...'), findsOneWidget);

    repo.pendingGetById = null;
    repo.errorToThrow = const ServerFailure('Failed to fetch event.');
    completer.completeError(const ServerFailure('Failed to fetch event.'));
    await tester.pumpAndSettle();

    expect(find.text('Failed to fetch event.'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);

    repo.errorToThrow = null;
    repo.eventByIdToReturn = loadedEvent;

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('Patan Acoustic Sessions'), findsOneWidget);
    expect(find.text('Artist: Sajjan Raj Vaidya'), findsOneWidget);
    expect(find.text('NPR 1,500'), findsWidgets);
  });

  testWidgets('EventDetailScreen shows not-found state when eventId is missing or returns null', (tester) async {
    final repo = _WidgetFakeEventRepository();

    await tester.pumpWidget(
      _wrapWithApp(
        Builder(
          builder: (context) => Center(
            child: ElevatedButton(
              onPressed: () {
                Navigator.pushNamed(context, AppRoutes.eventDetail);
              },
              child: const Text('Open Missing'),
            ),
          ),
        ),
        eventRepository: repo,
      ),
    );

    await tester.tap(find.text('Open Missing'));
    await tester.pumpAndSettle();

    expect(find.text('Event not found'), findsOneWidget);
    expect(find.text('Go Back'), findsOneWidget);
  });

  testWidgets('EventDetailScreen handles missing/placeholder ticket URL without showing fake URL', (tester) async {
    var launchCalled = false;
    final urlService = UrlLauncherExternalUrlService(
      canLaunchUrlFn: (_) async => true,
      launchUrlFn: (_, {mode = LaunchMode.platformDefault}) async {
        launchCalled = true;
        return true;
      },
    );

    final event = EventModel(
      eventId: 'evt_no_url',
      eventName: 'No Link Show',
      artistName: 'Artist',
      eventImage: 'assets/images/artists/lana_del_rey.jpg',
      eventDate: '10 Dec',
      eventTime: '7:00 PM',
      venue: 'Kathmandu',
      location: 'Kathmandu',
      category: 'Concerts',
      description: 'Show without ticket link.',
      ticketPrice: 1000,
      ticketUrl: EventModel.legacyPlaceholderTicketUrl,
      monthGroup: 'December',
    );

    await tester.pumpWidget(
      _wrapWithApp(
        EventDetailScreen(event: event),
        urlService: urlService,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(EventModel.legacyPlaceholderTicketUrl), findsNothing);
    expect(find.text('Unavailable'), findsOneWidget);

    await tester.tap(find.widgetWithText(ElevatedButton, 'Get Tickets'));
    await tester.pumpAndSettle();

    expect(launchCalled, isFalse);
    expect(
      find.text('Official ticket link is not available for this event.'),
      findsOneWidget,
    );
  });

  testWidgets('EventDetailScreen disables ticket actions for cancelled and sold-out events', (tester) async {
    var launchCalled = false;
    final urlService = UrlLauncherExternalUrlService(
      canLaunchUrlFn: (_) async => true,
      launchUrlFn: (_, {mode = LaunchMode.platformDefault}) async {
        launchCalled = true;
        return true;
      },
    );

    final cancelledEvent = EventModel(
      eventId: 'evt_cancelled',
      eventName: 'Cancelled Show',
      artistName: 'Artist',
      eventImage: 'assets/images/artists/lana_del_rey.jpg',
      eventDate: '10 Dec',
      eventTime: '7:00 PM',
      venue: 'Kathmandu',
      location: 'Kathmandu',
      category: 'Concerts',
      description: 'Cancelled.',
      ticketPrice: 1000,
      ticketUrl: 'https://tickets.example.com/cancelled',
      status: EventModel.statusCancelled,
      monthGroup: 'December',
    );

    await tester.pumpWidget(
      _wrapWithApp(
        EventDetailScreen(event: cancelledEvent),
        urlService: urlService,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Event Cancelled'), findsOneWidget);
    expect(find.text('Get Tickets'), findsNothing);
    expect(find.text('Unavailable (Cancelled)'), findsOneWidget);
    expect(
      tester.widget<ElevatedButton>(find.byType(ElevatedButton).last).onPressed,
      isNull,
    );

    final soldOutEvent = cancelledEvent.copyWith(
      eventId: 'evt_sold_out',
      eventName: 'Sold Out Show',
      status: EventModel.statusPublished,
      availabilityStatus: 'Sold Out',
    );

    await tester.pumpWidget(
      _wrapWithApp(
        EventDetailScreen(event: soldOutEvent),
        urlService: urlService,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Sold Out'), findsWidgets);
    expect(find.text('Get Tickets'), findsNothing);
    expect(
      tester.widget<ElevatedButton>(find.byType(ElevatedButton).last).onPressed,
      isNull,
    );
    expect(launchCalled, isFalse);
  });

  testWidgets('EventDetailScreen renders Free label for free events and handles compact 320px width', (tester) async {
    tester.view.physicalSize = const Size(320, 720);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final freeEvent = EventModel(
      eventId: 'evt_free',
      eventName: 'Free Community Jam Night in Patan',
      artistName: 'Local Collective',
      eventImage: 'assets/images/artists/lana_del_rey.jpg',
      eventDate: '15 Dec',
      eventTime: '5:00 PM',
      venue: 'Patan Durbar Square',
      location: 'Lalitpur',
      category: 'Live music',
      description: 'Open community music night.',
      ticketPrice: 0,
      ticketUrl: 'https://tickets.example.com/free-jam',
      monthGroup: 'December',
    );

    await tester.pumpWidget(_wrapWithApp(EventDetailScreen(event: freeEvent)));
    await tester.pumpAndSettle();

    expect(find.text('Free'), findsWidgets);
    expect(find.text('NPR 0'), findsNothing);
    expect(find.text('Get Tickets'), findsOneWidget);
  });

  testWidgets('EventDetailScreen View URL dialog opens and Open Link invokes external URL service', (tester) async {
    final launchedUris = <Uri>[];
    final urlService = UrlLauncherExternalUrlService(
      canLaunchUrlFn: (_) async => true,
      launchUrlFn: (uri, {mode = LaunchMode.platformDefault}) async {
        launchedUris.add(uri);
        return true;
      },
    );

    final event = EventModel(
      eventId: 'evt_dialog',
      eventName: 'Dialog URL Test',
      artistName: 'Luna Rae',
      eventImage: 'assets/images/artists/lana_del_rey.jpg',
      eventDate: '18 Oct',
      eventTime: '7:00 PM',
      venue: 'Hyatt Regency',
      location: 'Kathmandu',
      category: 'Concerts',
      description: 'Test',
      ticketPrice: 2000,
      ticketUrl: 'https://tickets.example.com/dialog-open',
      monthGroup: 'October',
    );

    await tester.pumpWidget(
      _wrapWithApp(EventDetailScreen(event: event), urlService: urlService),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('View URL'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('View URL'));
    await tester.pumpAndSettle();

    expect(find.text('Official Ticket Link'), findsWidgets);
    expect(find.text('https://tickets.example.com/dialog-open'), findsOneWidget);
    expect(find.text('Open Link'), findsOneWidget);

    await tester.tap(find.text('Open Link'));
    await tester.pumpAndSettle();

    expect(launchedUris.length, 1);
    expect(launchedUris.first.toString(), 'https://tickets.example.com/dialog-open');
  });

  testWidgets('EventDetailScreen displays feedback when valid ticket URL fails to launch', (tester) async {
    final urlService = UrlLauncherExternalUrlService(
      canLaunchUrlFn: (_) async => false,
      launchUrlFn: (_, {mode = LaunchMode.platformDefault}) async => false,
    );

    final event = EventModel(
      eventId: 'evt_launch_fail',
      eventName: 'Launch Fail Show',
      artistName: 'Luna Rae',
      eventImage: 'assets/images/artists/lana_del_rey.jpg',
      eventDate: '18 Oct',
      eventTime: '7:00 PM',
      venue: 'Hyatt Regency',
      location: 'Kathmandu',
      category: 'Concerts',
      description: 'Test',
      ticketPrice: 2000,
      ticketUrl: 'https://tickets.example.com/cannot-launch',
      monthGroup: 'October',
    );

    await tester.pumpWidget(
      _wrapWithApp(EventDetailScreen(event: event), urlService: urlService),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(ElevatedButton, 'Get Tickets'));
    await tester.pumpAndSettle();

    expect(
      find.text('No application is available to open this link.'),
      findsOneWidget,
    );
  });

  testWidgets('Discovery and Upcoming event cards navigate to EventDetailScreen', (tester) async {
    final provider = EventProvider();

    await tester.pumpWidget(_wrapWithApp(const EventsDiscoverScreen(), provider: provider));
    await tester.pumpAndSettle();

    // Tap featured event card in Discover
    await tester.tap(find.text('View event'));
    await tester.pumpAndSettle();

    expect(find.byType(EventDetailScreen), findsOneWidget);
    expect(find.text('Luna Rae — Live in Kathmandu'), findsOneWidget);

    // Pop back to Discover, then open Upcoming and tap an upcoming event card
    await tester.tap(find.byIcon(Icons.arrow_back).first);
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('See all'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('See all'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Neon Valley Festival'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Neon Valley Festival'));
    await tester.pumpAndSettle();

    expect(find.byType(EventDetailScreen), findsOneWidget);
    expect(find.text('Neon Valley Festival'), findsOneWidget);
  });

  testWidgets('AppRoutes.eventDetail accepts EventModel and handles unknown eventId safely', (tester) async {
    final repo = _WidgetFakeEventRepository();
    final directEvent = EventModel(
      eventId: 'evt_route_model',
      eventName: 'Route Model Event',
      artistName: 'Artist',
      eventImage: 'assets/images/artists/lana_del_rey.jpg',
      eventDate: '20 Nov',
      eventTime: '8:00 PM',
      venue: 'Thamel',
      location: 'Kathmandu',
      category: 'Concerts',
      description: 'Direct route model.',
      ticketPrice: 1500,
      monthGroup: 'November',
    );

    await tester.pumpWidget(
      _wrapWithApp(
        Builder(
          builder: (context) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ElevatedButton(
                onPressed: () => Navigator.pushNamed(
                  context,
                  AppRoutes.eventDetail,
                  arguments: directEvent,
                ),
                child: const Text('Push Model'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pushNamed(
                  context,
                  AppRoutes.eventDetail,
                  arguments: 'unknown_event_id',
                ),
                child: const Text('Push Unknown ID'),
              ),
            ],
          ),
        ),
        eventRepository: repo,
      ),
    );

    await tester.tap(find.text('Push Model'));
    await tester.pumpAndSettle();
    expect(find.text('Route Model Event'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Push Unknown ID'));
    await tester.pumpAndSettle();
    expect(find.text('Event not found'), findsOneWidget);
  });

  testWidgets('EventDetailScreen reloads on didUpdateWidget when event or eventId changes', (tester) async {
    final repo = _WidgetFakeEventRepository();
    final eventA = EventModel(
      eventId: 'evt_a',
      eventName: 'Event Alpha',
      artistName: 'Artist A',
      eventImage: 'assets/images/artists/lana_del_rey.jpg',
      eventDate: '10 Oct',
      eventTime: '7:00 PM',
      venue: 'Venue A',
      location: 'Kathmandu',
      category: 'Concerts',
      description: 'First',
      ticketPrice: 1000,
      monthGroup: 'October',
    );
    final eventB = eventA.copyWith(eventId: 'evt_b', eventName: 'Event Beta');
    repo.eventsToReturn = [eventA, eventB];

    // 1. Update via EventModel prop change
    await tester.pumpWidget(
      _wrapWithApp(EventDetailScreen(event: eventA), eventRepository: repo),
    );
    await tester.pumpAndSettle();
    expect(find.text('Event Alpha'), findsOneWidget);

    await tester.pumpWidget(
      _wrapWithApp(EventDetailScreen(event: eventB), eventRepository: repo),
    );
    await tester.pumpAndSettle();
    expect(find.text('Event Beta'), findsOneWidget);

    // 2. Update via eventId prop change
    await tester.pumpWidget(
      _wrapWithApp(const EventDetailScreen(eventId: 'evt_a'), eventRepository: repo),
    );
    await tester.pumpAndSettle();
    expect(find.text('Event Alpha'), findsOneWidget);

    await tester.pumpWidget(
      _wrapWithApp(const EventDetailScreen(eventId: 'evt_b'), eventRepository: repo),
    );
    await tester.pumpAndSettle();
    expect(find.text('Event Beta'), findsOneWidget);
  });

  testWidgets('EventDetailScreen renders long event title and long venue/address at 320px width without overflow', (tester) async {
    tester.view.physicalSize = const Size(320, 720);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final longEvent = EventModel(
      eventId: 'evt_long',
      eventName: 'Kathmandu International Indie & Electronic Music Festival Finale Night',
      artistName: 'The Himalayan Synth Collective',
      eventImage: 'assets/images/artists/lana_del_rey.jpg',
      eventDate: '29 Dec',
      eventTime: '6:30 PM',
      venue: 'Dasharath Rangasala National Stadium Main Arena, Tripureshwor',
      address: 'Tripureshwor Marg, Ward 11, Kathmandu Metropolitan City, Nepal',
      location: 'Kathmandu',
      category: 'Festivals',
      description: 'Long title and venue layout check.',
      ticketPrice: 3500,
      ticketUrl: 'https://tickets.example.com/long-show',
      monthGroup: 'December',
    );

    await tester.pumpWidget(_wrapWithApp(EventDetailScreen(event: longEvent)));
    await tester.pumpAndSettle();

    expect(find.text(longEvent.eventName), findsOneWidget);
    expect(find.text(longEvent.venue), findsOneWidget);
    expect(find.text(longEvent.address), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
