import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:viva/core/di/dependency_injection.dart';
import 'package:viva/core/errors/failures.dart';
import 'package:viva/core/services/external_url_service.dart';
import 'package:viva/features/events/data/models/event_model.dart';
import 'package:viva/features/events/domain/repositories/event_repository.dart';
import 'package:viva/features/events/presentation/providers/event_provider.dart';
import 'package:viva/features/events/presentation/viewmodels/event_details_viewmodel.dart';

class _FakeEventRepository implements EventRepository {
  final Map<String, EventModel> _store = {};
  final Set<String> _bookmarks = {};
  int getEventByIdCalls = 0;
  int toggleBookmarkCalls = 0;
  Object? errorToThrow;
  Completer<EventModel?>? pendingGetById;

  Future<EventModel?> Function(String eventId)? customGetById;

  void seed(EventModel event) {
    _store[event.eventId] = event;
  }

  @override
  Future<EventModel?> getEventById(String eventId) async {
    getEventByIdCalls += 1;
    if (customGetById != null) {
      return customGetById!(eventId);
    }
    if (pendingGetById != null) {
      return pendingGetById!.future;
    }
    if (errorToThrow != null) throw errorToThrow!;
    final evt = _store[eventId];
    if (evt == null) return null;
    return evt.copyWith(isBookmarked: _bookmarks.contains(eventId));
  }

  @override
  Future<List<EventModel>> getPublishedEvents() async {
    if (errorToThrow != null) throw errorToThrow!;
    return _store.values
        .map((e) => e.copyWith(isBookmarked: _bookmarks.contains(e.eventId)))
        .toList();
  }

  @override
  Future<bool> toggleBookmark(String eventId) async {
    toggleBookmarkCalls += 1;
    if (errorToThrow != null) throw errorToThrow!;
    if (_bookmarks.contains(eventId)) {
      _bookmarks.remove(eventId);
      return false;
    }
    _bookmarks.add(eventId);
    return true;
  }

  @override
  Future<Set<String>> getBookmarkedEventIds() async => Set.from(_bookmarks);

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
}

EventModel _makeEvent({
  String eventId = 'evt_1',
  String eventName = 'Luna Rae Live',
  String ticketUrl = 'https://tickets.example.com/luna-rae',
  bool isBookmarked = false,
  String availabilityStatus = 'Tickets Available',
}) {
  return EventModel(
    eventId: eventId,
    artistId: 'artist_1',
    eventName: eventName,
    artistName: 'Luna Rae',
    eventImage: '',
    eventDate: '18 Oct',
    eventTime: '7:00 PM',
    venue: 'Hyatt Regency, Kathmandu',
    location: 'Kathmandu',
    category: 'Concerts',
    description: 'Live concert in Kathmandu.',
    ticketPrice: 2500,
    ticketUrl: ticketUrl,
    isBookmarked: isBookmarked,
    availabilityStatus: availabilityStatus,
    monthGroup: 'October',
    eventDateTime: DateTime(2026, 10, 18, 19, 0),
  );
}

void main() {
  group('EventDetailsViewModel', () {
    late _FakeEventRepository repository;
    late bool canLaunchResult;
    late bool launchResult;
    late Object? launchError;
    late List<Uri> launchedUris;
    late ExternalUrlService urlService;

    setUp(() {
      repository = _FakeEventRepository();
      canLaunchResult = true;
      launchResult = true;
      launchError = null;
      launchedUris = [];
      urlService = UrlLauncherExternalUrlService(
        canLaunchUrlFn: (_) async {
          if (launchError != null) throw launchError!;
          return canLaunchResult;
        },
        launchUrlFn: (uri, {mode = LaunchMode.platformDefault}) async {
          if (launchError != null) throw launchError!;
          launchedUris.add(uri);
          return launchResult;
        },
      );
    });

    test('starts in initial state', () {
      final vm = EventDetailsViewModel(
        eventRepository: repository,
        externalUrlService: urlService,
      );

      expect(vm.status, EventDetailsStatus.initial);
      expect(vm.isLoading, isFalse);
      expect(vm.isSuccess, isFalse);
      expect(vm.isEmpty, isFalse);
      expect(vm.hasError, isFalse);
      expect(vm.hasEvent, isFalse);
      expect(vm.event, isNull);
      expect(vm.hasValidTicketUrl, isFalse);
      expect(vm.isBookmarked, isFalse);
      vm.dispose();
    });

    test('loads event by ID successfully', () async {
      final seeded = _makeEvent(eventId: 'evt_42', eventName: 'Kathmandu Jazz');
      repository.seed(seeded);

      final vm = EventDetailsViewModel(
        eventRepository: repository,
        externalUrlService: urlService,
      );

      final loaded = await vm.loadEvent(eventId: 'evt_42');

      expect(repository.getEventByIdCalls, 1);
      expect(loaded, isNotNull);
      expect(vm.status, EventDetailsStatus.success);
      expect(vm.isSuccess, isTrue);
      expect(vm.hasEvent, isTrue);
      expect(vm.event?.eventName, 'Kathmandu Jazz');
      expect(vm.activeEventId, 'evt_42');
      expect(vm.errorMessage, isNull);
      vm.dispose();
    });

    test('uses supplied EventModel without fetching from Firestore', () async {
      final supplied = _makeEvent(eventId: 'evt_local', eventName: 'Local Show');
      final vm = EventDetailsViewModel(
        eventRepository: repository,
        externalUrlService: urlService,
      );

      final loaded = await vm.loadEvent(initialEvent: supplied);

      expect(repository.getEventByIdCalls, 0);
      expect(loaded, same(supplied));
      expect(vm.status, EventDetailsStatus.success);
      expect(vm.event?.eventName, 'Local Show');
      vm.dispose();
    });

    test('sets empty state when event is not found', () async {
      final vm = EventDetailsViewModel(
        eventRepository: repository,
        externalUrlService: urlService,
      );

      final loaded = await vm.loadEvent(eventId: 'missing_evt');

      expect(loaded, isNull);
      expect(vm.status, EventDetailsStatus.empty);
      expect(vm.isEmpty, isTrue);
      expect(vm.hasEvent, isFalse);
      expect(vm.errorMessage, isNull);
      vm.dispose();
    });

    test('sets error state with mapped message on repository failure',
        () async {
      repository.errorToThrow =
          const ServerFailure('Network down', code: 'unavailable');

      final vm = EventDetailsViewModel(
        eventRepository: repository,
        externalUrlService: urlService,
      );

      final loaded = await vm.loadEvent(eventId: 'evt_1');

      expect(loaded, isNull);
      expect(vm.status, EventDetailsStatus.error);
      expect(vm.hasError, isTrue);
      expect(vm.errorMessage, isNotNull);
      expect(vm.errorMessage, isNotEmpty);
      vm.dispose();
    });

    test('ignores stale async response when newer request completes first',
        () async {
      final slowCompleter = Completer<EventModel?>();
      final fastCompleter = Completer<EventModel?>();
      var callIndex = 0;

      repository.customGetById = (id) {
        callIndex += 1;
        return callIndex == 1 ? slowCompleter.future : fastCompleter.future;
      };

      final vm = EventDetailsViewModel(
        eventRepository: repository,
        externalUrlService: urlService,
      );

      final slowFuture = vm.loadEvent(eventId: 'evt_slow');
      final fastFuture = vm.loadEvent(eventId: 'evt_fast');

      fastCompleter.complete(_makeEvent(eventId: 'evt_fast', eventName: 'Fast'));
      await fastFuture;

      expect(vm.event?.eventId, 'evt_fast');
      expect(vm.status, EventDetailsStatus.success);

      slowCompleter.complete(_makeEvent(eventId: 'evt_slow', eventName: 'Slow'));
      final slowResult = await slowFuture;

      expect(slowResult, isNull);
      expect(vm.event?.eventId, 'evt_fast');
      expect(vm.event?.eventName, 'Fast');
      vm.dispose();
    });

    test('does not notify or throw when disposed during async load', () async {
      final completer = Completer<EventModel?>();
      repository.pendingGetById = completer;

      final vm = EventDetailsViewModel(
        eventRepository: repository,
        externalUrlService: urlService,
      );

      var notificationsAfterDispose = 0;
      var disposed = false;
      vm.addListener(() {
        if (disposed) notificationsAfterDispose += 1;
      });

      final future = vm.loadEvent(eventId: 'evt_1');
      disposed = true;
      vm.dispose();

      completer.complete(_makeEvent(eventId: 'evt_1'));
      final result = await future;

      expect(result, isNull);
      expect(notificationsAfterDispose, 0);
    });

    test('validates and launches valid ticket URL', () async {
      final vm = EventDetailsViewModel(
        eventRepository: repository,
        externalUrlService: urlService,
      );

      await vm.loadEvent(
        initialEvent: _makeEvent(
          ticketUrl: 'https://tickets.example.com/luna-rae',
        ),
      );

      expect(vm.hasValidTicketUrl, isTrue);

      final result = await vm.openTicketUrl();

      expect(result.isSuccess, isTrue);
      expect(launchedUris.length, 1);
      expect(
        launchedUris.first.toString(),
        'https://tickets.example.com/luna-rae',
      );
      expect(vm.ticketLaunchError, isNull);
      expect(vm.isLaunchingTicketUrl, isFalse);
      vm.dispose();
    });

    test('rejects missing and legacy placeholder ticket URLs without launching',
        () async {
      final vm = EventDetailsViewModel(
        eventRepository: repository,
        externalUrlService: urlService,
      );

      await vm.loadEvent(initialEvent: _makeEvent(ticketUrl: ''));
      expect(vm.hasValidTicketUrl, isFalse);
      final missingResult = await vm.openTicketUrl();
      expect(missingResult.isSuccess, isFalse);
      expect(missingResult.failureReason, ExternalUrlFailureReason.empty);
      expect(launchedUris, isEmpty);

      await vm.loadEvent(
        initialEvent: _makeEvent(
          ticketUrl: EventModel.legacyPlaceholderTicketUrl,
        ),
      );
      expect(vm.hasValidTicketUrl, isFalse);
      final placeholderResult = await vm.openTicketUrl();
      expect(placeholderResult.isSuccess, isFalse);
      expect(
        placeholderResult.failureReason,
        ExternalUrlFailureReason.placeholder,
      );
      expect(vm.ticketLaunchError, isNotNull);
      expect(launchedUris, isEmpty);
      vm.dispose();
    });

    test('exposes failure feedback when external URL launch fails', () async {
      canLaunchResult = false;
      final vm = EventDetailsViewModel(
        eventRepository: repository,
        externalUrlService: urlService,
      );

      await vm.loadEvent(
        initialEvent: _makeEvent(
          ticketUrl: 'https://tickets.example.com/luna-rae',
        ),
      );

      final result = await vm.openTicketUrl();

      expect(result.isSuccess, isFalse);
      expect(result.failureReason, ExternalUrlFailureReason.cannotLaunch);
      expect(vm.ticketLaunchError, isNotNull);
      expect(vm.isLaunchingTicketUrl, isFalse);
      vm.dispose();
    });

    test('synchronizes bookmark state with EventProvider as source of truth',
        () async {
      final event = _makeEvent(eventId: 'evt_sync', isBookmarked: false);
      repository.seed(event);

      final eventProvider = EventProvider(
        repository: repository,
        nowProvider: () => DateTime(2026, 10, 1),
      );
      await eventProvider.loadEvents();

      final vm = EventDetailsViewModel(
        eventRepository: repository,
        externalUrlService: urlService,
        eventProvider: eventProvider,
      );
      await vm.loadEvent(initialEvent: eventProvider.events.first);

      expect(vm.isBookmarked, isFalse);

      final nextState = await vm.toggleBookmark();
      expect(nextState, isTrue);
      expect(vm.isBookmarked, isTrue);
      expect(eventProvider.events.first.isBookmarked, isTrue);
      expect(repository.toggleBookmarkCalls, 1);

      // Toggling from EventProvider updates ViewModel state automatically.
      await eventProvider.toggleBookmark('evt_sync');
      expect(vm.isBookmarked, isFalse);

      vm.dispose();
      eventProvider.dispose();
    });

    test('toggles bookmark via repository when event is not in EventProvider',
        () async {
      final event = _makeEvent(eventId: 'evt_standalone', isBookmarked: false);
      repository.seed(event);

      final eventProvider = EventProvider(
        repository: repository,
        nowProvider: () => DateTime(2026, 10, 1),
      );

      final vm = EventDetailsViewModel(
        eventRepository: repository,
        externalUrlService: urlService,
        eventProvider: eventProvider,
      );
      await vm.loadEvent(eventId: 'evt_standalone');

      final result = await vm.toggleBookmark();

      expect(result, isTrue);
      expect(vm.isBookmarked, isTrue);
      expect(repository.toggleBookmarkCalls, 1);

      vm.dispose();
      eventProvider.dispose();
    });

    test('DependencyInjection creates EventDetailsViewModel with shared singletons',
        () {
      DependencyInjection.reset();
      final vm = DependencyInjection.createEventDetailsViewModel(
        repository: repository,
      );

      expect(vm, isA<EventDetailsViewModel>());
      expect(vm.status, EventDetailsStatus.initial);
      vm.dispose();
      DependencyInjection.reset();
    });

    test('rolls back bookmark and sets error when repository toggleBookmark fails',
        () async {
      final event = _makeEvent(eventId: 'evt_fail_bm', isBookmarked: false);
      repository.seed(event);

      final vm = EventDetailsViewModel(
        eventRepository: repository,
        externalUrlService: urlService,
      );
      await vm.loadEvent(eventId: 'evt_fail_bm');
      expect(vm.isBookmarked, isFalse);

      repository.errorToThrow = const ServerFailure('Bookmark write failed');
      final result = await vm.toggleBookmark();

      expect(result, isFalse);
      expect(vm.isBookmarked, isFalse);
      expect(vm.bookmarkErrorMessage, 'Bookmark write failed');
      vm.dispose();
    });

    test('rolls back bookmark when EventProvider toggleBookmark fails',
        () async {
      final event = _makeEvent(eventId: 'evt_prov_fail', isBookmarked: false);
      repository.seed(event);

      final eventProvider = EventProvider(
        repository: repository,
        nowProvider: () => DateTime(2026, 10, 1),
      );
      await eventProvider.loadEvents();

      final vm = EventDetailsViewModel(
        eventRepository: repository,
        externalUrlService: urlService,
        eventProvider: eventProvider,
      );
      await vm.loadEvent(initialEvent: eventProvider.events.first);
      expect(vm.isBookmarked, isFalse);

      repository.errorToThrow = const ServerFailure('Sync failed');
      final result = await vm.toggleBookmark();

      expect(result, isFalse);
      expect(vm.isBookmarked, isFalse);
      expect(eventProvider.events.first.isBookmarked, isFalse);
      expect(vm.bookmarkErrorMessage, 'Sync failed');

      vm.dispose();
      eventProvider.dispose();
    });

    test('exposes isLaunchingTicketUrl as true while URL launch is pending',
        () async {
      final launchCompleter = Completer<bool>();
      final pendingUrlService = UrlLauncherExternalUrlService(
        canLaunchUrlFn: (_) async => true,
        launchUrlFn: (_, {mode = LaunchMode.platformDefault}) =>
            launchCompleter.future,
      );

      final vm = EventDetailsViewModel(
        eventRepository: repository,
        externalUrlService: pendingUrlService,
      );
      await vm.loadEvent(
        initialEvent: _makeEvent(
          ticketUrl: 'https://tickets.example.com/pending',
        ),
      );
      expect(vm.isLaunchingTicketUrl, isFalse);

      final future = vm.openTicketUrl();
      await Future<void>.delayed(Duration.zero);
      expect(vm.isLaunchingTicketUrl, isTrue);

      launchCompleter.complete(true);
      final result = await future;
      expect(result.isSuccess, isTrue);
      expect(vm.isLaunchingTicketUrl, isFalse);
      vm.dispose();
    });

    test('loadEvent with initialEvent and forceRefresh true fetches latest from repository',
        () async {
      final initial = _makeEvent(
        eventId: 'evt_refresh',
        eventName: 'Stale Title',
      );
      final updated = _makeEvent(
        eventId: 'evt_refresh',
        eventName: 'Fresh Firestore Title',
      );
      repository.seed(updated);

      final vm = EventDetailsViewModel(
        eventRepository: repository,
        externalUrlService: urlService,
      );

      final fetched = await vm.loadEvent(
        initialEvent: initial,
        forceRefresh: true,
      );

      expect(repository.getEventByIdCalls, 1);
      expect(fetched?.eventName, 'Fresh Firestore Title');
      expect(vm.event?.eventName, 'Fresh Firestore Title');
      expect(vm.status, EventDetailsStatus.success);
      vm.dispose();
    });
  });
}
