import 'package:flutter/material.dart';
import 'package:viva/app/theme/app_dimensions.dart';
import 'package:viva/app/theme/app_text_styles.dart';
import 'package:viva/features/artist_view_profile/domain/entities/artist_view_profile_entity.dart';
import 'package:viva/features/artist_view_profile/presentation/widgets/artist_update_card.dart';

/// Displays the "Latest Updates" heading and a list of [ArtistUpdateCard] posts.
class ArtistUpdatesSection extends StatelessWidget {
  final List<ArtistUpdateEntity> updates;
  final Set<String> likedUpdateIds;
  final ValueChanged<ArtistUpdateEntity> onLikeToggle;
  final ValueChanged<ArtistUpdateEntity> onCommentTap;

  const ArtistUpdatesSection({
    super.key,
    required this.updates,
    required this.likedUpdateIds,
    required this.onLikeToggle,
    required this.onCommentTap,
  });

  @override
  Widget build(BuildContext context) {
    if (updates.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.horizontalScreenPadding,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Latest Updates',
            style: AppTextStyles.heading3,
          ),
          const SizedBox(height: AppDimensions.space12),
          for (int i = 0; i < updates.length; i++) ...[
            if (i > 0) const SizedBox(height: AppDimensions.space12),
            ArtistUpdateCard(
              update: updates[i],
              isLiked: likedUpdateIds.contains(updates[i].id),
              displayLikesCount: updates[i].likesCount +
                  (likedUpdateIds.contains(updates[i].id) ? 1 : 0),
              onLikeTap: () => onLikeToggle(updates[i]),
              onCommentTap: () => onCommentTap(updates[i]),
            ),
          ],
        ],
      ),
    );
  }
}
