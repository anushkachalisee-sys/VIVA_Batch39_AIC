import 'package:flutter/material.dart';
import 'package:viva/app/theme/app_dimensions.dart';
import 'package:viva/app/theme/app_text_styles.dart';
import 'package:viva/core/constants/colors.dart';

/// Displays the artist's name, verified badge, genre, follower count,
/// and the interactive Favourite and Follow / Following toggle buttons.
class ArtistInfoSection extends StatelessWidget {
  final String artistName;
  final bool isVerified;
  final String genre;
  final String followersLabel;
  final bool isFollowing;
  final VoidCallback onFollowTap;
  final bool isFavourite;
  final bool isFavouritePending;
  final VoidCallback? onFavouriteTap;

  const ArtistInfoSection({
    super.key,
    required this.artistName,
    required this.isVerified,
    required this.genre,
    required this.followersLabel,
    required this.isFollowing,
    required this.onFollowTap,
    this.isFavourite = false,
    this.isFavouritePending = false,
    this.onFavouriteTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.horizontalScreenPadding,
      ),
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
          const SizedBox(height: AppDimensions.space16),
          Row(
            children: [
              Expanded(
                child: _FollowButton(
                  isFollowing: isFollowing,
                  onTap: onFollowTap,
                ),
              ),
              if (onFavouriteTap != null) ...[
                const SizedBox(width: AppDimensions.space12),
                Expanded(
                  child: _FavouriteButton(
                    isFavourite: isFavourite,
                    isPending: isFavouritePending,
                    onTap: onFavouriteTap!,
                  ),
                ),
              ],
            ],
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
          height: 42,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            borderRadius: borderRadius,
            color: AppColors.primaryPurple,
            border: isFollowing
                ? Border.all(
                    color: AppColors.primaryText.withValues(alpha: 0.35),
                    width: 1.2,
                  )
                : null,
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (isFollowing) ...[
                  const Icon(
                    Icons.check_rounded,
                    size: 16,
                    color: AppColors.primaryText,
                  ),
                  const SizedBox(width: 6),
                ],
                Text(
                  isFollowing ? 'Following' : 'Follow',
                  style: AppTextStyles.buttonSmall.copyWith(
                    color: AppColors.primaryText,
                    fontWeight: FontWeight.w700,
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

class _FavouriteButton extends StatelessWidget {
  final bool isFavourite;
  final bool isPending;
  final VoidCallback onTap;

  const _FavouriteButton({
    required this.isFavourite,
    required this.isPending,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(AppDimensions.buttonRadius);
    final labelColor = isPending ? AppColors.mutedText : AppColors.primaryText;

    return Semantics(
      button: true,
      label: isFavourite ? 'Remove from favourites' : 'Add to favourites',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: isPending ? null : onTap,
          borderRadius: borderRadius,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            height: 42,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            decoration: BoxDecoration(
              borderRadius: borderRadius,
              color: Colors.transparent,
              border: Border.all(
                color: isPending
                    ? AppColors.unselectedChipBorder
                    : AppColors.primaryPurple,
                width: 1.4,
              ),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    isFavourite
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    size: 18,
                    color: isPending
                        ? AppColors.mutedText
                        : (isFavourite
                            ? AppColors.primaryPink
                            : AppColors.primaryText),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Favourite',
                    style: AppTextStyles.buttonSmall.copyWith(
                      color: labelColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
