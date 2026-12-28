import 'package:flutter/foundation.dart';
import 'package:viva/core/constants/app_assets.dart';
import 'package:viva/core/errors/failures.dart';
import 'package:viva/features/events/data/models/event_model.dart';
import 'package:viva/features/events/domain/repositories/event_repository.dart';

class EventProvider extends ChangeNotifier {
  final EventRepository? _repository;

  EventProvider({EventRepository? repository})
      : _repository = repository,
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

  EventModel? get featuredEvent {
    if (_events.isEmpty) return null;
    return _events.firstWhere((e) => e.isFeatured, orElse: () => _events.first);
  }

  /// Loads published events from Firestore when a repository is configured.
  Future<void> loadEvents({bool forceRefresh = false}) async {
    if (_repository == null) return;
    if (_isLoading || (_hasLoaded && !forceRefresh)) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final fetched = await _repository.getPublishedEvents();
      _events
        ..clear()
        ..addAll(fetched.where((e) => !e.isDraft));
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

  /// Inserts or updates a published event in memory after artist publishing.
  void upsertPublishedEvent(EventModel event) {
    if (event.isDraft) return;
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

  /// Events matching the Discover screen's search query and category chip.
  List<EventModel> get discoverEvents {
    return _events.where((e) {
      if (e.isDraft) return false;
      if (!_matchesSearch(e)) return false;
      if (_selectedCategory == 'This week') return e.isThisWeek;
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
    final now = DateTime.now();
    var list = _events.where((e) {
      if (e.isDraft) return false;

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
        if (!e.isThisWeek) return false;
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
}
