import 'package:flutter/material.dart';
import 'package:viva/core/constants/colors.dart';
import 'package:viva/features/community/data/models/reply_model.dart';

class ReplyItemWidget extends StatelessWidget {
  final ReplyModel reply;
  final VoidCallback onLikeTap;
  final VoidCallback onReplyTap;
  final bool isNested;

  const ReplyItemWidget({
    super.key,
    required this.reply,
    required this.onLikeTap,
    required this.onReplyTap,
    this.isNested = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(
        bottom: 12.0,
        left: isNested ? 28.0 : 0.0,
      ),
      padding: const EdgeInsets.all(12.0),
      decoration: BoxDecoration(
        color: isNested ? AppColors.unselectedChip.withValues(alpha: 0.5) : AppColors.cardBackground,
        borderRadius: BorderRadius.circular(14.0),
        border: Border.all(
          color: isNested ? AppColors.cardBorder.withValues(alpha: 0.5) : AppColors.cardBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (isNested)
            Row(
              children: const [
                Icon(Icons.subdirectory_arrow_right, size: 14, color: AppColors.accentCyan),
                SizedBox(width: 4),
                Text(
                  'Reply',
                  style: TextStyle(color: AppColors.accentCyan, fontSize: 10, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          if (isNested) const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 14,
                backgroundImage: AssetImage(reply.userProfileImage),
                backgroundColor: AppColors.avatarPlaceholder,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          reply.username,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          reply.timeAgo,
                          style: const TextStyle(
                            color: AppColors.secondaryText,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      reply.content,
                      style: const TextStyle(
                        color: AppColors.primaryText,
                        fontSize: 13,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        GestureDetector(
                          onTap: onLikeTap,
                          child: Row(
                            children: [
                              Icon(
                                reply.isLiked ? Icons.favorite : Icons.favorite_border,
                                size: 14,
                                color: reply.isLiked ? AppColors.primaryPink : AppColors.secondaryText,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${reply.likesCount}',
                                style: TextStyle(
                                  color: reply.isLiked ? AppColors.primaryPink : AppColors.secondaryText,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        GestureDetector(
                          onTap: onReplyTap,
                          child: const Text(
                            'Reply',
                            style: TextStyle(
                              color: AppColors.accentCyan,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (reply.nestedReplies.isNotEmpty) ...[
            const SizedBox(height: 10),
            ...reply.nestedReplies.map((nested) => ReplyItemWidget(
                  reply: nested,
                  isNested: true,
                  onLikeTap: () {},
                  onReplyTap: onReplyTap,
                )),
          ],
        ],
      ),
    );
  }
}
