import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:viva/app/routes/app_routes.dart';
import 'package:viva/core/constants/colors.dart';
import '../viewmodels/followed_artist_notification_provider.dart';
import '../widgets/followed_artist_notification_card.dart';

class FollowedArtistNotificationsScreen extends StatelessWidget {
  const FollowedArtistNotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const _FollowedArtistNotificationsView();
  }
}

class _FollowedArtistNotificationsView extends StatelessWidget {
  const _FollowedArtistNotificationsView();

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<FollowedArtistNotificationProvider>(context);
    final filteredList = provider.filteredNotifications;

    final todayList = filteredList.where((n) => n.isToday).toList();
    final earlierList = filteredList.where((n) => !n.isToday).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. App Bar Header
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 20.0, vertical: 14.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      // Back Button
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: AppColors.searchBackground,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.searchBorder),
                        ),
                        child: IconButton(
                          padding: EdgeInsets.zero,
                          icon: const Icon(Icons.arrow_back_ios_new,
                              size: 16, color: Colors.white),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ),
                      const SizedBox(width: 14),

                      // Bell Icon with Dynamic Unread Badge & Title
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: const BoxDecoration(
                              gradient: AppColors.primaryGradient,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.notifications_active_rounded,
                              size: 18,
                              color: Colors.white,
                            ),
                          ),
                          if (provider.unreadCount > 0)
                            Positioned(
                              top: -4,
                              right: -4,
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: const BoxDecoration(
                                  color: AppColors.primaryPink,
                                  shape: BoxShape.circle,
                                ),
                                constraints: const BoxConstraints(
                                  minWidth: 16,
                                  minHeight: 16,
                                ),
                                child: Text(
                                  '${provider.unreadCount}',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(width: 10),

                      const Text(
                        'Notifications',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),

                  // "Mark all as read" Action
                  GestureDetector(
                    onTap: provider.unreadCount > 0
                        ? () {
                            provider.markAllAsRead();
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                backgroundColor: AppColors.searchBackground,
                                behavior: SnackBarBehavior.floating,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  side:
                                      const BorderSide(color: AppColors.cardBorder),
                                ),
                                content: const Text(
                                  'All notifications marked as read',
                                  style: TextStyle(color: Colors.white),
                                ),
                                duration: const Duration(seconds: 1),
                              ),
                            );
                          }
                        : null,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: provider.unreadCount > 0
                            ? AppColors.primaryPurple.withValues(alpha: 0.15)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                        border: provider.unreadCount > 0
                            ? Border.all(
                                color:
                                    AppColors.primaryPurple.withValues(alpha: 0.3))
                            : null,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.done_all_rounded,
                            size: 14,
                            color: provider.unreadCount > 0
                                ? AppColors.accentCyan
                                : AppColors.mutedText,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Mark all as read',
                            style: TextStyle(
                              color: provider.unreadCount > 0
                                  ? AppColors.accentCyan
                                  : AppColors.mutedText,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // 2. Section Subtitle
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    'Followed Artists Activity',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Music releases, upcoming concerts, posts & announcements',
                    style: TextStyle(
                      color: AppColors.secondaryText,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // 3. Filter Options (All, Unread, Read)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                child: Row(
                  children: [
                    _buildFilterChip(
                      context,
                      label: 'All',
                      count: provider.totalCount,
                      isSelected: provider.selectedFilter == 'All',
                      onTap: () => provider.setFilter('All'),
                    ),
                    const SizedBox(width: 8),
                    _buildFilterChip(
                      context,
                      label: 'Unread',
                      count: provider.unreadCount,
                      isSelected: provider.selectedFilter == 'Unread',
                      onTap: () => provider.setFilter('Unread'),
                    ),
                    const SizedBox(width: 8),
                    _buildFilterChip(
                      context,
                      label: 'Read',
                      count: provider.readCount,
                      isSelected: provider.selectedFilter == 'Read',
                      onTap: () => provider.setFilter('Read'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // 4. Notifications Feed List
            Expanded(
              child: filteredList.isEmpty
                  ? _buildEmptyState(provider.selectedFilter)
                  : ListView(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.symmetric(horizontal: 20.0),
                      children: [
                        if (todayList.isNotEmpty) ...[
                          const Padding(
                            padding: EdgeInsets.only(bottom: 8.0, top: 4.0),
                            child: Text(
                              'TODAY',
                              style: TextStyle(
                                color: AppColors.accentCyan,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.8,
                              ),
                            ),
                          ),
                          ...todayList.map(
                            (notif) => FollowedArtistNotificationCard(
                              notification: notif,
                              onTap: () {
                                provider.markAsRead(notif.id);
                                Navigator.pushNamed(
                                  context,
                                  AppRoutes.followedArtistNotificationDetail,
                                  arguments: notif,
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],
                        if (earlierList.isNotEmpty) ...[
                          const Padding(
                            padding: EdgeInsets.only(bottom: 8.0, top: 4.0),
                            child: Text(
                              'EARLIER',
                              style: TextStyle(
                                color: AppColors.secondaryText,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.8,
                              ),
                            ),
                          ),
                          ...earlierList.map(
                            (notif) => FollowedArtistNotificationCard(
                              notification: notif,
                              onTap: () {
                                provider.markAsRead(notif.id);
                                Navigator.pushNamed(
                                  context,
                                  AppRoutes.followedArtistNotificationDetail,
                                  arguments: notif,
                                );
                              },
                            ),
                          ),
                        ],
                        const SizedBox(height: 24),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip(
    BuildContext context, {
    required String label,
    required int count,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          gradient: isSelected ? AppColors.primaryGradient : null,
          color: isSelected ? null : AppColors.unselectedChip,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? AppColors.primaryPink
                : AppColors.unselectedChipBorder,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.primaryPurple.withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : AppColors.secondaryText,
                fontSize: 13,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
              ),
            ),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: isSelected
                    ? Colors.white.withValues(alpha: 0.25)
                    : AppColors.cardBackground,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '$count',
                style: TextStyle(
                  color: isSelected ? Colors.white : AppColors.mutedText,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(String currentFilter) {
    String title;
    String subtitle;
    IconData icon;

    if (currentFilter == 'Unread') {
      title = 'All Caught Up!';
      subtitle = 'You have read all notifications from your followed artists.';
      icon = Icons.mark_email_read_rounded;
    } else if (currentFilter == 'Read') {
      title = 'No Read Notifications';
      subtitle = 'Notifications you have read will be listed here.';
      icon = Icons.drafts_rounded;
    } else {
      title = 'No Notifications';
      subtitle =
          'Follow more artists to receive updates on releases, events, and posts!';
      icon = Icons.notifications_off_outlined;
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppColors.searchBackground,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.cardBorder),
              ),
              child: Icon(
                icon,
                size: 40,
                color: AppColors.secondaryText,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.secondaryText,
                fontSize: 13,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
