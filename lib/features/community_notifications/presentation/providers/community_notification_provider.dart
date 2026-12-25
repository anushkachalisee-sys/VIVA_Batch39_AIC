import 'package:flutter/foundation.dart';
import 'package:viva/features/community_notifications/data/models/community_notification_model.dart';

class CommunityNotificationProvider extends ChangeNotifier {
  String _selectedFilter = 'All'; // 'All', 'Unread'
  bool _isInAppAlertDismissed = false;

  final List<CommunityNotificationModel> _notifications =
      CommunityNotificationModel.dummyNotifications;

  String get selectedFilter => _selectedFilter;
  bool get isInAppAlertDismissed => _isInAppAlertDismissed;
  List<CommunityNotificationModel> get notifications => _notifications;

  int get unreadCount => _notifications.where((n) => !n.isRead).length;

  List<CommunityNotificationModel> get filteredNotifications {
    if (_selectedFilter == 'Unread') {
      return _notifications.where((n) => !n.isRead).toList();
    }
    return _notifications;
  }

  CommunityNotificationModel? get inAppAlertNotification {
    if (_isInAppAlertDismissed) return null;
    try {
      return _notifications.firstWhere(
        (n) => !n.isRead && (n.type == CommunityNotificationType.mention || n.type == CommunityNotificationType.reply),
      );
    } catch (_) {
      return null;
    }
  }

  void setFilter(String filter) {
    _selectedFilter = filter;
    notifyListeners();
  }

  void markAsRead(String id) {
    final index = _notifications.indexWhere((n) => n.id == id);
    if (index != -1 && !_notifications[index].isRead) {
      _notifications[index].isRead = true;
      notifyListeners();
    }
  }

  void markAllAsRead() {
    for (var n in _notifications) {
      n.isRead = true;
    }
    notifyListeners();
  }

  void dismissInAppAlert() {
    _isInAppAlertDismissed = true;
    notifyListeners();
  }

  void addNotification(CommunityNotificationModel notification) {
    _notifications.insert(0, notification);
    _isInAppAlertDismissed = false; // reset dismissal on new alert
    notifyListeners();
  }
}
