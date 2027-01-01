import 'package:flutter/foundation.dart';
import 'package:viva/features/events/data/models/event_notification_model.dart';
import 'package:viva/core/constants/app_assets.dart';
import 'package:viva/core/errors/failures.dart';
import 'package:viva/features/events/data/models/event_model.dart';
import 'package:viva/features/events/domain/repositories/event_repository.dart';
import 'package:viva/features/music_discovery/domain/repositories/artist_relations_repository.dart';
import 'package:viva/features/music_preferences/domain/repositories/music_preference_repository.dart';

class EventProvider extends ChangeNotifier {
  final EventRepository? _repository;
  final ArtistRelationsRepository? _artistRelationsRepository;
  final MusicPreferenceRepository? _musicPreferenceRepository;
  final DateTime Function() _now;

  EventProvider({
    EventRepository? repository,
    this._artistRelationsRepository,
    this._musicPreferenceRepository,
    DateTime Function()? nowProvider,
  })  : _repository = repository,
        _now = nowProvider ?? DateTime.now,
        _events = repository == null ? List<EventModel>.from(_sampleEvents) : [];

  String _searchQuery = '';
  String _selectedCategory =
      'Nearby'; // 'Nearby', 'This week', 'Concerts', 'Festivals'
  String _selectedLocationFilter =
      'Kathmandu'; // 'Kathmandu', 'Lalitpur', 'Bhaktapur', 'All'
  String _selectedDateFilter =
      'Any date'; // 'Any date', 'Today', 'This week', 'This month'
  String _selectedTypeFilter =
      'All types'; // 'All types', 'Concerts', 'Festivals', 'Live music'
  String _sortBy =
      'Soonest first'; // 'Soonest first', 'Latest first', 'Price: Low to High', 'Price: High to Low'

  bool _isLoading = false;
  bool _hasLoaded = false;
  String? _errorMessage;

  bool _masterRemindersEnabled = true;
  String _globalReminderTiming = '1 hour before';
  final List<EventNotificationModel> _notifications =
      EventNotificationModel.sampleNotifications;

  static final List<EventModel> _sampleEvents = [

    EventModel(
      eventId: 'evt_1',
      eventName: 'Luna Rae — Live in Kathmandu',
      artistName: 'Luna Rae',
      eventImage: AppAssets.lanaDelRey,
      eventDate: '18 Oct',
      eventTime: '7:00 PM',
      venue: 'Hyatt Regency, Kathmandu',
      location: 'Kathmandu',
      category: 'Concerts',
      description:
          'Luna Rae takes the stage in Kathmandu. Head to Hyatt Regency for an evening of live music.',
      ticketPrice: 2500.0,
      isFeatured: true,
      isBookmarked: false,
      monthGroup: 'October',
      isThisWeek: true,
    ),
    EventModel(
      eventId: 'evt_2',
      eventName: 'Neon Valley Festival',
      artistName: 'Various Artists',
      eventImage: AppAssets.theWeekend,
      eventDate: '24 Oct',
      eventTime: '4:00 PM',
      venue: 'Dasharath Rangasala • Tripureshwor',
      location: 'Kathmandu',
      category: 'Festivals',
      description:
          'The biggest electronic and synth-wave festival of the year! Multiple stages, world-class DJs, and stunning light installations under the autumn sky.',
      ticketPrice: 1800.0,
      isFeatured: false,
      isBookmarked: true,
      monthGroup: 'October',
      isThisWeek: true,
    ),
    EventModel(
      eventId: 'evt_3',
      eventName: 'The Wild Hours — Afterglow',
      artistName: 'The Wild Hours',
      eventImage: AppAssets.sza,
      eventDate: '02 Nov',
      eventTime: '6:30 PM',
      venue: 'Purple Haze • Thamel',
      location: 'Kathmandu',
      category: 'Live music',
      description:
          'Join The Wild Hours for an intimate acoustic and soul session celebrating their latest chart-topping singles. Limited seating available.',
      ticketPrice: 1200.0,
      isFeatured: false,
      isBookmarked: false,
      monthGroup: 'November',
      isThisWeek: false,
    ),
  ];

  final List<EventModel> _events;
  Set<String> _followedArtistIds = <String>{};
  List<String> _preferredGenres = <String>[];

  String get searchQuery => _searchQuery;
  String get selectedCategory => _selectedCategory;
  String get selectedLocationFilter => _selectedLocationFilter;
  String get selectedDateFilter => _selectedDateFilter;
  String get selectedTypeFilter => _selectedTypeFilter;
  String get sortBy => _sortBy;
  bool get isLoading => _isLoading;
  bool get hasLoaded => _hasLoaded;
  String? get errorMessage => _errorMessage;
  List<EventModel> get events => List.unmodifiable(_events);
  Set<String> get followedArtistIds => Set.unmodifiable(_followedArtistIds);
  List<String> get preferredGenres => List.unmodifiable(_preferredGenres);

  EventModel? get featuredEvent {
    final discoverable = upcomingEvents;
    if (discoverable.isEmpty) return null;
    return discoverable.firstWhere(
      (e) => e.isFeatured,
      orElse: () => discoverable.first,
    );
  }

  /// All active, upcoming published events sorted soonest-first.
  List<EventModel> get upcomingEvents {
    final now = _now();
    final list = _events.where((e) => _isDiscoverable(e, now)).toList();
    list.sort((a, b) => a.sortableDate.compareTo(b.sortableDate));
    return list;
  }

  /// Upcoming published events from artists followed by the current listener (US11).
  List<EventModel> get followedArtistEvents {
    if (_followedArtistIds.isEmpty) return const <EventModel>[];
    return upcomingEvents.where(isFollowedArtistEvent).toList();
  }

  /// Upcoming published events matching the listener's followed artists (US11)
  /// or preferred music genres (US05), ordered by relevance then date.
  List<EventModel> get recommendedEvents {
    if (_followedArtistIds.isEmpty && _preferredGenres.isEmpty) {
      return const <EventModel>[];
    }
    final matched = upcomingEvents
        .where((e) => isFollowedArtistEvent(e) || matchesPreferredGenre(e))
        .toList();

    matched.sort((a, b) {
      final scoreDiff = _recommendationScore(b).compareTo(_recommendationScore(a));
      if (scoreDiff != 0) return scoreDiff;
      return a.sortableDate.compareTo(b.sortableDate);
    });
    return matched;
  }

  /// Whether [event] belongs to an artist followed by the current listener.
  bool isFollowedArtistEvent(EventModel event) {
    final artistId = event.artistId.trim();
    return artistId.isNotEmpty && _followedArtistIds.contains(artistId);
  }

  /// Whether [event] has at least one music genre matching the listener's
  /// preferred genres (US05). Event [category] is not treated as a music genre.
  bool matchesPreferredGenre(EventModel event) {
    return _matchingGenreCount(event) > 0;
  }

  /// Loads published events from Firestore when a repository is configured,
  /// along with optional US11 followed artists and US05 music preferences.
  Future<void> loadEvents({bool forceRefresh = false}) async {
    if (_repository == null) return;
    if (_isLoading || (_hasLoaded && !forceRefresh)) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        _repository.getPublishedEvents(),
        _loadPersonalizationSafely(),
      ]);
      final fetched = results[0] as List<EventModel>;
      _events
        ..clear()
        ..addAll(fetched.where((e) => !e.isDraft && !e.isCancelled));
      _hasLoaded = true;
    } on Failure catch (f) {
      _errorMessage = f.message;
    } catch (e) {
      _errorMessage = 'Failed to load events: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _loadPersonalizationSafely() async {
    await Future.wait([
      _loadFollowedArtistIdsSafely(),
      _loadPreferredGenresSafely(),
    ]);
  }

  Future<void> _loadFollowedArtistIdsSafely() async {
    final repo = _artistRelationsRepository;
    if (repo == null) {
      _followedArtistIds = <String>{};
      return;
    }
    try {
      _followedArtistIds = await repo.getFollowedArtistIds();
    } catch (_) {
      _followedArtistIds = <String>{};
    }
  }

  Future<void> _loadPreferredGenresSafely() async {
    final repo = _musicPreferenceRepository;
    if (repo == null) {
      _preferredGenres = <String>[];
      return;
    }
    try {
      final uid = repo.getCurrentUserId();
      if (uid == null || uid.trim().isEmpty) {
        _preferredGenres = <String>[];
        return;
      }
      final prefs = await repo.getMusicPreferencesByUserId(uid);
      _preferredGenres = prefs?.genres ?? const <String>[];
    } catch (_) {
      _preferredGenres = <String>[];
    }
  }

  /// Inserts or updates a published event in memory after artist publishing.
  void upsertPublishedEvent(EventModel event) {
    if (event.isDraft || event.isCancelled) {
      _events.removeWhere((e) => e.eventId == event.eventId);
      notifyListeners();
      return;
    }
    final idx = _events.indexWhere((e) => e.eventId == event.eventId);
    if (idx == -1) {
      _events.insert(0, event);
    } else {
      _events[idx] = event;
    }
    notifyListeners();
  }

  void clearError() {
    if (_errorMessage == null) return;
    _errorMessage = null;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    notifyListeners();
  }

  void setSelectedCategory(String category) {
    if (_selectedCategory == category) return;
    _selectedCategory = category;
    notifyListeners();
  }

  void setLocationFilter(String location) {
    if (_selectedLocationFilter == location) return;
    _selectedLocationFilter = location;
    notifyListeners();
  }

  void setDateFilter(String date) {
    if (_selectedDateFilter == date) return;
    _selectedDateFilter = date;
    notifyListeners();
  }

  void setTypeFilter(String type) {
    if (_selectedTypeFilter == type) return;
    _selectedTypeFilter = type;
    notifyListeners();
  }

  void setSortBy(String sort) {
    if (_sortBy == sort) return;
    _sortBy = sort;
    notifyListeners();
  }

  void resetUpcomingFilters() {
    _searchQuery = '';
    _selectedLocationFilter = 'Kathmandu';
    _selectedDateFilter = 'Any date';
    _selectedTypeFilter = 'All types';
    _sortBy = 'Soonest first';
    notifyListeners();
  }

  void resetDiscoverFilters() {
    _searchQuery = '';
    _selectedCategory = 'Nearby';
    notifyListeners();
  }

  Future<void> toggleBookmark(String eventId) async {
    final idx = _events.indexWhere((e) => e.eventId == eventId);
    if (idx == -1) return;

    final previousState = _events[idx].isBookmarked;
    _events[idx].isBookmarked = !previousState;
    _errorMessage = null;
    notifyListeners();

    if (_repository == null) return;

    try {
      final persistedState = await _repository.toggleBookmark(eventId);
      _events[idx].isBookmarked = persistedState;
      notifyListeners();
    } on Failure catch (f) {
      _events[idx].isBookmarked = previousState;
      _errorMessage = f.message;
      notifyListeners();
    } catch (e) {
      _events[idx].isBookmarked = previousState;
      _errorMessage = 'Failed to update bookmark: $e';
      notifyListeners();
    }
  }

  bool _matchesSearch(EventModel e) {
    if (_searchQuery.trim().isEmpty) return true;
    final q = _searchQuery.trim().toLowerCase();
    return e.eventName.toLowerCase().contains(q) ||
        e.artistName.toLowerCase().contains(q) ||
        e.venue.toLowerCase().contains(q) ||
        e.location.toLowerCase().contains(q) ||
        e.category.toLowerCase().contains(q);
  }

  bool _matchesCategory(EventModel e, String selected) {
    final normalizedSelected = selected.toLowerCase();
    final normalizedEvent = e.category.toLowerCase();
    if (normalizedSelected == normalizedEvent) return true;
    if (normalizedSelected == 'concerts' && normalizedEvent == 'concert') {
      return true;
    }
    if (normalizedSelected == 'festivals' && normalizedEvent == 'festival') {
      return true;
    }
    return false;
  }

  bool _isDiscoverable(EventModel e, DateTime now) {
    if (e.isDraft || e.isCancelled) return false;
    if (_repository != null && !e.isUpcoming(now)) return false;
    return true;
  }

  bool _isEventThisWeek(EventModel e, DateTime now) {
    if (_repository == null) {
      return e.isThisWeek;
    }
    final today = DateTime(now.year, now.month, now.day);
    final weekEnd = today.add(const Duration(days: 7));
    final d = e.sortableDate.toLocal();
    final eventDay = DateTime(d.year, d.month, d.day);
    return !eventDay.isBefore(today) && eventDay.isBefore(weekEnd);
  }

  int _matchingGenreCount(EventModel event) {
    if (_preferredGenres.isEmpty || event.genres.isEmpty) return 0;
    final normalizedPrefs = _preferredGenres
        .map((g) => g.trim().toLowerCase())
        .where((g) => g.isNotEmpty)
        .toSet();
    if (normalizedPrefs.isEmpty) return 0;

    var count = 0;
    for (final genre in event.genres) {
      if (normalizedPrefs.contains(genre.trim().toLowerCase())) {
        count += 1;
      }
    }
    return count;
  }

  int _recommendationScore(EventModel event) {
    final followWeight = isFollowedArtistEvent(event) ? 10 : 0;
    return followWeight + _matchingGenreCount(event);
  }

  /// Events matching the Discover screen's search query and category chip.
  List<EventModel> get discoverEvents {
    final now = _now();
    return _events.where((e) {
      if (!_isDiscoverable(e, now)) return false;
      if (!_matchesSearch(e)) return false;
      if (_selectedCategory == 'This week') return _isEventThisWeek(e, now);
      if (_selectedCategory == 'Concerts' || _selectedCategory == 'Festivals') {
        return _matchesCategory(e, _selectedCategory);
      }
      return true;
    }).toList();
  }

  EventModel? get discoverFeaturedEvent {
    final featuredMatches = discoverEvents.where((e) => e.isFeatured);
    if (featuredMatches.isNotEmpty) return featuredMatches.first;
    return discoverEvents.isNotEmpty ? discoverEvents.first : null;
  }

  List<EventModel> get discoverUpcomingEvents {
    final featured = discoverFeaturedEvent;
    return discoverEvents
        .where((e) => featured == null || e.eventId != featured.eventId)
        .toList();
  }

  /// Events matching the Upcoming screen's dropdowns, search query, and sort order.
  List<EventModel> get filteredEvents {
    final now = _now();
    var list = _events.where((e) {
      if (!_isDiscoverable(e, now)) return false;

      if (_selectedLocationFilter != 'All' &&
          e.location.toLowerCase() != _selectedLocationFilter.toLowerCase()) {
        return false;
      }

      if (_selectedDateFilter == 'Today') {
        if (_repository == null) {
          if (e.eventId != 'evt_1') return false;
        } else {
          final d = e.sortableDate.toLocal();
          if (d.year != now.year || d.month != now.month || d.day != now.day) {
            return false;
          }
        }
      } else if (_selectedDateFilter == 'This week') {
        if (!_isEventThisWeek(e, now)) return false;
      } else if (_selectedDateFilter == 'This month') {
        if (_repository == null) {
          if (e.monthGroup.toLowerCase() != 'october') return false;
        } else {
          final d = e.sortableDate.toLocal();
          if (d.year != now.year || d.month != now.month) return false;
        }
      }

      if (_selectedTypeFilter != 'All types' &&
          !_matchesCategory(e, _selectedTypeFilter)) {
        return false;
      }

      return _matchesSearch(e);
    }).toList();

    if (_sortBy == 'Price: Low to High') {
      list.sort((a, b) => a.ticketPrice.compareTo(b.ticketPrice));
    } else if (_sortBy == 'Price: High to Low') {
      list.sort((a, b) => b.ticketPrice.compareTo(a.ticketPrice));
    } else if (_sortBy == 'Latest first') {
      list.sort((a, b) => b.sortableDate.compareTo(a.sortableDate));
    } else {
      list.sort((a, b) => a.sortableDate.compareTo(b.sortableDate));
    }

    return list;
  }

  Map<String, List<EventModel>> get groupedEventsByMonth {
    final currentFiltered = filteredEvents;
    final Map<String, List<EventModel>> map = {};
    for (final evt in currentFiltered) {
      map.putIfAbsent(evt.monthGroup, () => []).add(evt);
    }
    return map;
  }

  // Reminder & Notification Getters & Methods
  bool get masterRemindersEnabled => _masterRemindersEnabled;
  String get globalReminderTiming => _globalReminderTiming;
  List<EventNotificationModel> get notifications => _notifications;
  int get unreadNotificationsCount => _notifications.where((n) => !n.isRead).length;

  void setMasterRemindersEnabled(bool enabled) {
    if (_masterRemindersEnabled == enabled) return;
    _masterRemindersEnabled = enabled;
    notifyListeners();
  }

  void setGlobalReminderTiming(String timing) {
    if (_globalReminderTiming == timing) return;
    _globalReminderTiming = timing;
    for (var e in _events) {
      e.reminderTiming = timing;
    }
    notifyListeners();
  }

  void toggleEventReminder(String eventId, bool enabled, String timing) {
    final idx = _events.indexWhere((e) => e.eventId == eventId);
    if (idx == -1) return;
    _events[idx].isReminderEnabled = enabled;
    _events[idx].reminderTiming = timing;
    notifyListeners();
  }

  void markNotificationAsRead(String id) {
    final idx = _notifications.indexWhere((n) => n.id == id);
    if (idx != -1 && !_notifications[idx].isRead) {
      _notifications[idx].isRead = true;
      notifyListeners();
    }
  }

  void markAllNotificationsAsRead() {
    bool changed = false;
    for (var n in _notifications) {
      if (!n.isRead) {
        n.isRead = true;
        changed = true;
      }
    }
    if (changed) notifyListeners();
  }

  void clearAllNotifications() {
    if (_notifications.isNotEmpty) {
      _notifications.clear();
      notifyListeners();
    }
  }
}
