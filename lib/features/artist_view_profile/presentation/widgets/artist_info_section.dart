import 'package:flutter/material.dart';
import 'package:viva/app/theme/app_dimensions.dart';
import 'package:viva/app/theme/app_text_styles.dart';
import 'package:viva/core/constants/colors.dart';

/// Displays the artist's name, verified badge, genre, follower count,
/// and the interactive Follow / Following toggle button.
class ArtistInfoSection extends StatelessWidget {
  final String artistName;
  final bool isVerified;
  final String genre;
  final String followersLabel;
  final bool isFollowing;
  final VoidCallback onFollowTap;

  const ArtistInfoSection({
    super.key,
    required this.artistName,
    required this.isVerified,
    required this.genre,
    required this.followersLabel,
    required this.isFollowing,
    required this.onFollowTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.horizontalScreenPadding,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        artistName,
                        style: AppTextStyles.heading2.copyWith(
                          fontSize: 23,
                          fontWeight: FontWeight.w700,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (isVerified) ...[
                      const SizedBox(width: 6),
                      const Icon(
                        Icons.verified_rounded,
                        color: AppColors.cyanAccent,
                        size: 20,
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: AppDimensions.space4),
                Text(
                  '$genre • $followersLabel',
                  style: AppTextStyles.subtitle.copyWith(fontSize: 13.5),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: AppDimensions.space12),
          _FollowButton(
            isFollowing: isFollowing,
            onTap: onFollowTap,
          ),
        ],
      ),
    );
  }
}

class _FollowButton extends StatelessWidget {
  final bool isFollowing;
  final VoidCallback onTap;

  const _FollowButton({
    required this.isFollowing,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(AppDimensions.buttonRadius);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: borderRadius,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: borderRadius,
            gradient: isFollowing ? null : AppColors.primaryGradient,
            color: isFollowing ? AppColors.unselectedChip : null,
            border: isFollowing
                ? Border.all(
                    color: AppColors.primaryPurple.withValues(alpha: 0.75),
                    width: 1.2,
                  )
                : null,
            boxShadow: isFollowing
                ? null
                : [
                    BoxShadow(
                      color: AppColors.primaryPink.withValues(alpha: 0.3),
                      blurRadius: 14,
                      offset: const Offset(0, 4),
                    ),
                  ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isFollowing) ...[
                const Icon(
                  Icons.check_rounded,
                  size: 16,
                  color: AppColors.accentCyan,
                ),
                const SizedBox(width: 5),
              ],
              Text(
                isFollowing ? 'Following' : 'Follow',
                style: AppTextStyles.buttonSmall.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
