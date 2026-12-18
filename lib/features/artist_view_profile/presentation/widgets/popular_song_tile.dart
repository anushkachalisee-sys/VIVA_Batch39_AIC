import 'package:flutter/material.dart';
import 'package:viva/app/theme/app_dimensions.dart';
import 'package:viva/app/theme/app_text_styles.dart';
import 'package:viva/core/constants/colors.dart';
import 'package:viva/features/artist_view_profile/domain/entities/artist_view_profile_entity.dart';
import 'package:viva/features/sharing/data/models/shared_song_model.dart';
import 'package:viva/features/sharing/presentation/widgets/share_song_bottom_sheet.dart';
import 'package:viva/features/artist_view_profile/presentation/widgets/artist_image.dart';

/// Reusable row card displaying a single popular track with thumbnail artwork,
/// title, artist/album subtitle, popularity score badge, and share button.
class PopularSongTile extends StatelessWidget {
  final ArtistSongEntity song;
  final Color accentTint;
  final VoidCallback? onTap;
  final VoidCallback? onShareTap;

  const PopularSongTile({
    super.key,
    required this.song,
    this.accentTint = AppColors.primaryPurple,
    this.onTap,
    this.onShareTap,
  });

  void _handleShare(BuildContext context) {
    if (onShareTap != null) {
      onShareTap!();
    } else {
      final sharedSong = SharedSongModel(
        id: song.id,
        title: song.title,
        artist: song.artistName,
        releaseInfo: '${song.albumTitle} · Single',
        albumArt: song.thumbnailAssetPath,
        duration: '3:42',
        shareUrl: 'viva.fm/s/${song.title.toLowerCase().replaceAll(' ', '-')}',
        sharedBy: 'Anushka',
        sharedByAvatar: song.thumbnailAssetPath,
        categoryBadge: 'SONG',
        description: 'Track by ${song.artistName} from the album "${song.albumTitle}".',
      );
      ShareSongBottomSheet.show(context, song: sharedSong);
    }
  }

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(AppDimensions.radiusM + 2);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: borderRadius,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: AppColors.cardBackground,
            borderRadius: borderRadius,
            border: Border.all(color: AppColors.cardBorder),
          ),
          child: Row(
            children: [
              _SongThumbnail(
                assetPath: song.thumbnailAssetPath,
                accentTint: accentTint,
              ),
              const SizedBox(width: AppDimensions.space12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      song.title,
                      style: AppTextStyles.body.copyWith(
                        fontWeight: FontWeight.w600,
                        fontSize: 14.5,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${song.artistName} • ${song.albumTitle}',
                      style: AppTextStyles.bodySmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppDimensions.space8),
              _PopularityBadge(score: song.popularityScore),
              IconButton(
                icon: const Icon(
                  Icons.share_outlined,
                  color: AppColors.secondaryText,
                  size: 18,
                ),
                onPressed: () => _handleShare(context),
                padding: const EdgeInsets.all(4),
                constraints: const BoxConstraints(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SongThumbnail extends StatelessWidget {
  final String assetPath;
  final Color accentTint;

  const _SongThumbnail({
    required this.assetPath,
    required this.accentTint,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 46,
      height: 46,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppDimensions.badgeRadius),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppDimensions.badgeRadius - 1),
        child: Stack(
          fit: StackFit.expand,
          children: [
            ArtistImage(
              path: assetPath,
              fit: BoxFit.cover,
              fallbackBuilder: (context) {
                return Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [accentTint, AppColors.primaryPurple],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: const Icon(
                    Icons.music_note_rounded,
                    color: AppColors.primaryText,
                    size: 20,
                  ),
                );
              },
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    accentTint.withValues(alpha: 0.35),
                    AppColors.background.withValues(alpha: 0.25),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PopularityBadge extends StatelessWidget {
  final int score;

  const _PopularityBadge({required this.score});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.accentCyan.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
        border: Border.all(
          color: AppColors.accentCyan.withValues(alpha: 0.35),
        ),
      ),
      child: Text(
        '$score',
        style: const TextStyle(
          color: AppColors.accentCyan,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
