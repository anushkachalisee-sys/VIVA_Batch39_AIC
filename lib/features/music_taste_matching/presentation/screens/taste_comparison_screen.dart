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

/// US09 Screen C: Music Taste Comparison Screen.
/// Contrasts the current user's profile with the selected listener's profile,
/// highlighting overall compatibility, shared genres/artists/moods, and
/// differing preferences using distinct visual indicators.
class TasteComparisonScreen extends StatelessWidget {
  final ListenerMatchProfile listener;

  const TasteComparisonScreen({
    super.key,
    required this.listener,
  });

  @override
  Widget build(BuildContext context) {
    final currentUser = MockListenerData.resolveCurrentUser(context);
    final breakdown = TasteComparisonBreakdown.fromProfiles(
      currentUser: currentUser,
      listener: listener,
    );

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
                      AppColors.accentCyan.withValues(alpha: 0.14),
                      AppColors.primaryPurple.withValues(alpha: 0.2),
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
                _ComparisonTopBar(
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
                        _ComparisonHeroCard(
                          currentUser: currentUser,
                          listener: listener,
                          breakdown: breakdown,
                        ),
                        const SizedBox(height: 16),
                        _ComparisonLegend(listenerUsername: listener.username),
                        const SizedBox(height: 22),
                        _SharedCategoryCard(
                          title: 'Shared Genres',
                          icon: Icons.queue_music_rounded,
                          items: breakdown.sharedGenres,
                          emptyMessage:
                              'No exact genre overlap yet — great chance to discover new sounds!',
                        ),
                        const SizedBox(height: 14),
                        _SharedCategoryCard(
                          title: 'Shared Artists',
                          icon: Icons.star_rounded,
                          items: breakdown.sharedArtists,
                          emptyMessage:
                              'Different favourite artists so far — compare your top picks below!',
                          showArtistAvatars: true,
                        ),
                        const SizedBox(height: 14),
                        _SharedCategoryCard(
                          title: 'Shared Moods',
                          icon: Icons.auto_awesome_rounded,
                          items: breakdown.sharedMoods,
                          emptyMessage:
                              'You two vibe to different moods right now.',
                        ),
                        const SizedBox(height: 22),
                        const Text(
                          'Different Music Preferences',
                          style: AppTextStyles.heading3,
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Explore what makes each listener’s rotation unique.',
                          style: AppTextStyles.bodySmall,
                        ),
                        const SizedBox(height: 12),
                        _DifferentPreferencesSection(
                          currentUser: currentUser,
                          listener: listener,
                          breakdown: breakdown,
                        ),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                  decoration: const BoxDecoration(
                    color: AppColors.background,
                    border: Border(
                      top: BorderSide(color: AppColors.cardBorder, width: 1.0),
                    ),
                  ),
                  child: GradientButton(
                    text: 'Open Community',
                    icon: const Icon(
                      Icons.groups_rounded,
                      color: AppColors.primaryText,
                      size: 20,
                    ),
                    onPressed: () {
                      Navigator.pushReplacementNamed(
                        context,
                        AppRoutes.userCommunity,
                      );
                    },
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

class _ComparisonTopBar extends StatelessWidget {
  final VoidCallback onBackTap;

  const _ComparisonTopBar({required this.onBackTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onBackTap,
              borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
              child: Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: AppColors.cardBackground,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.cardBorder),
                ),
                child: const Icon(
                  Icons.arrow_back_ios_new_rounded,
                  size: 17,
                  color: AppColors.primaryText,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Taste Comparison',
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.heading3.copyWith(fontSize: 17.0),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: AppColors.cardBackground,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.cardBorder),
            ),
            child: const Icon(
              Icons.graphic_eq_rounded,
              size: 18,
              color: AppColors.accentCyan,
            ),
          ),
        ],
      ),
    );
  }
}

class _ComparisonHeroCard extends StatelessWidget {
  final CurrentUserTasteProfile currentUser;
  final ListenerMatchProfile listener;
  final TasteComparisonBreakdown breakdown;

  const _ComparisonHeroCard({
    required this.currentUser,
    required this.listener,
    required this.breakdown,
  });

  @override
  Widget build(BuildContext context) {
    final isCompact = MediaQuery.sizeOf(context).width < 360;
    final avatarSize = isCompact ? 58.0 : 68.0;
    final gaugeSize = isCompact ? 78.0 : 88.0;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 18.0),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppDimensions.cardRadius),
        gradient: const LinearGradient(
          colors: [
            Color(0xFF1A153A),
            AppColors.cardBackground,
            Color(0xFF1A1230),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(
          color: AppColors.primaryPurple.withValues(alpha: 0.42),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryPurple.withValues(alpha: 0.2),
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
              // Current user column
              Expanded(
                child: Column(
                  children: [
                    ListenerAvatar(
                      imageAsset: currentUser.avatarAsset,
                      networkImageUrl: currentUser.photoUrl,
                      fallbackLabel: currentUser.displayName,
                      size: avatarSize,
                      ringGradient: const LinearGradient(
                        colors: [AppColors.accentCyan, AppColors.primaryPurple],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      currentUser.displayName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.sectionTitle.copyWith(fontSize: 13.5),
                    ),
                    Text(
                      '@${currentUser.username}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.accentCyan,
                      ),
                    ),
                  ],
                ),
              ),
              // Center overall match gauge
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6.0),
                child: MatchPercentageIndicator(
                  percentage: listener.matchPercentage,
                  size: gaugeSize,
                  strokeWidth: 5.5,
                  label: 'Match',
                ),
              ),
              // Selected listener column
              Expanded(
                child: Column(
                  children: [
                    ListenerAvatar(
                      imageAsset: listener.avatarAsset,
                      fallbackLabel: listener.displayName,
                      size: avatarSize,
                      showOnlineIndicator: true,
                      isOnline: listener.isOnline,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            listener.displayName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: AppTextStyles.sectionTitle.copyWith(
                              fontSize: 13.5,
                            ),
                          ),
                        ),
                        if (listener.isVerified) ...[
                          const SizedBox(width: 3),
                          const Icon(
                            Icons.verified_rounded,
                            size: 13,
                            color: AppColors.primaryPurple,
                          ),
                        ],
                      ],
                    ),
                    Text(
                      '@${listener.username}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.primaryPink,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.background.withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(AppDimensions.radiusM),
              border: Border.all(color: AppColors.cardBorder),
            ),
            child: Text(
              '${breakdown.sharedGenres.length} Shared Genres · ${breakdown.sharedArtists.length} Shared Artists · ${breakdown.sharedMoods.length} Shared Moods',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.primaryText,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ComparisonLegend extends StatelessWidget {
  final String listenerUsername;

  const _ComparisonLegend({required this.listenerUsername});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 14.0,
      runSpacing: 8.0,
      children: [
        const _LegendItem(
          color: AppColors.accentCyan,
          label: 'Shared Taste',
        ),
        const _LegendItem(
          color: AppColors.primaryPurple,
          label: 'Your Unique Picks',
        ),
        _LegendItem(
          color: AppColors.primaryPink,
          label: '@$listenerUsername Picks',
        ),
      ],
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendItem({
    required this.color,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.caption.copyWith(
              color: AppColors.secondaryText,
              fontSize: 11.5,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}

class _SharedCategoryCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<String> items;
  final String emptyMessage;
  final bool showArtistAvatars;

  const _SharedCategoryCard({
    required this.title,
    required this.icon,
    required this.items,
    required this.emptyMessage,
    this.showArtistAvatars = false,
  });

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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Icon(icon, size: 18, color: AppColors.accentCyan),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.sectionTitle.copyWith(fontSize: 15),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.accentCyan.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
                ),
                child: Text(
                  '${items.length} shared',
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.accentCyan,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (items.isEmpty)
            Text(emptyMessage, style: AppTextStyles.bodySmall)
          else if (showArtistAvatars)
            Wrap(
              spacing: 8.0,
              runSpacing: 8.0,
              children: items.map((artist) {
                final asset = MockListenerData.artistAssetMap[artist];
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10.0,
                    vertical: 6.0,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.accentCyan.withValues(alpha: 0.12),
                    borderRadius:
                        BorderRadius.circular(AppDimensions.radiusFull),
                    border: Border.all(
                      color: AppColors.accentCyan.withValues(alpha: 0.5),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ListenerAvatar(
                        imageAsset: asset,
                        fallbackLabel: artist,
                        size: 24,
                        ringGradient: const LinearGradient(
                          colors: [
                            AppColors.accentCyan,
                            AppColors.primaryPurple,
                          ],
                        ),
                      ),
                      const SizedBox(width: 7),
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
            )
          else
            Wrap(
              spacing: 8.0,
              runSpacing: 8.0,
              children: items
                  .map(
                    (item) => MusicInterestChip(
                      label: item,
                      style: MusicInterestChipStyle.shared,
                    ),
                  )
                  .toList(growable: false),
            ),
        ],
      ),
    );
  }
}

class _DifferentPreferencesSection extends StatelessWidget {
  final CurrentUserTasteProfile currentUser;
  final ListenerMatchProfile listener;
  final TasteComparisonBreakdown breakdown;

  const _DifferentPreferencesSection({
    required this.currentUser,
    required this.listener,
    required this.breakdown,
  });

  @override
  Widget build(BuildContext context) {
    final userUnique = [
      ...breakdown.currentUserOnlyGenres,
      ...breakdown.currentUserOnlyArtists,
      ...breakdown.currentUserOnlyMoods,
    ];
    final listenerUnique = [
      ...breakdown.listenerOnlyGenres,
      ...breakdown.listenerOnlyArtists,
      ...breakdown.listenerOnlyMoods,
    ];

    return Column(
      children: [
        _UniqueTasteCard(
          title: 'Only in Your Vibe (${currentUser.displayName})',
          accentColor: AppColors.primaryPurple,
          chipStyle: MusicInterestChipStyle.uniqueCurrentUser,
          items: userUnique,
          emptyLabel: 'All of your selections overlap with @${listener.username}!',
        ),
        const SizedBox(height: 12),
        _UniqueTasteCard(
          title: 'Only in @${listener.username}’s Vibe',
          accentColor: AppColors.primaryPink,
          chipStyle: MusicInterestChipStyle.uniqueListener,
          items: listenerUnique,
          emptyLabel: '@${listener.username} shares every single preference with you!',
        ),
      ],
    );
  }
}

class _UniqueTasteCard extends StatelessWidget {
  final String title;
  final Color accentColor;
  final MusicInterestChipStyle chipStyle;
  final List<String> items;
  final String emptyLabel;

  const _UniqueTasteCard({
    required this.title,
    required this.accentColor,
    required this.chipStyle,
    required this.items,
    required this.emptyLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(AppDimensions.cardRadius),
        border: Border.all(color: accentColor.withValues(alpha: 0.42)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: accentColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: AppTextStyles.sectionTitle.copyWith(fontSize: 14.5),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (items.isEmpty)
            Text(emptyLabel, style: AppTextStyles.bodySmall)
          else
            Wrap(
              spacing: 8.0,
              runSpacing: 8.0,
              children: items
                  .map(
                    (item) => MusicInterestChip(
                      label: item,
                      style: chipStyle,
                    ),
                  )
                  .toList(growable: false),
            ),
        ],
      ),
    );
  }
}
