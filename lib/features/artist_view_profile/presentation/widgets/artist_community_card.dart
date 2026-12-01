import 'package:flutter/material.dart';
import 'package:viva/app/theme/app_dimensions.dart';
import 'package:viva/app/theme/app_text_styles.dart';
import 'package:viva/core/constants/colors.dart';
import 'package:viva/features/artist_view_profile/domain/entities/artist_view_profile_entity.dart';

/// Gradient banner card promoting the artist's fan community with an interactive
/// Join Community / Joined toggle button.
class ArtistCommunityCard extends StatelessWidget {
  final ArtistCommunityEntity community;
  final bool isJoined;
  final VoidCallback onJoinTap;

  const ArtistCommunityCard({
    super.key,
    required this.community,
    required this.isJoined,
    required this.onJoinTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.horizontalScreenPadding,
      ),
      child: Container(
        padding: AppDimensions.cardPadding,
        decoration: BoxDecoration(
          gradient: AppColors.primaryGradient,
          borderRadius: BorderRadius.circular(AppDimensions.cardRadius),
          boxShadow: [
            BoxShadow(
              color: AppColors.primaryPurple.withValues(alpha: 0.28),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isCompact = constraints.maxWidth < 290;
            final infoRow = Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: AppColors.primaryText.withValues(alpha: 0.18),
                    borderRadius:
                        BorderRadius.circular(AppDimensions.radiusM + 2),
                    border: Border.all(
                      color: AppColors.primaryText.withValues(alpha: 0.25),
                    ),
                  ),
                  child: const Icon(
                    Icons.people_outline_rounded,
                    color: AppColors.primaryText,
                    size: 24,
                  ),
                ),
                const SizedBox(width: AppDimensions.space12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        community.name,
                        style: AppTextStyles.body.copyWith(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        community.fansCountLabel,
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.primaryText.withValues(alpha: 0.88),
                          fontSize: 12.5,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            );

            if (isCompact) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  infoRow,
                  const SizedBox(height: AppDimensions.space12),
                  Align(
                    alignment: Alignment.centerRight,
                    child: _JoinCommunityButton(
                      isJoined: isJoined,
                      onTap: onJoinTap,
                    ),
                  ),
                ],
              );
            }

            return Row(
              children: [
                Expanded(child: infoRow),
                const SizedBox(width: AppDimensions.space12),
                _JoinCommunityButton(
                  isJoined: isJoined,
                  onTap: onJoinTap,
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _JoinCommunityButton extends StatelessWidget {
  final bool isJoined;
  final VoidCallback onTap;

  const _JoinCommunityButton({
    required this.isJoined,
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
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: isJoined
                ? AppColors.background.withValues(alpha: 0.28)
                : AppColors.primaryText,
            borderRadius: borderRadius,
            border: isJoined
                ? Border.all(
                    color: AppColors.primaryText.withValues(alpha: 0.75),
                  )
                : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isJoined) ...[
                const Icon(
                  Icons.check_rounded,
                  size: 15,
                  color: AppColors.primaryText,
                ),
                const SizedBox(width: 4),
              ],
              Text(
                isJoined ? 'Joined' : 'Join Community',
                style: AppTextStyles.buttonSmall.copyWith(
                  color: isJoined
                      ? AppColors.primaryText
                      : AppColors.primaryPurple,
                  fontSize: 12.5,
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
