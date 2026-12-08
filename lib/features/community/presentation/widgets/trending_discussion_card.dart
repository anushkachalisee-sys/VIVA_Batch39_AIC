import 'package:flutter/material.dart';
import 'package:viva/core/constants/colors.dart';

class TrendingDiscussionModel {
  final String title;
  final String subtitle;
  final IconData icon;
  final LinearGradient gradient;

  TrendingDiscussionModel({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.gradient,
  });
}

class TrendingDiscussionCard extends StatelessWidget {
  final TrendingDiscussionModel discussion;
  final VoidCallback onTap;

  const TrendingDiscussionCard({
    super.key,
    required this.discussion,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 210,
        margin: const EdgeInsets.only(right: 12.0),
        padding: const EdgeInsets.all(14.0),
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(16.0),
          border: Border.all(color: AppColors.cardBorder, width: 1.0),
          gradient: LinearGradient(
            colors: [
              AppColors.cardBackground,
              AppColors.cardBackground.withValues(alpha: 0.8),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    gradient: discussion.gradient,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(discussion.icon, color: Colors.white, size: 18),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.primaryPurple.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'Trending',
                    style: TextStyle(
                      color: AppColors.primaryPurple,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              discussion.title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.people_outline, size: 14, color: AppColors.secondaryText),
                const SizedBox(width: 4),
                Text(
                  discussion.subtitle,
                  style: const TextStyle(
                    color: AppColors.secondaryText,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
