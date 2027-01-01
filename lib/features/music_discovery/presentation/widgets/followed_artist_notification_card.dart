import 'package:flutter/material.dart';
import 'package:viva/core/constants/colors.dart';
import '../../data/models/followed_artist_notification_model.dart';

class FollowedArtistNotificationCard extends StatelessWidget {
  final FollowedArtistNotificationModel notification;
  final VoidCallback onTap;

  const FollowedArtistNotificationCard({
    super.key,
    required this.notification,
    required this.onTap,
  });

  IconData _getCategoryIcon(ArtistNotificationType type) {
    switch (type) {
      case ArtistNotificationType.musicRelease:
        return Icons.music_note_rounded;
      case ArtistNotificationType.event:
        return Icons.confirmation_number_rounded;
      case ArtistNotificationType.newPost:
        return Icons.article_rounded;
      case ArtistNotificationType.announcement:
        return Icons.campaign_rounded;
    }
  }

  Color _getCategoryColor(ArtistNotificationType type) {
    switch (type) {
      case ArtistNotificationType.musicRelease:
        return AppColors.primaryPink;
      case ArtistNotificationType.event:
        return AppColors.accentCyan;
      case ArtistNotificationType.newPost:
        return AppColors.primaryPurple;
      case ArtistNotificationType.announcement:
        return AppColors.accentCoral;
    }
  }

  Widget _buildAvatar(String path, {required double radius}) {
    final trimmed = path.trim();
    final fallback = CircleAvatar(
      radius: radius,
      backgroundColor: AppColors.avatarPurple,
      child: Icon(Icons.person, color: Colors.white, size: radius),
    );

    if (trimmed.isEmpty) {
      return fallback;
    }

    final imageWidget = (trimmed.startsWith('http://') || trimmed.startsWith('https://'))
        ? Image.network(
            trimmed,
            width: radius * 2,
            height: radius * 2,
            fit: BoxFit.cover,
            errorBuilder: (ctx, err, stack) => fallback,
          )
        : Image.asset(
            trimmed,
            width: radius * 2,
            height: radius * 2,
            fit: BoxFit.cover,
            errorBuilder: (ctx, err, stack) => fallback,
          );

    return ClipOval(child: imageWidget);
  }

  @override
  Widget build(BuildContext context) {
    final typeColor = _getCategoryColor(notification.type);
    final typeIcon = _getCategoryIcon(notification.type);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: notification.isRead
            ? AppColors.cardBackground
            : AppColors.searchBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: notification.isRead
              ? AppColors.cardBorder
              : typeColor.withValues(alpha: 0.4),
          width: notification.isRead ? 1.0 : 1.5,
        ),
        boxShadow: notification.isRead
            ? null
            : [
                BoxShadow(
                  color: typeColor.withValues(alpha: 0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(14.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Artist Avatar with Badge
                Stack(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        gradient: notification.isRead
                            ? null
                            : LinearGradient(
                                colors: [typeColor, AppColors.primaryPurple],
                              ),
                        shape: BoxShape.circle,
                        border: notification.isRead
                            ? Border.all(color: AppColors.cardBorder, width: 1)
                            : null,
                      ),
                      child: _buildAvatar(notification.artistAvatar, radius: 24),
                    ),
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: Container(
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          color: typeColor,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.cardBackground,
                            width: 1.5,
                          ),
                        ),
                        child: Icon(
                          typeIcon,
                          size: 10,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 12),

                // Notification Body
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Artist Name & Category Chip
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              notification.artistName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: typeColor.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: typeColor.withValues(alpha: 0.3),
                              ),
                            ),
                            child: Text(
                              notification.categoryLabel,
                              style: TextStyle(
                                color: typeColor,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),

                      // Notification Title
                      Text(
                        notification.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: notification.isRead
                              ? Colors.white.withValues(alpha: 0.9)
                              : Colors.white,
                          fontSize: 13,
                          fontWeight: notification.isRead
                              ? FontWeight.w500
                              : FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),

                      // Message Preview
                      Text(
                        notification.message,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.secondaryText,
                          fontSize: 12,
                          height: 1.3,
                        ),
                      ),
                      const SizedBox(height: 8),

                      // Timestamp & Unread Dot
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.access_time_rounded,
                                size: 12,
                                color: AppColors.mutedText,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                notification.timestamp,
                                style: const TextStyle(
                                  color: AppColors.mutedText,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                          if (!notification.isRead)
                            Row(
                              children: [
                                Container(
                                  width: 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    color: typeColor,
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: typeColor.withValues(alpha: 0.6),
                                        blurRadius: 4,
                                        spreadRadius: 1,
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  'New',
                                  style: TextStyle(
                                    color: typeColor,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
