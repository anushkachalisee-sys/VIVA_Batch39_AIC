import 'package:flutter/material.dart';
import 'package:viva/app/routes/app_routes.dart';
import 'package:viva/app/theme/app_dimensions.dart';
import 'package:viva/app/theme/app_text_styles.dart';
import 'package:viva/core/constants/colors.dart';
import 'package:viva/core/widgets/gradient_button.dart';

import '../../domain/entities/listener_match_profile.dart';
import '../../data/mock_listener_data.dart';
import '../widgets/listener_card.dart';
import '../widgets/match_percentage_indicator.dart';
import '../widgets/music_interest_chip.dart';
import 'taste_comparison_screen.dart';

/// US09 Screen B: Similar Taste Profile Screen.
/// Displays full music preferences, favourite artists, moods, common music
/// interests, and compatibility score for a selected listener.
class SimilarTasteProfileScreen extends StatelessWidget {
  final ListenerMatchProfile listener;

  const SimilarTasteProfileScreen({
    super.key,
    required this.listener,
  });

  void _openComparison(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TasteComparisonScreen(listener: listener),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          Positioned(
            top: -90,
            left: -40,
            right: -40,
            child: IgnorePointer(
              child: Container(
                height: 260,
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    colors: [
                      AppColors.primaryPurple.withValues(alpha: 0.25),
                      AppColors.primaryPink.withValues(alpha: 0.08),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                _ProfileTopBar(
                  title: 'Listener Profile',
                  onBackTap: () {
                    if (Navigator.canPop(context)) {
                      Navigator.pop(context);
                    } else {
                      Navigator.pushReplacementNamed(
                        context,
                        AppRoutes.listenerDiscovery,
                      );
                    }
                  },
                  onShareTap: () {
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(
                        SnackBar(
                          content: Text(
                            'Shared @${listener.username} profile',
                            style: AppTextStyles.body,
                          ),
                          duration: const Duration(seconds: 2),
                        ),
                      );
                  },
                ),
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppDimensions.screenPaddingHorizontal,
                      vertical: 8.0,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _ProfileHeroCard(listener: listener),
                        const SizedBox(height: 22),
                        _SectionHeader(
                          icon: Icons.queue_music_rounded,
                          title: 'Music Genres',
                          accentColor: AppColors.primaryPurple,
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8.0,
                          runSpacing: 8.0,
                          children: listener.genres
                              .map((genre) => MusicInterestChip(label: genre))
                              .toList(growable: false),
                        ),
                        const SizedBox(height: 22),
                        _SectionHeader(
                          icon: Icons.star_rounded,
                          title: 'Favourite Artists',
                          accentColor: AppColors.primaryPink,
                        ),
                        const SizedBox(height: 12),
                        _FavouriteArtistsGrid(artists: listener.favoriteArtists),
                        const SizedBox(height: 22),
                        _SectionHeader(
                          icon: Icons.auto_awesome_rounded,
                          title: 'Favourite Moods',
                          accentColor: AppColors.accentCyan,
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8.0,
                          runSpacing: 8.0,
                          children: listener.favoriteMoods
                              .map(
                                (mood) => MusicInterestChip(
                                  label: mood,
                                  style: MusicInterestChipStyle.mood,
                                ),
                              )
                              .toList(growable: false),
                        ),
                        const SizedBox(height: 22),
                        _SectionHeader(
                          icon: Icons.favorite_rounded,
                          title: 'Common Music Interests',
                          accentColor: AppColors.accentCyan,
                        ),
                        const SizedBox(height: 12),
                        _CommonInterestsCard(listener: listener),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),
                _BottomCompareBar(
                  onCompareTap: () => _openComparison(context),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileTopBar extends StatelessWidget {
  final String title;
  final VoidCallback onBackTap;
  final VoidCallback onShareTap;

  const _ProfileTopBar({
    required this.title,
    required this.onBackTap,
    required this.onShareTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _CircleIconButton(
            icon: Icons.arrow_back_ios_new_rounded,
            onTap: onBackTap,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              title,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.heading3.copyWith(fontSize: 17.0),
            ),
          ),
          const SizedBox(width: 8),
          _CircleIconButton(
            icon: Icons.ios_share_rounded,
            onTap: onShareTap,
          ),
        ],
      ),
    );
  }
}

class _CircleIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _CircleIconButton({
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
        child: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: AppColors.cardBackground,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.cardBorder),
          ),
          child: Icon(icon, size: 17, color: AppColors.primaryText),
        ),
      ),
    );
  }
}

class _ProfileHeroCard extends StatelessWidget {
  final ListenerMatchProfile listener;

  const _ProfileHeroCard({required this.listener});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18.0),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppDimensions.cardRadius),
        gradient: const LinearGradient(
          colors: [
            Color(0xFF1D163C),
            AppColors.cardBackground,
            Color(0xFF130E24),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(
          color: AppColors.primaryPurple.withValues(alpha: 0.4),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryPurple.withValues(alpha: 0.18),
            blurRadius: 20.0,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              ListenerAvatar(
                imageAsset: listener.avatarAsset,
                fallbackLabel: listener.displayName,
                size: 80,
                showOnlineIndicator: true,
                isOnline: listener.isOnline,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            listener.displayName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.heading2.copyWith(fontSize: 20),
                          ),
                        ),
                        if (listener.isVerified) ...[
                          const SizedBox(width: 6),
                          const Icon(
                            Icons.verified_rounded,
                            size: 18,
                            color: AppColors.primaryPurple,
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '@${listener.username}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.accentCyan,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 7,
                              height: 7,
                              decoration: BoxDecoration(
                                color: listener.isOnline
                                    ? AppColors.success
                                    : AppColors.mutedText,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 5),
                            Text(
                              listener.isOnline ? 'Online now' : 'Recently active',
                              style: AppTextStyles.caption.copyWith(
                                color: listener.isOnline
                                    ? AppColors.success
                                    : AppColors.secondaryText,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        if (listener.distanceLabel != null)
                          Text(
                            '• ${listener.distanceLabel}',
                            style: AppTextStyles.caption.copyWith(
                              color: AppColors.secondaryText,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              listener.bio,
              style: AppTextStyles.body.copyWith(
                color: AppColors.primaryText.withValues(alpha: 0.92),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.background.withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(AppDimensions.radiusL),
              border: Border.all(color: AppColors.cardBorder),
            ),
            child: Row(
              children: [
                MatchPercentageIndicator(
                  percentage: listener.matchPercentage,
                  size: 76,
                  strokeWidth: 5.5,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${listener.matchPercentage}% Taste Compatibility',
                        style: AppTextStyles.sectionTitle.copyWith(fontSize: 14.5),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${listener.mutualCommunitiesCount} mutual communities · ${listener.commonInterests.length} shared music habits',
                        style: AppTextStyles.bodySmall,
                      ),
                      if (listener.currentVibeTrack != null) ...[
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Icon(
                              Icons.graphic_eq_rounded,
                              size: 14,
                              color: AppColors.accentCyan,
                            ),
                            const SizedBox(width: 5),
                            Expanded(
                              child: Text(
                                listener.currentVibeTrack!,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.caption.copyWith(
                                  color: AppColors.accentCyan,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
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

class _SectionHeader extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color accentColor;

  const _SectionHeader({
    required this.icon,
    required this.title,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 19, color: accentColor),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.heading3.copyWith(fontSize: 16.5),
          ),
        ),
      ],
    );
  }
}

class _FavouriteArtistsGrid extends StatelessWidget {
  final List<String> artists;

  const _FavouriteArtistsGrid({required this.artists});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10.0,
      runSpacing: 10.0,
      children: artists.map((artist) {
        final assetPath = MockListenerData.artistAssetMap[artist];
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
          decoration: BoxDecoration(
            color: AppColors.cardBackground,
            borderRadius: BorderRadius.circular(AppDimensions.radiusL),
            border: Border.all(color: AppColors.cardBorder),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListenerAvatar(
                imageAsset: assetPath,
                fallbackLabel: artist,
                size: 28,
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  artist,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.primaryText,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        );
      }).toList(growable: false),
    );
  }
}

class _CommonInterestsCard extends StatelessWidget {
  final ListenerMatchProfile listener;

  const _CommonInterestsCard({required this.listener});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(AppDimensions.cardRadius),
        border: Border.all(
          color: AppColors.accentCyan.withValues(alpha: 0.35),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8.0,
            runSpacing: 8.0,
            children: listener.commonInterests
                .map(
                  (interest) => MusicInterestChip(
                    label: interest,
                    style: MusicInterestChipStyle.shared,
                  ),
                )
                .toList(growable: false),
          ),
          const SizedBox(height: 12),
          Text(
            'You and @${listener.username} both gravitate toward atmospheric late-night listening and live music discovery.',
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.secondaryText,
            ),
          ),
        ],
      ),
    );
  }
}

class _BottomCompareBar extends StatelessWidget {
  final VoidCallback onCompareTap;

  const _BottomCompareBar({required this.onCompareTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      decoration: const BoxDecoration(
        color: AppColors.background,
        border: Border(
          top: BorderSide(color: AppColors.cardBorder, width: 1.0),
        ),
      ),
      child: GradientButton(
        text: 'Compare Taste',
        icon: const Icon(
          Icons.compare_arrows_rounded,
          color: AppColors.primaryText,
          size: 20,
        ),
        onPressed: onCompareTap,
      ),
    );
  }
}
