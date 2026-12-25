class EventModel {
  final String eventId;
  final String eventName;
  final String artistName;
  final String eventImage;
  final String eventDate;
  final String eventTime;
  final String endTime;
  final String venue;
  final String address;
  final String location;
  final String category; // 'Concerts', 'Festivals', 'Live music'
  final String description;
  final double ticketPrice;
  final bool isFeatured;
  bool isBookmarked;
  final String monthGroup; // 'October', 'November', 'December', etc.
  final bool isThisWeek;
  final String ticketUrl;
  final String availabilityStatus;
  bool isReminderEnabled;
  String reminderTiming;

  EventModel({
    required this.eventId,
    required this.eventName,
    required this.artistName,
    required this.eventImage,
    required this.eventDate,
    required this.eventTime,
    this.endTime = '10:00 PM',
    required this.venue,
    this.address = 'Tripureshwor, Kathmandu, Nepal',
    required this.location,
    required this.category,
    required this.description,
    required this.ticketPrice,
    this.isFeatured = false,
    this.isBookmarked = false,
    required this.monthGroup,
    this.isThisWeek = false,
    this.ticketUrl = 'https://viva.music/tickets/checkout',
    this.availabilityStatus = 'Tickets Available',
    this.isReminderEnabled = true,
    this.reminderTiming = '1 hour before',
  });

  /// Returns the day part of [eventDate] (e.g. '18' from '18 Oct').
  String get shortDay {
    final parts = eventDate.trim().split(RegExp(r'\s+'));
    return parts.isNotEmpty ? parts.first : eventDate;
  }

  /// Returns the uppercase month abbreviation of [eventDate] (e.g. 'OCT').
  String get shortMonth {
    final parts = eventDate.trim().split(RegExp(r'\s+'));
    return parts.length > 1 ? parts[1].toUpperCase() : '';
  }

  /// Returns a detail-page eyebrow badge label matching the event category.
  String get detailCategoryBadge {
    switch (category.toLowerCase()) {
      case 'concerts':
        return 'LIVE CONCERT';
      case 'festivals':
        return 'MUSIC FESTIVAL';
      default:
        return 'LIVE MUSIC';
    }
  }

  /// Parses [eventDate] into a sortable [DateTime] for chronological ordering.
  DateTime get sortableDate {
    const months = {
      'jan': 1,
      'feb': 2,
      'mar': 3,
      'apr': 4,
      'may': 5,
      'jun': 6,
      'jul': 7,
      'aug': 8,
      'sep': 9,
      'oct': 10,
      'nov': 11,
      'dec': 12,
    };
    final parts = eventDate.trim().split(RegExp(r'\s+'));
    final day = parts.isNotEmpty ? int.tryParse(parts[0]) ?? 1 : 1;
    final monthKey = parts.length > 1 ? parts[1].toLowerCase() : 'oct';
    final month = months[monthKey.length >= 3 ? monthKey.substring(0, 3) : monthKey] ?? 10;
    return DateTime(2026, month, day);
  }

  static String formatPrice(double price) {
    final intVal = price.toInt();
    if (intVal >= 1000) {
      final s = intVal.toString();
      return 'NPR ${s.substring(0, s.length - 3)},${s.substring(s.length - 3)}';
    }
    return 'NPR $intVal';
  }

  Map<String, dynamic> toJson() => {
        'eventId': eventId,
        'eventName': eventName,
        'artistName': artistName,
        'eventImage': eventImage,
        'eventDate': eventDate,
        'eventTime': eventTime,
        'endTime': endTime,
        'venue': venue,
        'address': address,
        'location': location,
        'category': category,
        'description': description,
        'ticketPrice': ticketPrice,
        'isFeatured': isFeatured,
        'isBookmarked': isBookmarked,
        'monthGroup': monthGroup,
        'ticketUrl': ticketUrl,
        'availabilityStatus': availabilityStatus,
        'isReminderEnabled': isReminderEnabled,
        'reminderTiming': reminderTiming,
      };

  factory EventModel.fromJson(Map<String, dynamic> json) => EventModel(
        eventId: json['eventId'] ?? '',
        eventName: json['eventName'] ?? '',
        artistName: json['artistName'] ?? '',
        eventImage: json['eventImage'] ?? '',
        eventDate: json['eventDate'] ?? '',
        eventTime: json['eventTime'] ?? '',
        endTime: json['endTime'] ?? '10:00 PM',
        venue: json['venue'] ?? '',
        address: json['address'] ?? 'Tripureshwor, Kathmandu, Nepal',
        location: json['location'] ?? 'Kathmandu',
        category: json['category'] ?? 'Live music',
        description: json['description'] ?? '',
        ticketPrice: (json['ticketPrice'] ?? 15.0).toDouble(),
        isFeatured: json['isFeatured'] ?? false,
        isBookmarked: json['isBookmarked'] ?? false,
        monthGroup: json['monthGroup'] ?? 'October',
        ticketUrl: json['ticketUrl'] ?? 'https://viva.music/tickets/checkout',
        availabilityStatus: json['availabilityStatus'] ?? 'Tickets Available',
        isReminderEnabled: json['isReminderEnabled'] ?? true,
        reminderTiming: json['reminderTiming'] ?? '1 hour before',
      );
}
