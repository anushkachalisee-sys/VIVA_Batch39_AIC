import 'package:flutter/material.dart';
import 'package:viva/core/constants/colors.dart';
import '../models/listener_profile_summary.dart';

class ProfileStatsCard extends StatelessWidget {
  final ListenerProfileSummary profile;
  final String? followingCount;
  final String? favouritesCount;
  final VoidCallback? onFollowingTap;
  final VoidCallback? onFavouritesTap;
  final VoidCallback? onMatchesTap;

  const ProfileStatsCard({
    super.key,
    required this.profile,
    this.followingCount,
    this.favouritesCount,
    this.onFollowingTap,
    this.onFavouritesTap,
    this.onMatchesTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14.0, horizontal: 8.0),
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.cardBorder, width: 1),
        ),
        child: Row(
          children: [
            // Following
            _StatTile(
              value: followingCount ?? profile.followingCount,
              label: 'Following',
              valueColor: AppColors.primaryText,
              onTap: onFollowingTap,
            ),

            // Favourites
            _StatTile(
              value: favouritesCount ?? '0',
              label: 'Favourites',
              valueColor: AppColors.primaryText,
              onTap: onFavouritesTap,
            ),

            // Matches
            _StatTile(
              value: profile.matchesPercentage,
              label: 'Matches',
              valueColor: AppColors.accentCyan,
              onTap: onMatchesTap,
            ),
          ],
        ),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  final String value;
  final String label;
  final Color valueColor;
  final VoidCallback? onTap;

  const _StatTile({
    required this.value,
    required this.label,
    required this.valueColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap ?? () {},
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  value,
                  style: TextStyle(
                    color: valueColor,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  label,
                  style: const TextStyle(
                    color: AppColors.mutedText,
                    fontSize: 12,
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
