import 'package:flutter/material.dart';
import 'package:viva/core/constants/app_assets.dart';
import 'package:viva/features/events/data/models/event_model.dart';

/// State provider for Artist Add Event & Event Preview feature (US38).
class ArtistEventProvider extends ChangeNotifier {
  String _eventTitle = 'Luna Rae — Live in Kathmandu';
  String _eventType = 'Concert';
  DateTime _eventDate = DateTime(2026, 10, 18);
  TimeOfDay _startTime = const TimeOfDay(hour: 19, minute: 0); // 7:00 PM
  TimeOfDay _endTime = const TimeOfDay(hour: 21, minute: 0); // 9:00 PM
  String _description = 'Luna Rae takes the stage in Kathmandu. Head to Hyatt Regency for an evening of live music.';
  String _venue = 'Hyatt Regency, Kathmandu';
  String _ticketType = 'Paid';
  double _ticketPrice = 2500.0;
  int _capacity = 300;
  String _bookingUrl = 'https://tickets.example.com/luna-rae';
  String? _coverImagePath = AppAssets.lanaDelRey;
  bool _isPublished = false;
  DateTime? _draftSavedAt;
  bool _isSubmitting = false;

  final List<EventModel> _draftEvents = [];

  // Getters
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
  List<EventModel> get draftEvents => List.unmodifiable(_draftEvents);

  String get formattedDate {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${_eventDate.day} ${months[_eventDate.month - 1]} ${_eventDate.year}';
  }

  String get shortDate {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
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

  void saveDraft() {
    _draftSavedAt = DateTime.now();
    final event = buildEventModel(status: 'Draft Saved');
    if (!_draftEvents.any((e) => e.eventId == event.eventId)) {
      _draftEvents.add(event);
    }
    notifyListeners();
  }

  Future<EventModel> publishEvent() async {
    _isSubmitting = true;
    notifyListeners();
    await Future.delayed(const Duration(milliseconds: 600));
    _isPublished = true;
    _isSubmitting = false;
    notifyListeners();
    return buildEventModel(status: 'Tickets Available');
  }

  EventModel buildEventModel({String status = 'Tickets Available'}) {
    return EventModel(
      eventId: 'evt_${DateTime.now().millisecondsSinceEpoch}',
      eventName: _eventTitle.trim().isEmpty ? 'Untitled Event' : _eventTitle.trim(),
      artistName: 'Luna Rae',
      eventImage: _coverImagePath ?? AppAssets.lanaDelRey,
      eventDate: shortDate,
      eventTime: formattedStartTime,
      endTime: formattedEndTime,
      venue: _venue.trim().isEmpty ? 'TBD' : _venue.trim(),
      location: 'Kathmandu',
      category: _eventType,
      description: _description.trim(),
      ticketPrice: _ticketType == 'Free' ? 0.0 : _ticketPrice,
      isFeatured: true,
      monthGroup: 'October',
      ticketUrl: _bookingUrl.trim().isEmpty ? 'https://viva.music/tickets/checkout' : _bookingUrl.trim(),
      availabilityStatus: status,
    );
  }

  void populateFromEvent(EventModel event) {
    _eventTitle = event.eventName;
    _eventType = event.category;
    _description = event.description;
    _venue = event.venue;
    _ticketPrice = event.ticketPrice;
    _ticketType = event.ticketPrice > 0 ? 'Paid' : 'Free';
    _bookingUrl = event.ticketUrl;
    _coverImagePath = event.eventImage;
    notifyListeners();
  }
}
