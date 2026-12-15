import 'package:flutter/material.dart';
import 'package:viva/core/constants/colors.dart';
import 'package:viva/features/community/data/models/discussion_model.dart';

class DiscussionCard extends StatelessWidget {
  final DiscussionModel discussion;
  final VoidCallback onTap;
  final VoidCallback onLikeTap;

  const DiscussionCard({
    super.key,
    required this.discussion,
    required this.onTap,
    required this.onLikeTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 14.0),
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
                Row(
                  children: [
                    CircleAvatar(
                      radius: 16,
                      backgroundImage: AssetImage(discussion.userProfileImage),
                      backgroundColor: AppColors.avatarPlaceholder,
                    ),
                    const SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${discussion.username} · ${discussion.timeAgo}',
                          style: const TextStyle(
                            color: AppColors.secondaryText,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.unselectedChip,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.unselectedChipBorder),
                  ),
                  child: Text(
                    discussion.category,
                    style: const TextStyle(
                      color: AppColors.secondaryText,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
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
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              discussion.openingMessage,
              style: const TextStyle(
                color: AppColors.secondaryText,
                fontSize: 13,
                height: 1.3,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    GestureDetector(
                      onTap: onLikeTap,
                      child: Row(
                        children: [
                          Icon(
                            discussion.isLiked ? Icons.favorite : Icons.favorite_border,
                            size: 16,
                            color: discussion.isLiked ? AppColors.primaryPink : AppColors.secondaryText,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '${discussion.likesCount}',
                            style: TextStyle(
                              color: discussion.isLiked ? AppColors.primaryPink : AppColors.secondaryText,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 18),
                    Row(
                      children: [
                        const Icon(Icons.chat_bubble_outline, size: 16, color: AppColors.secondaryText),
                        const SizedBox(width: 6),
                        Text(
                          '${discussion.repliesCount} replies',
                          style: const TextStyle(
                            color: AppColors.secondaryText,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const Icon(Icons.chevron_right, color: AppColors.secondaryText, size: 20),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
