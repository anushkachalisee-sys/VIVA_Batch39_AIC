import 'package:flutter/material.dart';
import 'package:viva/app/theme/app_dimensions.dart';
import 'package:viva/app/theme/app_text_styles.dart';
import 'package:viva/core/constants/colors.dart';
import 'package:viva/features/artist_view_profile/domain/entities/artist_view_profile_entity.dart';
import 'package:viva/features/artist_view_profile/presentation/widgets/artist_image.dart';

/// Reusable card displaying a single artist update post with avatar, date,
/// post text, interactive like button/count, and comment button/count.
class ArtistUpdateCard extends StatelessWidget {
  final ArtistUpdateEntity update;
  final bool isLiked;
  final int displayLikesCount;
  final VoidCallback onLikeTap;
  final VoidCallback onCommentTap;

  const ArtistUpdateCard({
    super.key,
    required this.update,
    required this.isLiked,
    required this.displayLikesCount,
    required this.onLikeTap,
    required this.onCommentTap,
  });

  String _formatCount(int count) {
    if (count < 1000) return '$count';
    final thousands = count ~/ 1000;
    final remainder = (count % 1000).toString().padLeft(3, '0');
    return '$thousands,$remainder';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: AppDimensions.cardPadding,
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(AppDimensions.radiusL),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _PostAuthorAvatar(imageAssetPath: update.authorAvatarPath),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      update.authorName,
                      style: AppTextStyles.body.copyWith(
                        fontWeight: FontWeight.w600,
                        fontSize: 13.5,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      update.postedAt,
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.secondaryText,
                        fontSize: 11.5,
                      ),
                    ),
                  ],
                ),
              ),
              _UpdateActionButton(
                icon: isLiked
                    ? Icons.favorite_rounded
                    : Icons.favorite_border_rounded,
                iconColor: AppColors.primaryPink,
                label: _formatCount(displayLikesCount),
                labelColor:
                    isLiked ? AppColors.primaryPink : AppColors.primaryText,
                onTap: onLikeTap,
              ),
              const SizedBox(width: AppDimensions.space8),
              _UpdateActionButton(
                icon: Icons.chat_bubble_outline_rounded,
                iconColor: AppColors.accentCyan,
                label: '${update.commentsCount}',
                labelColor: AppColors.primaryText,
                onTap: onCommentTap,
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.space12),
          Text(
            update.content,
            style: AppTextStyles.body.copyWith(height: 1.45),
          ),
        ],
      ),
    );
  }
}

class _PostAuthorAvatar extends StatelessWidget {
  final String imageAssetPath;

  const _PostAuthorAvatar({required this.imageAssetPath});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: AppDimensions.avatarSmall,
      height: AppDimensions.avatarSmall,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: AppColors.primaryPurple.withValues(alpha: 0.6),
          width: 1.2,
        ),
      ),
      child: ClipOval(
        child: ArtistImage(
          path: imageAssetPath,
          fit: BoxFit.cover,
          fallbackBuilder: (context) {
            return Container(
              color: AppColors.avatarPlaceholder,
              child: const Icon(
                Icons.person_rounded,
                size: 18,
                color: AppColors.primaryText,
              ),
            );
          },
        ),
      ),
    );
  }
}

class _UpdateActionButton extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final Color labelColor;
  final VoidCallback onTap;

  const _UpdateActionButton({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.labelColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppDimensions.radiusM),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 17, color: iconColor),
              const SizedBox(width: 4),
              Text(
                label,
                style: AppTextStyles.bodySmall.copyWith(
                  color: labelColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
