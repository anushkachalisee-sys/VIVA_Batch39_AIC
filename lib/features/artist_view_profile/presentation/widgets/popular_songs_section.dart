import 'package:flutter/material.dart';
import 'package:viva/app/theme/app_dimensions.dart';
import 'package:viva/app/theme/app_text_styles.dart';
import 'package:viva/core/constants/colors.dart';
import 'package:viva/features/artist_view_profile/domain/entities/artist_view_profile_entity.dart';
import 'package:viva/features/artist_view_profile/presentation/widgets/popular_song_tile.dart';

/// Displays the "Popular" section heading and a list of [PopularSongTile] items.
class PopularSongsSection extends StatelessWidget {
  final List<ArtistSongEntity> songs;
  final ValueChanged<ArtistSongEntity>? onSongTap;

  const PopularSongsSection({
    super.key,
    required this.songs,
    this.onSongTap,
  });

  static const List<Color> _trackAccents = [
    AppColors.primaryPurple,
    AppColors.primaryPink,
    AppColors.accentCyan,
    AppColors.accentCoral,
  ];

  @override
  Widget build(BuildContext context) {
    if (songs.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.horizontalScreenPadding,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Popular',
            style: AppTextStyles.heading3,
          ),
          const SizedBox(height: AppDimensions.space12),
          for (int i = 0; i < songs.length; i++) ...[
            if (i > 0) const SizedBox(height: 10),
            PopularSongTile(
              song: songs[i],
              accentTint: _trackAccents[i % _trackAccents.length],
              onTap: onSongTap == null ? null : () => onSongTap!(songs[i]),
            ),
          ],
        ],
      ),
    );
  }
}
