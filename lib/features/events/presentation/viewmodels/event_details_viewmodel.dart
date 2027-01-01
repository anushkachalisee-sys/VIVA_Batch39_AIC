import 'package:flutter/foundation.dart';

import '../../../../core/errors/error_message_mapper.dart';
import '../../../../core/services/external_url_service.dart';
import '../../data/models/event_model.dart';
import '../../domain/repositories/event_repository.dart';
import '../providers/event_provider.dart';

/// Asynchronous state for [EventDetailsViewModel].
enum EventDetailsStatus {
  initial,
  loading,
  success,
  empty,
  error,
}

/// ViewModel managing US19 Event Details & External Ticket Links state.
///
/// Handles single-event loading via [EventRepository.getEventById], supplied
/// [EventModel] initialization, ticket URL validation/launching via
/// [ExternalUrlService], and bookmark synchronization with [EventProvider].
class EventDetailsViewModel extends ChangeNotifier {
  final EventRepository _eventRepository;
  final ExternalUrlService _externalUrlService;
  final EventProvider? _eventProvider;

  EventDetailsViewModel({
    required this._eventRepository,
    required this._externalUrlService,
    this._eventProvider,
  }) {
    _eventProvider?.addListener(_syncBookmarkFromProvider);
  }

  EventDetailsStatus _status = EventDetailsStatus.initial;
  EventModel? _event;
  String? _activeEventId;
  String? _errorMessage;

  bool _isLaunchingTicketUrl = false;
  String? _ticketLaunchError;
  ExternalUrlLaunchResult? _lastTicketLaunchResult;
  bool _isTogglingBookmark = false;
  String? _bookmarkErrorMessage;

  int _requestEpoch = 0;
  bool _isDisposed = false;

  EventDetailsStatus get status => _status;
  EventModel? get event => _event;
  String? get activeEventId => _activeEventId;
  String? get errorMessage => _errorMessage;

  bool get isLoading => _status == EventDetailsStatus.loading;
  bool get isSuccess => _status == EventDetailsStatus.success;
  bool get isEmpty => _status == EventDetailsStatus.empty;
  bool get hasError => _status == EventDetailsStatus.error;
  bool get hasEvent => _event != null;

  bool get isLaunchingTicketUrl => _isLaunchingTicketUrl;
  String? get ticketLaunchError => _ticketLaunchError;
  ExternalUrlLaunchResult? get lastTicketLaunchResult => _lastTicketLaunchResult;

  bool get isTogglingBookmark => _isTogglingBookmark;
  String? get bookmarkErrorMessage => _bookmarkErrorMessage;

  /// Raw ticket URL of the loaded event, or empty string if unavailable.
  String get ticketUrl => _event?.ticketUrl ?? '';

  /// Whether the loaded event has a genuine, valid HTTP/HTTPS ticket URL.
  bool get hasValidTicketUrl =>
      _event != null &&
      _event!.hasTicketUrl &&
      _externalUrlService.isValidHttpUrl(_event!.ticketUrl);

  /// Validation result for the current event's ticket URL.
  ExternalUrlValidationResult get ticketUrlValidation =>
      _externalUrlService.validateHttpUrl(_event?.ticketUrl);

  /// Whether the current event is bookmarked according to [EventProvider]
  /// (when present and tracking this event) or the loaded [EventModel].
  bool get isBookmarked {
    final current = _event;
    if (current == null) return false;
    final providerMatch = _findInProvider(current.eventId);
    return providerMatch?.isBookmarked ?? current.isBookmarked;
  }

  @override
  void dispose() {
    _eventProvider?.removeListener(_syncBookmarkFromProvider);
    _isDisposed = true;
    super.dispose();
  }

  @override
  void notifyListeners() {
    if (!_isDisposed) {
      super.notifyListeners();
    }
  }

  /// Initializes or loads event details.
  ///
  /// When [initialEvent] is supplied and [forceRefresh] is `false`, uses it
  /// immediately without performing an unnecessary Firestore fetch.
  /// Otherwise, fetches the event by [eventId] from [EventRepository].
  Future<EventModel?> loadEvent({
    EventModel? initialEvent,
    String? eventId,
    bool forceRefresh = false,
  }) async {
    if (_isDisposed) return null;

    if (initialEvent != null && !forceRefresh) {
      _requestEpoch += 1;
      _event = initialEvent;
      _activeEventId = initialEvent.eventId;
      _status = EventDetailsStatus.success;
      _errorMessage = null;
      _ticketLaunchError = null;
      _syncBookmarkIntoEvent();
      notifyListeners();
      return _event;
    }

    final normalizedId =
        (eventId != null && eventId.trim().isNotEmpty)
            ? eventId.trim()
            : (initialEvent?.eventId.trim() ?? '');

    if (normalizedId.isEmpty) {
      _requestEpoch += 1;
      _activeEventId = null;
      _event = null;
      _status = EventDetailsStatus.empty;
      _errorMessage = null;
      notifyListeners();
      return null;
    }

    final capturedEpoch = ++_requestEpoch;
    _activeEventId = normalizedId;
    _status = EventDetailsStatus.loading;
    _errorMessage = null;
    _ticketLaunchError = null;
    notifyListeners();

    try {
      final fetched = await _eventRepository.getEventById(normalizedId);
      if (_isDisposed || capturedEpoch != _requestEpoch) {
        return null;
      }

      _event = fetched;
      if (fetched == null) {
        _status = EventDetailsStatus.empty;
      } else {
        _activeEventId = fetched.eventId;
        _syncBookmarkIntoEvent();
        _status = EventDetailsStatus.success;
      }
      notifyListeners();
      return _event;
    } catch (e) {
      if (_isDisposed || capturedEpoch != _requestEpoch) {
        return null;
      }

      _status = EventDetailsStatus.error;
      _errorMessage = ErrorMessageMapper.map(
        e,
        fallbackMessage: 'Unable to load event details right now.',
      );
      notifyListeners();
      return null;
    }
  }

  /// Validates and launches the event's external ticket URL via
  /// [ExternalUrlService].
  Future<ExternalUrlLaunchResult> openTicketUrl() async {
    if (_isDisposed) {
      return const ExternalUrlLaunchResult.failure(
        reason: ExternalUrlFailureReason.launchFailed,
        message: 'Unable to open ticket link.',
      );
    }

    final current = _event;
    if (current == null) {
      const result = ExternalUrlLaunchResult.failure(
        reason: ExternalUrlFailureReason.empty,
        message: 'Event details are not loaded.',
      );
      _ticketLaunchError = result.errorMessage;
      _lastTicketLaunchResult = result;
      notifyListeners();
      return result;
    }

    final validation = _externalUrlService.validateHttpUrl(current.ticketUrl);
    if (!validation.isValid) {
      final result = ExternalUrlLaunchResult.failure(
        reason: validation.failureReason ?? ExternalUrlFailureReason.malformed,
        message: validation.errorMessage ?? 'Invalid ticket link.',
      );
      _ticketLaunchError = result.errorMessage;
      _lastTicketLaunchResult = result;
      notifyListeners();
      return result;
    }

    _isLaunchingTicketUrl = true;
    _ticketLaunchError = null;
    notifyListeners();

    final result = await _externalUrlService.launchExternalUrl(current.ticketUrl);
    if (_isDisposed) {
      return result;
    }

    _isLaunchingTicketUrl = false;
    _lastTicketLaunchResult = result;
    _ticketLaunchError = result.isSuccess ? null : result.errorMessage;
    notifyListeners();
    return result;
  }

  /// Toggles bookmark state for the current event, keeping [EventProvider] as
  /// the source of truth when the event exists in [EventProvider].
  Future<bool> toggleBookmark() async {
    final current = _event;
    if (_isDisposed || current == null || current.eventId.trim().isEmpty) {
      return false;
    }
    if (_isTogglingBookmark) {
      return isBookmarked;
    }

    _bookmarkErrorMessage = null;
    final providerMatch = _findInProvider(current.eventId);

    if (_eventProvider != null && providerMatch != null) {
      _isTogglingBookmark = true;
      notifyListeners();

      await _eventProvider.toggleBookmark(current.eventId);
      if (_isDisposed) return false;

      _syncBookmarkIntoEvent();
      _bookmarkErrorMessage = _eventProvider.errorMessage;
      _isTogglingBookmark = false;
      notifyListeners();
      return isBookmarked;
    }

    final previousState = current.isBookmarked;
    current.isBookmarked = !previousState;
    _isTogglingBookmark = true;
    notifyListeners();

    try {
      final persisted = await _eventRepository.toggleBookmark(current.eventId);
      if (_isDisposed) return persisted;

      current.isBookmarked = persisted;
      _isTogglingBookmark = false;
      notifyListeners();
      return persisted;
    } catch (e) {
      if (_isDisposed) return previousState;

      current.isBookmarked = previousState;
      _bookmarkErrorMessage = ErrorMessageMapper.map(
        e,
        fallbackMessage: 'Failed to update bookmark.',
      );
      _isTogglingBookmark = false;
      notifyListeners();
      return previousState;
    }
  }

  void clearTicketLaunchError() {
    if (_ticketLaunchError == null) return;
    _ticketLaunchError = null;
    notifyListeners();
  }

  EventModel? _findInProvider(String eventId) {
    final provider = _eventProvider;
    if (provider == null) return null;
    for (final evt in provider.events) {
      if (evt.eventId == eventId) return evt;
    }
    return null;
  }

  void _syncBookmarkIntoEvent() {
    final current = _event;
    if (current == null) return;
    final providerMatch = _findInProvider(current.eventId);
    if (providerMatch != null) {
      current.isBookmarked = providerMatch.isBookmarked;
    }
  }

  void _syncBookmarkFromProvider() {
    if (_isDisposed || _event == null) return;
    final providerMatch = _findInProvider(_event!.eventId);
    if (providerMatch != null &&
        _event!.isBookmarked != providerMatch.isBookmarked) {
      _event!.isBookmarked = providerMatch.isBookmarked;
      notifyListeners();
    }
  }
}
