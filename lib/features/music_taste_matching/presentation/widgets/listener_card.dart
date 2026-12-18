import 'package:flutter/material.dart';
import 'package:viva/app/theme/app_dimensions.dart';
import 'package:viva/app/theme/app_text_styles.dart';
import 'package:viva/core/constants/colors.dart';

import '../../domain/entities/listener_match_profile.dart';
import 'match_percentage_indicator.dart';
import 'music_interest_chip.dart';

/// Reusable neon-bordered listener avatar with optional online status dot
/// and graceful initial fallback if an asset or network image fails to load.
class ListenerAvatar extends StatelessWidget {
  final String? imageAsset;
  final String? networkImageUrl;
  final String fallbackLabel;
  final double size;
  final bool showOnlineIndicator;
  final bool isOnline;
  final Gradient? ringGradient;

  const ListenerAvatar({
    super.key,
    this.imageAsset,
    this.networkImageUrl,
    required this.fallbackLabel,
    this.size = 66.0,
    this.showOnlineIndicator = false,
    this.isOnline = false,
    this.ringGradient,
  });

  @override
  Widget build(BuildContext context) {
    final dotSize = (size * 0.2).clamp(10.0, 16.0);

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: size,
            height: size,
            padding: const EdgeInsets.all(2.2),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: ringGradient ??
                  const LinearGradient(
                    colors: [
                      AppColors.primaryPurple,
                      AppColors.primaryPink,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primaryPurple.withValues(alpha: 0.35),
                  blurRadius: 10.0,
                  spreadRadius: 0.5,
                ),
              ],
            ),
            child: Container(
              padding: const EdgeInsets.all(1.5),
              decoration: const BoxDecoration(
                color: AppColors.background,
                shape: BoxShape.circle,
              ),
              child: ClipOval(
                child: _buildAvatarImage(),
              ),
            ),
          ),
          if (showOnlineIndicator)
            Positioned(
              right: 2.0,
              bottom: 2.0,
              child: Container(
                width: dotSize,
                height: dotSize,
                decoration: BoxDecoration(
                  color: isOnline ? AppColors.success : AppColors.mutedText,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.cardBackground,
                    width: 2.0,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildAvatarImage() {
    if (networkImageUrl != null && networkImageUrl!.isNotEmpty) {
      return Image.network(
        networkImageUrl!,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _buildAssetOrFallback(),
      );
    }
    return _buildAssetOrFallback();
  }

  Widget _buildAssetOrFallback() {
    if (imageAsset != null && imageAsset!.isNotEmpty) {
      return Image.asset(
        imageAsset!,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _buildInitialsFallback(),
      );
    }
    return _buildInitialsFallback();
  }

  Widget _buildInitialsFallback() {
    final trimmed = fallbackLabel.trim();
    final initial = trimmed.isNotEmpty ? trimmed[0].toUpperCase() : 'V';

    return Container(
      decoration: const BoxDecoration(
        gradient: AppColors.avatarGradient,
      ),
      child: Center(
        child: Text(
          initial,
          style: AppTextStyles.heading3.copyWith(
            fontSize: size * 0.34,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

/// Recommended listener profile card matching the US09 Discover reference.
/// Displays avatar with online status dot, verified badge, short bio, genre
/// chips, semi-circular match percentage indicator, and "View Profile" CTA.
class ListenerCard extends StatelessWidget {
  final ListenerMatchProfile listener;
  final VoidCallback onViewProfile;

  const ListenerCard({
    super.key,
    required this.listener,
    required this.onViewProfile,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isCompactScreen = screenWidth < 360;
    final avatarSize = isCompactScreen ? 56.0 : 66.0;
    final indicatorSize = isCompactScreen ? 60.0 : 68.0;
    final visibleGenres = listener.genres.take(3).toList(growable: false);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onViewProfile,
        borderRadius: BorderRadius.circular(AppDimensions.cardRadius),
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: isCompactScreen ? 12.0 : 14.0,
            vertical: 14.0,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppDimensions.cardRadius),
            gradient: const LinearGradient(
              colors: [
                Color(0xFF1A1434),
                AppColors.cardBackground,
                Color(0xFF130E24),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            border: Border.all(
              color: AppColors.primaryPurple.withValues(alpha: 0.36),
              width: 1.0,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.primaryPurple.withValues(alpha: 0.14),
                blurRadius: 16.0,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              ListenerAvatar(
                imageAsset: listener.avatarAsset,
                fallbackLabel: listener.displayName,
                size: avatarSize,
                showOnlineIndicator: true,
                isOnline: listener.isOnline,
              ),
              SizedBox(width: isCompactScreen ? 10.0 : 12.0),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            listener.username,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.sectionTitle.copyWith(
                              fontSize: isCompactScreen ? 14.0 : 15.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        if (listener.isVerified) ...[
                          const SizedBox(width: 5.0),
                          const Icon(
                            Icons.verified_rounded,
                            size: 16.0,
                            color: AppColors.primaryPurple,
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 3.0),
                    Text(
                      listener.bio,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.secondaryText,
                        fontSize: 12.0,
                      ),
                    ),
                    const SizedBox(height: 9.0),
                    Wrap(
                      spacing: 5.0,
                      runSpacing: 5.0,
                      children: visibleGenres
                          .map(
                            (genre) => MusicInterestChip(
                              label: genre,
                              compact: true,
                            ),
                          )
                          .toList(growable: false),
                    ),
                  ],
                ),
              ),
              SizedBox(width: isCompactScreen ? 8.0 : 10.0),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  MatchPercentageIndicator(
                    percentage: listener.matchPercentage,
                    size: indicatorSize,
                    strokeWidth: 4.8,
                  ),
                  const SizedBox(height: 6.0),
                  _ViewProfilePillButton(
                    onTap: onViewProfile,
                    compact: isCompactScreen,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ViewProfilePillButton extends StatelessWidget {
  final VoidCallback onTap;
  final bool compact;

  const _ViewProfilePillButton({
    required this.onTap,
    required this.compact,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppDimensions.radiusFull);

    return Container(
      decoration: BoxDecoration(
        borderRadius: radius,
        gradient: const LinearGradient(
          colors: [
            AppColors.purpleAccent,
            AppColors.primaryPurple,
            Color(0xFFA855F7),
          ],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryPurple.withValues(alpha: 0.35),
            blurRadius: 10.0,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: compact ? 10.0 : 13.0,
              vertical: 6.5,
            ),
            child: Text(
              'View Profile',
              style: AppTextStyles.caption.copyWith(
                color: AppColors.primaryText,
                fontSize: compact ? 10.5 : 11.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
