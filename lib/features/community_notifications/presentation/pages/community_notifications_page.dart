import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:viva/core/constants/colors.dart';
import 'package:viva/features/community_notifications/presentation/providers/community_notification_provider.dart';
import 'package:viva/features/community_notifications/presentation/widgets/notification_card.dart';
import 'package:viva/features/community_notifications/presentation/widgets/notification_filter_chip.dart';
import 'package:viva/features/community_notifications/presentation/pages/community_alert_detail_page.dart';

class CommunityNotificationsPage extends StatelessWidget {
  const CommunityNotificationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: Provider.of<CommunityNotificationProvider>(context, listen: false),
      child: const _CommunityNotificationsView(),
    );
  }
}

class _CommunityNotificationsView extends StatelessWidget {
  const _CommunityNotificationsView();

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<CommunityNotificationProvider>(context);
    final filteredList = provider.filteredNotifications;

    final todayList = filteredList.where((n) => n.isToday).toList();
    final earlierList = filteredList.where((n) => !n.isToday).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.searchBackground,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.searchBorder),
                          ),
                          child: const Icon(Icons.arrow_back, color: Colors.white, size: 20),
                        ),
                      ),
                      const SizedBox(width: 16),
                      const Text(
                        'Notifications',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  GestureDetector(
                    onTap: () => provider.markAllAsRead(),
                    child: const Text(
                      '✓ Mark all as read',
                      style: TextStyle(
                        color: AppColors.accentCyan,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Section Title & Subtitle
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    'Community activity',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Mentions, replies, and more',
                    style: TextStyle(
                      color: AppColors.secondaryText,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Filter Chips
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Row(
                children: [
                  NotificationFilterChip(
                    label: 'All',
                    isSelected: provider.selectedFilter == 'All',
                    onTap: () => provider.setFilter('All'),
                  ),
                  const SizedBox(width: 10),
                  NotificationFilterChip(
                    label: 'Unread',
                    isSelected: provider.selectedFilter == 'Unread',
                    unreadCount: provider.unreadCount,
                    onTap: () => provider.setFilter('Unread'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Notifications List
            Expanded(
              child: filteredList.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: const [
                          Icon(Icons.notifications_off_outlined, color: AppColors.secondaryText, size: 48),
                          SizedBox(height: 12),
                          Text(
                            'No notifications',
                            style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'You are all caught up!',
                            style: TextStyle(color: AppColors.secondaryText, fontSize: 13),
                          ),
                        ],
                      ),
                    )
                  : ListView(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.symmetric(horizontal: 20.0),
                      children: [
                        if (todayList.isNotEmpty) ...[
                          const Text(
                            'Today',
                            style: TextStyle(
                              color: AppColors.secondaryText,
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.5,
                            ),
                          ),
                          const SizedBox(height: 10),
                          ...todayList.map((notification) => NotificationCard(
                                notification: notification,
                                onTap: () {
                                  provider.markAsRead(notification.id);
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => CommunityAlertDetailPage(notification: notification),
                                    ),
                                  );
                                },
                              )),
                          const SizedBox(height: 16),
                        ],
                        if (earlierList.isNotEmpty) ...[
                          const Text(
                            'Earlier',
                            style: TextStyle(
                              color: AppColors.secondaryText,
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.5,
                            ),
                          ),
                          const SizedBox(height: 10),
                          ...earlierList.map((notification) => NotificationCard(
                                notification: notification,
                                onTap: () {
                                  provider.markAsRead(notification.id);
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => CommunityAlertDetailPage(notification: notification),
                                    ),
                                  );
                                },
                              )),
                        ],
                        const SizedBox(height: 30),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
