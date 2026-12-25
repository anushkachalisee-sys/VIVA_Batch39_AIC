import 'package:flutter/material.dart';
import 'package:viva/app/routes/app_routes.dart';
import 'package:viva/core/constants/colors.dart';
import '../models/listener_profile_summary.dart';

class AchievementsSection extends StatelessWidget {
  final ListenerProfileSummary profile;
  final VoidCallback? onSeeAllTap;

  const AchievementsSection({
    super.key,
    required this.profile,
    this.onSeeAllTap,
  });

  @override
  Widget build(BuildContext context) {
    if (profile.achievements.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section Title Header with "See All" action button
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              GestureDetector(
                onTap: () {
                  if (onSeeAllTap != null) {
                    onSeeAllTap!();
                  } else {
                    Navigator.pushNamed(context, AppRoutes.achievements);
                  }
                },
                child: const Text(
                  'Achievements',
                  style: TextStyle(
                    color: AppColors.primaryText,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              InkWell(
                onTap: () {
                  if (onSeeAllTap != null) {
                    onSeeAllTap!();
                  } else {
                    Navigator.pushNamed(context, AppRoutes.achievements);
                  }
                },
                borderRadius: BorderRadius.circular(12),
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                  child: Row(
                    children: [
                      Text(
                        'See All',
                        style: TextStyle(
                          color: AppColors.primaryPink,
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(width: 2),
                      Icon(
                        Icons.chevron_right_rounded,
                        color: AppColors.primaryPink,
                        size: 18,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Badge Row
          Wrap(
            spacing: 10.0,
            runSpacing: 8.0,
            children: profile.achievements.map((achievement) {
              final isTwin = achievement.type.toLowerCase() == 'twin';
              return GestureDetector(
                onTap: () {
                  Navigator.pushNamed(context, AppRoutes.achievements);
                },
                child: _buildAchievementBadge(
                  title: achievement.title,
                  icon: isTwin ? Icons.auto_awesome : Icons.explore_outlined,
                  accentColor: isTwin ? AppColors.primaryPink : AppColors.accentCyan,
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildAchievementBadge({
    required String title,
    required IconData icon,
    required Color accentColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: accentColor.withValues(alpha: 0.7), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: accentColor.withValues(alpha: 0.15),
            blurRadius: 6,
            spreadRadius: 0,
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: accentColor.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: accentColor,
              size: 14,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            title,
            style: const TextStyle(
              color: AppColors.primaryText,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

