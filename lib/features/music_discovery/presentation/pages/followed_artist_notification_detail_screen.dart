import 'package:flutter/material.dart';
import 'package:viva/app/routes/app_routes.dart';
import 'package:viva/core/constants/colors.dart';
import 'package:viva/core/widgets/gradient_button.dart';
import '../../data/models/artist_item.dart';
import '../../data/models/followed_artist_notification_model.dart';

class FollowedArtistNotificationDetailScreen extends StatelessWidget {
  final FollowedArtistNotificationModel notification;

  const FollowedArtistNotificationDetailScreen({
    super.key,
    required this.notification,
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

  ArtistItem _getArtistItem() {
    return ArtistItem(
      id: notification.artistId,
      name: notification.artistName,
      genre: notification.categoryLabel,
      followerCount: 'Followed',
      imagePath: notification.artistAvatar,
      description: notification.message,
      isFollowing: true,
    );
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

  void _handleAction(BuildContext context) {
    if (notification.actionRoute != null) {
      final route = notification.actionRoute!;
      final navArgs = notification.actionArguments ??
          (route == AppRoutes.artistProfile ? _getArtistItem() : null);
      try {
        Navigator.pushNamed(
          context,
          route,
          arguments: navArgs,
        );
      } catch (_) {
        _showActionSnackBar(context);
      }
    } else {
      _showActionSnackBar(context);
    }
  }

  void _showActionSnackBar(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppColors.searchBackground,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: AppColors.cardBorder),
        ),
        content: Text(
          'Opening ${notification.relatedContentTitle ?? notification.title}...',
          style: const TextStyle(color: Colors.white),
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final typeColor = _getCategoryColor(notification.type);
    final typeIcon = _getCategoryIcon(notification.type);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Top Navigation Bar
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 20.0, vertical: 14.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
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
                  const Text(
                    'Notification Detail',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(width: 38), // Balancing width
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Artist Header Card
                    GestureDetector(
                      onTap: () {
                        // Navigate to artist profile
                        Navigator.pushNamed(
                          context,
                          AppRoutes.artistProfile,
                          arguments: _getArtistItem(),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.cardBackground,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppColors.cardBorder),
                        ),
                        child: Row(
                          children: [
                            // Circular Avatar with Gradient Border
                            Container(
                              padding: const EdgeInsets.all(2),
                              decoration: const BoxDecoration(
                                gradient: AppColors.primaryGradient,
                                shape: BoxShape.circle,
                              ),
                              child: _buildAvatar(notification.artistAvatar, radius: 28),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Text(
                                        notification.artistName,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      const Icon(
                                        Icons.check_circle_rounded,
                                        color: AppColors.accentCyan,
                                        size: 16,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 2),
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 8, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: AppColors.primaryPurple
                                              .withValues(alpha: 0.2),
                                          borderRadius:
                                              BorderRadius.circular(6),
                                        ),
                                        child: const Text(
                                          'Following',
                                          style: TextStyle(
                                            color: AppColors.primaryPurple,
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      const Text(
                                        'Tap to view profile',
                                        style: TextStyle(
                                          color: AppColors.mutedText,
                                          fontSize: 11,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const Icon(
                              Icons.arrow_forward_ios_rounded,
                              size: 14,
                              color: AppColors.mutedText,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Notification Category Badge & Date Row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: typeColor.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: typeColor.withValues(alpha: 0.4),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(typeIcon, size: 14, color: typeColor),
                              const SizedBox(width: 6),
                              Text(
                                notification.categoryLabel,
                                style: TextStyle(
                                  color: typeColor,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Row(
                          children: [
                            const Icon(
                              Icons.calendar_today_rounded,
                              size: 13,
                              color: AppColors.secondaryText,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              notification.date,
                              style: const TextStyle(
                                color: AppColors.secondaryText,
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Notification Main Content Card
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: AppColors.cardBackground,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.cardBorder),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            notification.title,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            notification.message,
                            style: const TextStyle(
                              color: AppColors.secondaryText,
                              fontSize: 14,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Related Content Preview Card (if available)
                    if (notification.relatedContentTitle != null) ...[
                      const Text(
                        'Related Content',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.searchBackground,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.searchBorder),
                        ),
                        child: Row(
                          children: [
                            if (notification.relatedContentImage != null)
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Image.asset(
                                  notification.relatedContentImage!,
                                  width: 56,
                                  height: 56,
                                  fit: BoxFit.cover,
                                  errorBuilder: (ctx, err, stack) => Container(
                                    width: 56,
                                    height: 56,
                                    color: AppColors.avatarPlaceholder,
                                    child: Icon(typeIcon,
                                        color: typeColor, size: 28),
                                  ),
                                ),
                              ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    notification.relatedContentTitle!,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    notification.relatedContentSubtitle ?? '',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: AppColors.secondaryText,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 28),
                    ],

                    // Action Button (GradientButton)
                    GradientButton(
                      text: notification.actionButtonText,
                      onPressed: () => _handleAction(context),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
