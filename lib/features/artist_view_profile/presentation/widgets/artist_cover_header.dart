import 'package:flutter/material.dart';
import 'package:viva/app/theme/app_dimensions.dart';
import 'package:viva/core/constants/app_assets.dart';
import 'package:viva/core/constants/colors.dart';
import 'package:viva/features/artist_view_profile/presentation/widgets/artist_image.dart';
import 'package:viva/features/artist_view_profile/presentation/widgets/artist_profile_avatar.dart';

/// Top navigation bar and hero cover banner for the Artist View Profile screen.
/// Displays back navigation, centered VIVA brand pill, share action, genre tag,
/// and the overlapping [ArtistProfileAvatar].
class ArtistCoverHeader extends StatelessWidget {
  final String coverAssetPath;
  final String avatarAssetPath;
  final String genreBadge;
  final VoidCallback onBackTap;
  final VoidCallback onShareTap;

  const ArtistCoverHeader({
    super.key,
    required this.coverAssetPath,
    required this.avatarAssetPath,
    required this.genreBadge,
    required this.onBackTap,
    required this.onShareTap,
  });

  static const double _coverHeight = 186.0;
  static const double _avatarSize = 86.0;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.horizontalScreenPadding,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: AppDimensions.space8),
          _TopActionBar(
            onBackTap: onBackTap,
            onShareTap: onShareTap,
          ),
          const SizedBox(height: AppDimensions.space16),
          Padding(
            padding: const EdgeInsets.only(bottom: _avatarSize / 2),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                _CoverBannerCard(
                  coverAssetPath: coverAssetPath,
                  genreBadge: genreBadge,
                  height: _coverHeight,
                ),
                Positioned(
                  left: AppDimensions.space16,
                  bottom: -(_avatarSize / 2),
                  child: ArtistProfileAvatar(
                    imageAssetPath: avatarAssetPath,
                    size: _avatarSize,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TopActionBar extends StatelessWidget {
  final VoidCallback onBackTap;
  final VoidCallback onShareTap;

  const _TopActionBar({
    required this.onBackTap,
    required this.onShareTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _CircularHeaderButton(
          icon: Icons.arrow_back_rounded,
          tooltip: 'Back',
          onTap: onBackTap,
        ),
        const _VivaBrandPill(),
        _CircularHeaderButton(
          icon: Icons.share_outlined,
          tooltip: 'Share artist',
          onTap: onShareTap,
        ),
      ],
    );
  }
}

class _CircularHeaderButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  const _CircularHeaderButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: tooltip,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: AppColors.unselectedChip,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.cardBorder),
            ),
            child: Icon(
              icon,
              size: 19,
              color: AppColors.primaryText,
            ),
          ),
        ),
      ),
    );
  }
}

class _VivaBrandPill extends StatelessWidget {
  const _VivaBrandPill();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.space12,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 22,
            height: 22,
            padding: const EdgeInsets.all(3),
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppColors.primaryGradient,
            ),
            child: Image.asset(
              AppAssets.soundwaveLogo,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) {
                return const Icon(
                  Icons.graphic_eq_rounded,
                  size: 14,
                  color: AppColors.primaryText,
                );
              },
            ),
          ),
          const SizedBox(width: AppDimensions.space8),
          const Text(
            'VIVA',
            style: TextStyle(
              color: AppColors.primaryText,
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

class _CoverBannerCard extends StatelessWidget {
  final String coverAssetPath;
  final String genreBadge;
  final double height;

  const _CoverBannerCard({
    required this.coverAssetPath,
    required this.genreBadge,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppDimensions.cardRadius),
        border: Border.all(color: AppColors.cardBorder),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryPurple.withValues(alpha: 0.2),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppDimensions.cardRadius),
        child: Stack(
          fit: StackFit.expand,
          children: [
            ArtistImage(
              path: coverAssetPath,
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
              fallbackBuilder: (context) {
                return Container(
                  decoration: const BoxDecoration(
                    gradient: AppColors.primaryGradient,
                  ),
                );
              },
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.primaryPurple.withValues(alpha: 0.32),
                    AppColors.primaryPink.withValues(alpha: 0.22),
                    AppColors.background.withValues(alpha: 0.78),
                  ],
                  stops: const [0.0, 0.45, 1.0],
                ),
              ),
            ),
            Positioned(
              top: AppDimensions.space12,
              right: AppDimensions.space12,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: AppColors.background.withValues(alpha: 0.72),
                  borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
                  border: Border.all(
                    color: AppColors.primaryText.withValues(alpha: 0.24),
                  ),
                ),
                child: Text(
                  genreBadge.toUpperCase(),
                  style: const TextStyle(
                    color: AppColors.primaryText,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.9,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
