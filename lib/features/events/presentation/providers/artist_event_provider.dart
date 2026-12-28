import 'package:flutter/material.dart';
import 'package:viva/core/constants/app_assets.dart';
import 'package:viva/core/errors/failures.dart';
import 'package:viva/features/events/data/models/event_model.dart';
import 'package:viva/features/events/domain/repositories/event_repository.dart';

/// State provider for Artist Add Event & Event Preview feature (US38).
class ArtistEventProvider extends ChangeNotifier {
  final EventRepository? repository;

  ArtistEventProvider({this.repository});

  String? _editingEventId;
  String _artistId = '';
  String _artistName = '';

  String _eventTitle = 'Luna Rae — Live in Kathmandu';
  String _eventType = 'Concert';
  DateTime _eventDate = DateTime(2026, 10, 18);
  TimeOfDay _startTime = const TimeOfDay(hour: 19, minute: 0); // 7:00 PM
  TimeOfDay _endTime = const TimeOfDay(hour: 21, minute: 0); // 9:00 PM
  String _description =
      'Luna Rae takes the stage in Kathmandu. Head to Hyatt Regency for an evening of live music.';
  String _venue = 'Hyatt Regency, Kathmandu';
  String _ticketType = 'Paid';
  double _ticketPrice = 2500.0;
  int _capacity = 300;
  String _bookingUrl = 'https://tickets.example.com/luna-rae';
  String? _coverImagePath = AppAssets.lanaDelRey;
  bool _isPublished = false;
  DateTime? _draftSavedAt;
  bool _isSubmitting = false;
  bool _isLoading = false;
  String? _errorMessage;

  final List<EventModel> _draftEvents = [];

  // Getters
  String? get editingEventId => _editingEventId;
  String get artistId => _artistId;
  String get artistName => _artistName;
  String get eventTitle => _eventTitle;
  String get eventType => _eventType;
  DateTime get eventDate => _eventDate;
  TimeOfDay get startTime => _startTime;
  TimeOfDay get endTime => _endTime;
  String get description => _description;
  String get venue => _venue;
  String get ticketType => _ticketType;
  double get ticketPrice => _ticketPrice;
  int get capacity => _capacity;
  String get bookingUrl => _bookingUrl;
  String? get coverImagePath => _coverImagePath;
  bool get isPublished => _isPublished;
  DateTime? get draftSavedAt => _draftSavedAt;
  bool get isSubmitting => _isSubmitting;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<EventModel> get draftEvents => List.unmodifiable(_draftEvents);

  String get formattedDate {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${_eventDate.day} ${months[_eventDate.month - 1]} ${_eventDate.year}';
  }

  String get shortDate {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${_eventDate.day} ${months[_eventDate.month - 1]}';
  }

  String get formattedStartTime {
    final hour = _startTime.hourOfPeriod == 0 ? 12 : _startTime.hourOfPeriod;
    final minute = _startTime.minute.toString().padLeft(2, '0');
    final period = _startTime.period == DayPeriod.am ? 'AM' : 'PM';
    return '$hour:$minute $period';
  }

  String get formattedEndTime {
    final hour = _endTime.hourOfPeriod == 0 ? 12 : _endTime.hourOfPeriod;
    final minute = _endTime.minute.toString().padLeft(2, '0');
    final period = _endTime.period == DayPeriod.am ? 'AM' : 'PM';
    return '$hour:$minute $period';
  }

  void syncAuthenticatedArtist({String? artistId, String? artistName}) {
    final nextId = artistId?.trim() ?? '';
    final nextName = artistName?.trim() ?? '';
    if (_artistId == nextId && _artistName == nextName) return;
    _artistId = nextId;
    _artistName = nextName;
  }

  void clearError() {
    if (_errorMessage == null) return;
    _errorMessage = null;
    notifyListeners();
  }

  void setEventTitle(String val) {
    if (_eventTitle == val) return;
    _eventTitle = val;
    notifyListeners();
  }

  void setEventType(String val) {
    if (_eventType == val) return;
    _eventType = val;
    notifyListeners();
  }

  void setEventDate(DateTime val) {
    _eventDate = val;
    notifyListeners();
  }

  void setStartTime(TimeOfDay val) {
    _startTime = val;
    notifyListeners();
  }

  void setEndTime(TimeOfDay val) {
    _endTime = val;
    notifyListeners();
  }

  void setDescription(String val) {
    if (_description == val) return;
    _description = val;
    notifyListeners();
  }

  void setVenue(String val) {
    if (_venue == val) return;
    _venue = val;
    notifyListeners();
  }

  void setTicketType(String val) {
    if (_ticketType == val) return;
    _ticketType = val;
    if (val == 'Free') {
      _ticketPrice = 0.0;
    }
    notifyListeners();
  }

  void setTicketPrice(double val) {
    if (_ticketPrice == val) return;
    _ticketPrice = val;
    notifyListeners();
  }

  void setCapacity(int val) {
    if (_capacity == val) return;
    _capacity = val;
    notifyListeners();
  }

  void setBookingUrl(String val) {
    if (_bookingUrl == val) return;
    _bookingUrl = val;
    notifyListeners();
  }

  void setCoverImagePath(String? val) {
    if (_coverImagePath == val) return;
    _coverImagePath = val;
    notifyListeners();
  }

  Future<EventModel?> saveDraft() async {
    _errorMessage = null;
    final draft = buildEventModel(
      status: 'Draft Saved',
      isDraft: true,
    );

    if (repository == null) {
      _draftSavedAt = DateTime.now();
      if (!_draftEvents.any((e) => e.eventId == draft.eventId)) {
        _draftEvents.add(draft);
      }
      notifyListeners();
      return draft;
    }

    _isSubmitting = true;
    notifyListeners();

    try {
      final EventModel saved;
      if (_editingEventId != null && _editingEventId!.isNotEmpty) {
        saved = await repository!.updateEvent(
          draft.copyWith(
            eventId: _editingEventId,
            isDraft: true,
            availabilityStatus: 'Draft Saved',
          ),
        );
      } else {
        saved = await repository!.createEvent(draft, isDraft: true);
      }

      _editingEventId = saved.eventId;
      _artistId = saved.artistId;
      _artistName = saved.artistName;
      _draftSavedAt = DateTime.now();
      _upsertDraft(saved);
      return saved;
    } on Failure catch (f) {
      _errorMessage = f.message;
      return null;
    } catch (e) {
      _errorMessage = 'Failed to save event draft: $e';
      return null;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<EventModel?> publishEvent() async {
    _errorMessage = null;
    _isSubmitting = true;
    notifyListeners();

    if (repository == null) {
      await Future.delayed(const Duration(milliseconds: 600));
      _isPublished = true;
      _isSubmitting = false;
      notifyListeners();
      return buildEventModel(status: 'Tickets Available', isDraft: false);
    }

    try {
      final eventToPublish = buildEventModel(
        status: 'Tickets Available',
        isDraft: false,
      );

      final EventModel published;
      if (_editingEventId != null && _editingEventId!.isNotEmpty) {
        published = await repository!.updateEvent(
          eventToPublish.copyWith(
            eventId: _editingEventId,
            isDraft: false,
            availabilityStatus: 'Tickets Available',
          ),
        );
      } else {
        published = await repository!.createEvent(
          eventToPublish,
          isDraft: false,
        );
      }

      _editingEventId = published.eventId;
      _artistId = published.artistId;
      _artistName = published.artistName;
      _isPublished = true;
      _draftEvents.removeWhere((e) => e.eventId == published.eventId);
      return published;
    } on Failure catch (f) {
      _errorMessage = f.message;
      _isPublished = false;
      return null;
    } catch (e) {
      _errorMessage = 'Failed to publish event: $e';
      _isPublished = false;
      return null;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<void> loadArtistDrafts() async {
    if (repository == null) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final events = await repository!.getEventsByArtist(includeDrafts: true);
      _draftEvents
        ..clear()
        ..addAll(events.where((e) => e.isDraft));
    } on Failure catch (f) {
      _errorMessage = f.message;
    } catch (e) {
      _errorMessage = 'Failed to load artist drafts: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  EventModel buildEventModel({
    String status = 'Tickets Available',
    bool isDraft = false,
  }) {
    final trimmedVenue = _venue.trim().isEmpty ? 'TBD' : _venue.trim();
    final canonicalDateTime = DateTime(
      _eventDate.year,
      _eventDate.month,
      _eventDate.day,
      _startTime.hour,
      _startTime.minute,
    );

    return EventModel(
      eventId: (_editingEventId != null && _editingEventId!.isNotEmpty)
          ? _editingEventId!
          : 'evt_${DateTime.now().millisecondsSinceEpoch}',
      artistId: _artistId,
      eventName:
          _eventTitle.trim().isEmpty ? 'Untitled Event' : _eventTitle.trim(),
      artistName: _artistName.trim().isNotEmpty ? _artistName.trim() : 'Artist',
      eventImage: _coverImagePath ?? AppAssets.lanaDelRey,
      eventDate: shortDate,
      eventTime: formattedStartTime,
      endTime: formattedEndTime,
      venue: trimmedVenue,
      location: _extractLocation(trimmedVenue),
      category: _eventType,
      description: _description.trim(),
      ticketPrice: _ticketType == 'Free' ? 0.0 : _ticketPrice,
      capacity: _capacity,
      isFeatured: true,
      monthGroup: _monthName(_eventDate.month),
      isThisWeek: _isDateThisWeek(_eventDate),
      ticketUrl: _bookingUrl.trim().isEmpty
          ? 'https://viva.music/tickets/checkout'
          : _bookingUrl.trim(),
      availabilityStatus: status,
      isDraft: isDraft,
      eventDateTime: canonicalDateTime,
    );
  }

  void populateFromEvent(EventModel event) {
    _editingEventId = event.eventId.isNotEmpty ? event.eventId : null;
    _artistId = event.artistId;
    _artistName = event.artistName;
    _eventTitle = event.eventName;
    _eventType = event.category;
    if (event.eventDateTime != null) {
      _eventDate = event.eventDateTime!;
    }
    _description = event.description;
    _venue = event.venue;
    _ticketPrice = event.ticketPrice;
    _ticketType = event.ticketPrice > 0 ? 'Paid' : 'Free';
    if (event.capacity > 0) {
      _capacity = event.capacity;
    }
    _bookingUrl = event.ticketUrl;
    _coverImagePath = event.eventImage;
    _isPublished = !event.isDraft;
    _errorMessage = null;
    notifyListeners();
  }

  void resetFormState() {
    _editingEventId = null;
    _isPublished = false;
    _draftSavedAt = null;
    _errorMessage = null;
    _isSubmitting = false;
    notifyListeners();
  }

  void _upsertDraft(EventModel draft) {
    final idx = _draftEvents.indexWhere((e) => e.eventId == draft.eventId);
    if (idx == -1) {
      _draftEvents.insert(0, draft);
    } else {
      _draftEvents[idx] = draft;
    }
  }

  static String _monthName(int month) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return months[(month - 1).clamp(0, 11)];
  }

  static String _extractLocation(String venue) {
    final lower = venue.toLowerCase();
    for (final city in ['Kathmandu', 'Lalitpur', 'Bhaktapur', 'Pokhara']) {
      if (lower.contains(city.toLowerCase())) {
        return city;
      }
    }
    final commaParts = venue.split(',');
    if (commaParts.length > 1) {
      final candidate = commaParts.last.trim();
      if (candidate.isNotEmpty) return candidate;
    }
    return 'Kathmandu';
  }

  static bool _isDateThisWeek(DateTime date) {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day)
        .subtract(const Duration(days: 1));
    final end = start.add(const Duration(days: 8));
    return !date.isBefore(start) && date.isBefore(end);
  }
}
