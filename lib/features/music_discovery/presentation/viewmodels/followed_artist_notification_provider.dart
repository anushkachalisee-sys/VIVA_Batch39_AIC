import 'package:flutter/material.dart';
import '../../data/models/followed_artist_notification_model.dart';

class FollowedArtistNotificationProvider extends ChangeNotifier {
  final List<FollowedArtistNotificationModel> _notifications =
      List.from(FollowedArtistNotificationModel.sampleNotifications);

  String _selectedFilter = 'All';

  List<FollowedArtistNotificationModel> get notifications =>
      List.unmodifiable(_notifications);

  String get selectedFilter => _selectedFilter;

  int get unreadCount => _notifications.where((n) => !n.isRead).length;

  int get readCount => _notifications.where((n) => n.isRead).length;

  int get totalCount => _notifications.length;

  List<FollowedArtistNotificationModel> get filteredNotifications {
    if (_selectedFilter == 'Unread') {
      return _notifications.where((n) => !n.isRead).toList();
    } else if (_selectedFilter == 'Read') {
      return _notifications.where((n) => n.isRead).toList();
    }
    return List.unmodifiable(_notifications);
  }

  void setFilter(String filter) {
    if (_selectedFilter != filter) {
      _selectedFilter = filter;
      notifyListeners();
    }
  }

  void markAsRead(String id) {
    final index = _notifications.indexWhere((n) => n.id == id);
    if (index != -1 && !_notifications[index].isRead) {
      _notifications[index].isRead = true;
      notifyListeners();
    }
  }

  void markAllAsRead() {
    bool updated = false;
    for (var n in _notifications) {
      if (!n.isRead) {
        n.isRead = true;
        updated = true;
      }
    }
    if (updated) {
      notifyListeners();
    }
  }

  void addNotification(FollowedArtistNotificationModel notification) {
    _notifications.insert(0, notification);
    notifyListeners();
  }
}
