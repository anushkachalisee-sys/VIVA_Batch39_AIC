import 'package:flutter/material.dart';
import 'package:viva/core/constants/colors.dart';

class CommunityStatsCard extends StatelessWidget {
  final String totalFollowers;
  final String newFollowers;
  final String engagementRate;

  const CommunityStatsCard({
    super.key,
    required this.totalFollowers,
    required this.newFollowers,
    required this.engagementRate,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(color: AppColors.cardBorder, width: 1.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Community Statistics',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.searchBackground,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'Last 30 days',
                  style: TextStyle(
                    color: AppColors.secondaryText,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatItem('Total Followers', totalFollowers, AppColors.accentCyan),
              _buildDivider(),
              _buildStatItem('New Followers', newFollowers, AppColors.success, isGrowth: true),
              _buildDivider(),
              _buildStatItem('Engagement', engagementRate, AppColors.primaryPink),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, Color color, {bool isGrowth = false}) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(
            color: AppColors.secondaryText,
            fontSize: 11,
          ),
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isGrowth) ...[
              const Icon(Icons.arrow_upward, color: AppColors.success, size: 12),
              const SizedBox(width: 2),
            ],
            Text(
              value,
              style: TextStyle(
                color: color,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDivider() {
    return Container(
      height: 30,
      width: 1,
      color: AppColors.cardBorder,
    );
  }
}
