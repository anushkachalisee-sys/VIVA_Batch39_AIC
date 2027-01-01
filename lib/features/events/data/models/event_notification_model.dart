class EventNotificationModel {
  final String id;
  final String eventName;
  final String message;
  final String eventDateTime;
  final String receivedTime;
  bool isRead;
  final String? eventId;

  EventNotificationModel({
    required this.id,
    required this.eventName,
    required this.message,
    required this.eventDateTime,
    required this.receivedTime,
    this.isRead = false,
    this.eventId,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'eventName': eventName,
        'message': message,
        'eventDateTime': eventDateTime,
        'receivedTime': receivedTime,
        'isRead': isRead,
        'eventId': eventId,
      };

  factory EventNotificationModel.fromJson(Map<String, dynamic> json) =>
      EventNotificationModel(
        id: json['id'] ?? '',
        eventName: json['eventName'] ?? '',
        message: json['message'] ?? '',
        eventDateTime: json['eventDateTime'] ?? '',
        receivedTime: json['receivedTime'] ?? '',
        isRead: json['isRead'] ?? false,
        eventId: json['eventId'],
      );

  static List<EventNotificationModel> sampleNotifications = [
    EventNotificationModel(
      id: 'notif_1',
      eventName: 'Luna Rae — Live in Kathmandu',
      message: 'Reminder: Luna Rae starts in 1 hour at Hyatt Regency, Kathmandu.',
      eventDateTime: '18 Oct • 7:00 PM',
      receivedTime: '15m ago',
      isRead: false,
      eventId: 'evt_1',
    ),
    EventNotificationModel(
      id: 'notif_2',
      eventName: 'Neon Valley Festival',
      message: 'Tickets booked successfully! Get ready for Neon Valley Festival.',
      eventDateTime: '24 Oct • 4:00 PM',
      receivedTime: '2h ago',
      isRead: false,
      eventId: 'evt_2',
    ),
    EventNotificationModel(
      id: 'notif_3',
      eventName: 'The Wild Hours — Afterglow',
      message: 'Event reminder set for 30 minutes before start time.',
      eventDateTime: '02 Nov • 6:30 PM',
      receivedTime: 'Yesterday',
      isRead: true,
      eventId: 'evt_3',
    ),
  ];
}
