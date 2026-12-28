import 'package:cloud_firestore/cloud_firestore.dart';

class EventModel {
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
  final String description;
  final double ticketPrice;
  final int capacity;
  final bool isFeatured;
  bool isBookmarked;
  final String monthGroup; // 'October', 'November', 'December', etc.
  final bool isThisWeek;
  final String ticketUrl;
  final String availabilityStatus;
  final bool isDraft;
  final DateTime? eventDateTime;
  final DateTime? createdAt;
  final DateTime? updatedAt;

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
    required this.description,
    required this.ticketPrice,
    this.capacity = 0,
    this.isFeatured = false,
    this.isBookmarked = false,
    required this.monthGroup,
    this.isThisWeek = false,
    this.ticketUrl = 'https://viva.music/tickets/checkout',
    this.availabilityStatus = 'Tickets Available',
    this.isDraft = false,
    this.eventDateTime,
    this.createdAt,
    this.updatedAt,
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

  /// Parses [eventDate] into a sortable [DateTime] for chronological ordering.
  DateTime get sortableDate {
    if (eventDateTime != null) {
      return eventDateTime!;
    }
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
    final month =
        months[monthKey.length >= 3 ? monthKey.substring(0, 3) : monthKey] ?? 10;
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
    String? description,
    double? ticketPrice,
    int? capacity,
    bool? isFeatured,
    bool? isBookmarked,
    String? monthGroup,
    bool? isThisWeek,
    String? ticketUrl,
    String? availabilityStatus,
    bool? isDraft,
    Object? eventDateTime = _unset,
    Object? createdAt = _unset,
    Object? updatedAt = _unset,
  }) {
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
      description: description ?? this.description,
      ticketPrice: ticketPrice ?? this.ticketPrice,
      capacity: capacity ?? this.capacity,
      isFeatured: isFeatured ?? this.isFeatured,
      isBookmarked: isBookmarked ?? this.isBookmarked,
      monthGroup: monthGroup ?? this.monthGroup,
      isThisWeek: isThisWeek ?? this.isThisWeek,
      ticketUrl: ticketUrl ?? this.ticketUrl,
      availabilityStatus: availabilityStatus ?? this.availabilityStatus,
      isDraft: isDraft ?? this.isDraft,
      eventDateTime: identical(eventDateTime, _unset)
          ? this.eventDateTime
          : eventDateTime as DateTime?,
      createdAt: identical(createdAt, _unset)
          ? this.createdAt
          : createdAt as DateTime?,
      updatedAt: identical(updatedAt, _unset)
          ? this.updatedAt
          : updatedAt as DateTime?,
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
        'description': description,
        'ticketPrice': ticketPrice,
        'capacity': capacity,
        'isFeatured': isFeatured,
        'isBookmarked': isBookmarked,
        'monthGroup': monthGroup,
        'isThisWeek': isThisWeek,
        'ticketUrl': ticketUrl,
        'availabilityStatus': availabilityStatus,
        'isDraft': isDraft,
        if (eventDateTime != null)
          'eventDateTime': eventDateTime!.toIso8601String(),
        if (createdAt != null) 'createdAt': createdAt!.toIso8601String(),
        if (updatedAt != null) 'updatedAt': updatedAt!.toIso8601String(),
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
      'isFeatured': isFeatured,
      'isThisWeek': isThisWeek,
      'isDraft': isDraft,
      'createdAt': createdAt != null
          ? Timestamp.fromDate(createdAt!)
          : FieldValue.serverTimestamp(),
      'updatedAt': updatedAt != null
          ? Timestamp.fromDate(updatedAt!)
          : FieldValue.serverTimestamp(),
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
      description: map['description']?.toString() ?? '',
      ticketPrice: _parseDouble(map['ticketPrice'], fallback: 15.0),
      capacity: _parseInt(map['capacity']),
      isFeatured: map['isFeatured'] == true,
      isBookmarked: isBookmarked ?? (map['isBookmarked'] == true),
      monthGroup: resolvedMonthGroup,
      isThisWeek: map['isThisWeek'] == true,
      ticketUrl:
          map['ticketUrl']?.toString() ?? 'https://viva.music/tickets/checkout',
      availabilityStatus: _firstNonEmpty([
            map['availabilityStatus'],
            map['ticketStatus'],
            map['status'],
          ]) ??
          'Tickets Available',
      isDraft: map['isDraft'] == true,
      eventDateTime: parsedDateTime,
      createdAt: _parseDateTime(map['createdAt']),
      updatedAt: _parseDateTime(map['updatedAt']),
    );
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
