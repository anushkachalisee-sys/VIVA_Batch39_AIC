import 'package:flutter/foundation.dart';
import 'package:viva/features/events/data/models/event_model.dart';
import 'package:viva/features/events/data/models/event_notification_model.dart';
import 'package:viva/core/constants/app_assets.dart';

class EventProvider extends ChangeNotifier {
  String _searchQuery = '';
  String _selectedCategory = 'Nearby'; // 'Nearby', 'This week', 'Concerts', 'Festivals'
  String _selectedLocationFilter = 'Kathmandu'; // 'Kathmandu', 'Lalitpur', 'Bhaktapur', 'All'
  String _selectedDateFilter = 'Any date'; // 'Any date', 'Today', 'This week', 'This month'
  String _selectedTypeFilter = 'All types'; // 'All types', 'Concerts', 'Festivals', 'Live music'
  String _sortBy = 'Soonest first'; // 'Soonest first', 'Latest first', 'Price: Low to High', 'Price: High to Low'

  bool _masterRemindersEnabled = true;
  String _globalReminderTiming = '1 hour before';
  final List<EventNotificationModel> _notifications =
      EventNotificationModel.sampleNotifications;

  final List<EventModel> _events = [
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
      description: 'Luna Rae takes the stage in Kathmandu. Head to Hyatt Regency for an evening of live music.',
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
      description: 'The biggest electronic and synth-wave festival of the year! Multiple stages, world-class DJs, and stunning light installations under the autumn sky.',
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
      description: 'Join The Wild Hours for an intimate acoustic and soul session celebrating their latest chart-topping singles. Limited seating available.',
      ticketPrice: 1200.0,
      isFeatured: false,
      isBookmarked: false,
      monthGroup: 'November',
      isThisWeek: false,
    ),
  ];

  String get searchQuery => _searchQuery;
  String get selectedCategory => _selectedCategory;
  String get selectedLocationFilter => _selectedLocationFilter;
  String get selectedDateFilter => _selectedDateFilter;
  String get selectedTypeFilter => _selectedTypeFilter;
  String get sortBy => _sortBy;
  List<EventModel> get events => _events;

  EventModel? get featuredEvent {
    if (_events.isEmpty) return null;
    return _events.firstWhere((e) => e.isFeatured, orElse: () => _events.first);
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

  void toggleBookmark(String eventId) {
    final idx = _events.indexWhere((e) => e.eventId == eventId);
    if (idx == -1) return;
    _events[idx].isBookmarked = !_events[idx].isBookmarked;
    notifyListeners();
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

  /// Events matching the Discover screen's search query and category chip.
  List<EventModel> get discoverEvents {
    return _events.where((e) {
      if (!_matchesSearch(e)) return false;
      if (_selectedCategory == 'This week') return e.isThisWeek;
      if (_selectedCategory == 'Concerts' || _selectedCategory == 'Festivals') {
        return e.category.toLowerCase() == _selectedCategory.toLowerCase();
      }
      return true;
    }).toList();
  }

  EventModel? get discoverFeaturedEvent {
    final matches = discoverEvents.where((e) => e.isFeatured);
    return matches.isNotEmpty ? matches.first : null;
  }

  List<EventModel> get discoverUpcomingEvents {
    return discoverEvents.where((e) => !e.isFeatured).toList();
  }

  /// Events matching the Upcoming screen's dropdowns, search query, and sort order.
  List<EventModel> get filteredEvents {
    var list = _events.where((e) {
      if (_selectedLocationFilter != 'All' &&
          e.location.toLowerCase() != _selectedLocationFilter.toLowerCase()) {
        return false;
      }

      if (_selectedDateFilter == 'Today') {
        if (e.eventId != 'evt_1') return false;
      } else if (_selectedDateFilter == 'This week') {
        if (!e.isThisWeek) return false;
      } else if (_selectedDateFilter == 'This month') {
        if (e.monthGroup.toLowerCase() != 'october') return false;
      }

      if (_selectedTypeFilter != 'All types' &&
          e.category.toLowerCase() != _selectedTypeFilter.toLowerCase()) {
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
