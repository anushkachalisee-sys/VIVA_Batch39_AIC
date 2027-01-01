import 'package:cloud_firestore/cloud_firestore.dart';

class EventModel {
  static const String statusPublished = 'published';
  static const String statusCancelled = 'cancelled';
  static const String statusDraft = 'draft';
  static const String legacyPlaceholderTicketUrl =
      'https://viva.music/tickets/checkout';

  final String eventId;
  final String artistId;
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
  final List<String> genres;
  final String description;
  final double ticketPrice;
  final int capacity;
  final bool isFeatured;
  bool isBookmarked;
  final String monthGroup; // 'October', 'November', 'December', etc.
  final bool isThisWeek;
  final String ticketUrl;
  final String availabilityStatus;
  final String status;
  final bool isDraft;
  final DateTime? eventDateTime;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  bool isReminderEnabled;
  String reminderTiming;

  EventModel({
    required this.eventId,
    this.artistId = '',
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
    this.genres = const <String>[],
    required this.description,
    required this.ticketPrice,
    this.capacity = 0,
    this.isFeatured = false,
    this.isBookmarked = false,
    required this.monthGroup,
    this.isThisWeek = false,
    this.ticketUrl = '',
    this.availabilityStatus = 'Tickets Available',

    String? status,
    this.isDraft = false,
    this.eventDateTime,
    this.createdAt,
    this.updatedAt,
    this.isReminderEnabled = true,
    this.reminderTiming = '1 hour before',
  }) : status = _resolveStatus(
          rawStatus: status,
          isDraft: isDraft,
          availabilityStatus: availabilityStatus,
        );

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
      case 'concert':
      case 'concerts':
        return 'LIVE CONCERT';
      case 'festival':
      case 'festivals':
        return 'MUSIC FESTIVAL';
      default:
        return 'LIVE MUSIC';
    }
  }

  /// Whether this event has been cancelled.
  ///
  /// Distinct from ticket availability such as `'Sold Out'`.
  bool get isCancelled =>
      _isCancelledString(status) || _isCancelledString(availabilityStatus);

  /// Whether [url] matches the legacy placeholder ticket checkout URL.
  static bool isPlaceholderTicketUrl(String? url) {
    if (url == null) return false;
    final normalized = url.trim().toLowerCase();
    if (normalized.isEmpty) return false;
    return normalized == legacyPlaceholderTicketUrl ||
        normalized == '$legacyPlaceholderTicketUrl/';
  }

  /// Whether this event has a non-empty, non-placeholder ticket URL.
  bool get hasTicketUrl =>
      ticketUrl.trim().isNotEmpty && !isPlaceholderTicketUrl(ticketUrl);

  /// Whether this event is upcoming relative to [now].
  ///
  /// Uses [eventDateTime] when available, or falls back to parsing [eventDate]
  /// against [now.year] when no explicit year is present.
  bool isUpcoming(DateTime now) {
    if (eventDateTime != null) {
      return !eventDateTime!.isBefore(now);
    }
    final parsedDate = _parseEventDateLabel(
      eventDate,
      fallbackYear: now.year,
    );
    if (parsedDate == null) return false;
    final today = DateTime(now.year, now.month, now.day);
    return !parsedDate.isBefore(today);
  }

  /// Parses [eventDate] into a sortable [DateTime] for chronological ordering.
  DateTime get sortableDate {
    if (eventDateTime != null) {
      return eventDateTime!;
    }
    final currentYear = DateTime.now().year;
    return _parseEventDateLabel(eventDate, fallbackYear: currentYear) ??
        DateTime(currentYear, 1, 1);
  }

  static String formatPrice(double price) {
    final intVal = price.toInt();
    if (intVal >= 1000) {
      final s = intVal.toString();
      return 'NPR ${s.substring(0, s.length - 3)},${s.substring(s.length - 3)}';
    }
    return 'NPR $intVal';
  }

  static const Object _unset = Object();

  EventModel copyWith({
    String? eventId,
    String? artistId,
    String? eventName,
    String? artistName,
    String? eventImage,
    String? eventDate,
    String? eventTime,
    String? endTime,
    String? venue,
    String? address,
    String? location,
    String? category,
    List<String>? genres,
    String? description,
    double? ticketPrice,
    int? capacity,
    bool? isFeatured,
    bool? isBookmarked,
    String? monthGroup,
    bool? isThisWeek,
    String? ticketUrl,
    String? availabilityStatus,
    String? status,
    bool? isDraft,
    Object? eventDateTime = _unset,
    Object? createdAt = _unset,
    Object? updatedAt = _unset,
    bool? isReminderEnabled,
    String? reminderTiming,
  }) {
    final nextIsDraft = isDraft ?? this.isDraft;
    final String nextStatus;
    if (status != null) {
      nextStatus = status;
    } else if (isDraft != null &&
        (this.status == statusDraft || this.status == statusPublished)) {
      nextStatus = nextIsDraft ? statusDraft : statusPublished;
    } else {
      nextStatus = this.status;
    }

    return EventModel(
      eventId: eventId ?? this.eventId,
      artistId: artistId ?? this.artistId,
      eventName: eventName ?? this.eventName,
      artistName: artistName ?? this.artistName,
      eventImage: eventImage ?? this.eventImage,
      eventDate: eventDate ?? this.eventDate,
      eventTime: eventTime ?? this.eventTime,
      endTime: endTime ?? this.endTime,
      venue: venue ?? this.venue,
      address: address ?? this.address,
      location: location ?? this.location,
      category: category ?? this.category,
      genres: genres ?? this.genres,
      description: description ?? this.description,
      ticketPrice: ticketPrice ?? this.ticketPrice,
      capacity: capacity ?? this.capacity,
      isFeatured: isFeatured ?? this.isFeatured,
      isBookmarked: isBookmarked ?? this.isBookmarked,
      monthGroup: monthGroup ?? this.monthGroup,
      isThisWeek: isThisWeek ?? this.isThisWeek,
      ticketUrl: ticketUrl ?? this.ticketUrl,
      availabilityStatus: availabilityStatus ?? this.availabilityStatus,
      status: nextStatus,
      isDraft: nextIsDraft,
      eventDateTime: identical(eventDateTime, _unset)
          ? this.eventDateTime
          : eventDateTime as DateTime?,
      createdAt: identical(createdAt, _unset)
          ? this.createdAt
          : createdAt as DateTime?,
      updatedAt: identical(updatedAt, _unset)
          ? this.updatedAt
          : updatedAt as DateTime?,
      isReminderEnabled: isReminderEnabled ?? this.isReminderEnabled,
      reminderTiming: reminderTiming ?? this.reminderTiming,
    );
  }

  Map<String, dynamic> toJson() => {
        'eventId': eventId,
        'artistId': artistId,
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
        'genres': List<String>.from(genres),
        'description': description,
        'ticketPrice': ticketPrice,
        'capacity': capacity,
        'isFeatured': isFeatured,
        'isBookmarked': isBookmarked,
        'monthGroup': monthGroup,
        'isThisWeek': isThisWeek,
        'ticketUrl': ticketUrl,
        'availabilityStatus': availabilityStatus,

        'status': status,
        'isDraft': isDraft,
        if (eventDateTime != null)
          'eventDateTime': eventDateTime!.toIso8601String(),
        if (createdAt != null) 'createdAt': createdAt!.toIso8601String(),
        if (updatedAt != null) 'updatedAt': updatedAt!.toIso8601String(),
        'isReminderEnabled': isReminderEnabled,
        'reminderTiming': reminderTiming,
      };

  /// Serializes this model into a Cloud Firestore `events/{eventId}` document.
  ///
  /// Includes compatibility keys (`title`, `date`, `dateTimeLabel`,
  /// `ticketStatus`) consumed by `ArtistViewProfileModel` and `SearchResultModel`.
  Map<String, dynamic> toFirestore() {
    final canonicalDate = eventDateTime ?? sortableDate;
    return {
      'eventId': eventId,
      'artistId': artistId,
      'artistName': artistName,
      'eventName': eventName,
      'title': eventName,
      'description': description,
      'category': category,
      'genres': List<String>.from(genres),
      'eventImage': eventImage,
      'eventDate': eventDate,
      'date': Timestamp.fromDate(canonicalDate),
      'eventTime': eventTime,
      'endTime': endTime,
      'dateTimeLabel': '$eventDate • $eventTime',
      'monthGroup': monthGroup,
      'venue': venue,
      'address': address,
      'location': location,
      'ticketPrice': ticketPrice,
      'capacity': capacity,
      'ticketUrl': ticketUrl,
      'availabilityStatus': availabilityStatus,
      'ticketStatus': availabilityStatus,
      'status': status,
      'isFeatured': isFeatured,
      'isThisWeek': isThisWeek,
      'isDraft': isDraft,
      'createdAt': createdAt != null
          ? Timestamp.fromDate(createdAt!)
          : FieldValue.serverTimestamp(),
      'updatedAt': updatedAt != null
          ? Timestamp.fromDate(updatedAt!)
          : FieldValue.serverTimestamp(),
      'isReminderEnabled': isReminderEnabled,
      'reminderTiming': reminderTiming,
    };
  }

  factory EventModel.fromJson(Map<String, dynamic> json) =>
      EventModel.fromMap(json);

  factory EventModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc, {
    bool isBookmarked = false,
  }) {
    final data = doc.data() ?? const <String, dynamic>{};
    return EventModel.fromMap(
      data,
      documentId: doc.id,
      isBookmarked: isBookmarked,
    );
  }

  factory EventModel.fromMap(
    Map<String, dynamic> map, {
    String? documentId,
    bool? isBookmarked,
  }) {
    final parsedDateTime = _parseDateTime(
      map['eventDateTime'] ?? map['date'],
    );
    final rawEventDate = map['eventDate']?.toString().trim() ?? '';
    final resolvedEventDate = rawEventDate.isNotEmpty
        ? rawEventDate
        : (parsedDateTime != null
            ? '${parsedDateTime.day.toString().padLeft(2, '0')} ${_monthShort(parsedDateTime.month)}'
            : '');
    final rawMonthGroup = map['monthGroup']?.toString().trim() ?? '';
    final resolvedMonthGroup = rawMonthGroup.isNotEmpty
        ? rawMonthGroup
        : (parsedDateTime != null
            ? _monthFull(parsedDateTime.month)
            : 'October');

    final isDraftValue = map['isDraft'] == true;
    final resolvedAvailability = _firstNonEmpty([
          map['availabilityStatus'],
          map['ticketStatus'],
        ]) ??
        'Tickets Available';
    final resolvedStatus = _resolveStatus(
      rawStatus: map['status']?.toString(),
      isDraft: isDraftValue,
      availabilityStatus: resolvedAvailability,
      isCancelledFlag: map['isCancelled'] == true || map['cancelled'] == true,
    );

    return EventModel(
      eventId: (documentId != null && documentId.isNotEmpty)
          ? documentId
          : (map['eventId']?.toString() ?? ''),
      artistId: map['artistId']?.toString() ?? '',
      eventName: _firstNonEmpty([
            map['eventName'],
            map['title'],
            map['name'],
          ]) ??
          '',
      artistName: map['artistName']?.toString() ?? '',
      eventImage: _firstNonEmpty([
            map['eventImage'],
            map['imageUrl'],
            map['coverUrl'],
          ]) ??
          '',
      eventDate: resolvedEventDate,
      eventTime: map['eventTime']?.toString() ?? '',
      endTime: map['endTime']?.toString() ?? '10:00 PM',
      venue: map['venue']?.toString() ?? '',
      address: map['address']?.toString() ?? 'Tripureshwor, Kathmandu, Nepal',
      location: map['location']?.toString() ?? 'Kathmandu',
      category: map['category']?.toString() ?? 'Live music',
      genres: _parseGenres(map['genres'] ?? map['genre']),
      description: map['description']?.toString() ?? '',
      ticketPrice: _parseDouble(map['ticketPrice'], fallback: 15.0),
      capacity: _parseInt(map['capacity']),
      isFeatured: map['isFeatured'] == true,
      isBookmarked: isBookmarked ?? (map['isBookmarked'] == true),
      monthGroup: resolvedMonthGroup,
      isThisWeek: map['isThisWeek'] == true,
      ticketUrl: _normalizeTicketUrl(map['ticketUrl']),
      availabilityStatus: resolvedAvailability,
      status: resolvedStatus,
      isDraft: isDraftValue,
      eventDateTime: parsedDateTime,
      createdAt: _parseDateTime(map['createdAt']),
      updatedAt: _parseDateTime(map['updatedAt']),
      isReminderEnabled: map['isReminderEnabled'] ?? true,
      reminderTiming: map['reminderTiming'] ?? '1 hour before',
    );
  }

  static String _normalizeTicketUrl(dynamic value) {
    final raw = value?.toString().trim() ?? '';
    if (raw.isEmpty || isPlaceholderTicketUrl(raw)) {
      return '';
    }
    return raw;
  }

  static List<String> _parseGenres(dynamic value) {
    if (value == null) return const <String>[];
    if (value is Iterable) {
      return value
          .where((item) => item != null)
          .map((item) => item.toString().trim())
          .where((item) => item.isNotEmpty)
          .toList();
    }
    if (value is String) {
      final trimmed = value.trim();
      if (trimmed.isEmpty) return const <String>[];
      return trimmed
          .split(',')
          .map((part) => part.trim())
          .where((part) => part.isNotEmpty)
          .toList();
    }
    return const <String>[];
  }

  static bool _isCancelledString(String? value) {
    if (value == null) return false;
    final normalized = value.trim().toLowerCase();
    return normalized == statusCancelled || normalized == 'canceled';
  }

  static String _resolveStatus({
    String? rawStatus,
    required bool isDraft,
    String? availabilityStatus,
    bool isCancelledFlag = false,
  }) {
    if (isCancelledFlag || _isCancelledString(rawStatus)) {
      return statusCancelled;
    }
    if (_isCancelledString(availabilityStatus)) {
      return statusCancelled;
    }
    final normalized = rawStatus?.trim().toLowerCase() ?? '';
    if (normalized == statusPublished || normalized == statusDraft) {
      return normalized;
    }
    return isDraft ? statusDraft : statusPublished;
  }

  static DateTime? _parseEventDateLabel(
    String rawDate, {
    required int fallbackYear,
  }) {
    final trimmed = rawDate.trim();
    if (trimmed.isEmpty) return null;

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

    final parts = trimmed.split(RegExp(r'\s+'));
    if (parts.length < 2) return null;

    final day = int.tryParse(parts[0]);
    if (day == null || day < 1 || day > 31) return null;

    final monthKey = parts[1].toLowerCase();
    final month =
        months[monthKey.length >= 3 ? monthKey.substring(0, 3) : monthKey];
    if (month == null) return null;

    final explicitYear = parts.length > 2 ? int.tryParse(parts[2]) : null;
    final year = explicitYear ?? fallbackYear;
    return DateTime(year, month, day);
  }

  static DateTime? _parseDateTime(dynamic value) {
    if (value == null) return null;
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    if (value is String && value.trim().isNotEmpty) {
      return DateTime.tryParse(value.trim());
    }
    return null;
  }

  static double _parseDouble(dynamic value, {double fallback = 0.0}) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value.trim()) ?? fallback;
    return fallback;
  }

  static int _parseInt(dynamic value, {int fallback = 0}) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value.trim()) ?? fallback;
    return fallback;
  }

  static String? _firstNonEmpty(List<dynamic> candidates) {
    for (final candidate in candidates) {
      final str = candidate?.toString().trim();
      if (str != null && str.isNotEmpty) {
        return str;
      }
    }
    return null;
  }

  static String _monthShort(int month) {
    const names = [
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
    return names[(month - 1).clamp(0, 11)];
  }

  static String _monthFull(int month) {
    const names = [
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
    return names[(month - 1).clamp(0, 11)];
  }
}
