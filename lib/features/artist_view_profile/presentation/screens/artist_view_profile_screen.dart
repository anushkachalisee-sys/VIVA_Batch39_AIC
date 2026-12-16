import 'package:flutter/material.dart';
import 'package:viva/app/theme/app_dimensions.dart';
import 'package:viva/app/theme/app_text_styles.dart';
import 'package:viva/core/constants/colors.dart';
import 'package:viva/features/artist_view_profile/data/models/artist_view_profile_model.dart';
import 'package:viva/features/artist_view_profile/domain/entities/artist_view_profile_entity.dart';
import 'package:viva/features/artist_view_profile/presentation/widgets/artist_about_section.dart';
import 'package:viva/features/artist_view_profile/presentation/widgets/artist_community_card.dart';
import 'package:viva/features/artist_view_profile/presentation/widgets/artist_cover_header.dart';
import 'package:viva/features/artist_view_profile/presentation/widgets/artist_info_section.dart';
import 'package:viva/features/artist_view_profile/presentation/widgets/artist_updates_section.dart';
import 'package:viva/features/artist_view_profile/presentation/widgets/popular_songs_section.dart';
import 'package:viva/features/artist_view_profile/presentation/widgets/upcoming_events_section.dart';
import 'package:viva/features/sharing/presentation/widgets/share_song_bottom_sheet.dart';

/// US12: Viewing Artist Profiles & Updates.
/// Assembles modular profile sections for an artist using static mock data
/// and isolated local state for frontend-only interactions.
class ArtistViewProfileScreen extends StatefulWidget {
  final ArtistViewProfileEntity? artist;

  const ArtistViewProfileScreen({
    super.key,
    this.artist,
  });

  @override
  State<ArtistViewProfileScreen> createState() =>
      _ArtistViewProfileScreenState();
}

class _ArtistViewProfileScreenState extends State<ArtistViewProfileScreen> {
  bool _isFollowing = false;
  bool _isCommunityJoined = false;
  final Set<String> _likedUpdateIds = <String>{};

  ArtistViewProfileEntity get _artist =>
      widget.artist ?? ArtistViewProfileModel.lanaDelRey;

  // Isolated follow toggle for straightforward backend integration later.
  void _toggleFollow() {
    setState(() {
      _isFollowing = !_isFollowing;
    });
    _showFeedbackSnackBar(
      _isFollowing
          ? 'Following ${_artist.name}'
          : 'Unfollowed ${_artist.name}',
    );
  }

  void _handleBackTap() {
    if (Navigator.canPop(context)) {
      Navigator.pop(context);
      return;
    }
    _showFeedbackSnackBar('Already on ${_artist.name} profile');
  }

  void _handleShareTap() {
    ShareSongBottomSheet.show(context);
  }

  void _toggleUpdateLike(ArtistUpdateEntity update) {
    setState(() {
      if (_likedUpdateIds.contains(update.id)) {
        _likedUpdateIds.remove(update.id);
      } else {
        _likedUpdateIds.add(update.id);
      }
    });
  }

  void _toggleCommunityJoin() {
    setState(() {
      _isCommunityJoined = !_isCommunityJoined;
    });
    _showFeedbackSnackBar(
      _isCommunityJoined
          ? 'Joined ${_artist.community.name}'
          : 'Left ${_artist.community.name}',
    );
  }

  void _showFeedbackSnackBar(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message, style: AppTextStyles.body),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  void _showCommentsSheet(ArtistUpdateEntity update) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.cardBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppDimensions.cardRadius),
        ),
        side: BorderSide(color: AppColors.cardBorder),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppDimensions.space24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Comments (${update.commentsCount})',
                      style: AppTextStyles.heading3,
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(sheetContext),
                      icon: const Icon(
                        Icons.close_rounded,
                        color: AppColors.secondaryText,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppDimensions.space8),
                Text(
                  update.content,
                  style: AppTextStyles.bodySmall,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppDimensions.space16),
                const _PlaceholderCommentTile(
                  username: 'velvet_echoes',
                  comment: 'Cannot wait for the new acoustic arrangements!',
                  timeAgo: '1d ago',
                ),
                const SizedBox(height: AppDimensions.space12),
                const _PlaceholderCommentTile(
                  username: 'midnight_vinyl',
                  comment: 'Still listening to Summertime Sadness every night.',
                  timeAgo: '18h ago',
                ),
                const SizedBox(height: AppDimensions.space24),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(sheetContext),
                    child: const Text('Close'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showEventDetailsSheet(ArtistEventEntity event) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.cardBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppDimensions.cardRadius),
        ),
        side: BorderSide(color: AppColors.cardBorder),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppDimensions.space24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.accentCyan.withValues(alpha: 0.14),
                        borderRadius:
                            BorderRadius.circular(AppDimensions.radiusFull),
                      ),
                      child: Text(
                        event.ticketStatus.toUpperCase(),
                        style: const TextStyle(
                          color: AppColors.accentCyan,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.7,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(sheetContext),
                      icon: const Icon(
                        Icons.close_rounded,
                        color: AppColors.secondaryText,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppDimensions.space8),
                Text(event.title, style: AppTextStyles.heading3),
                const SizedBox(height: AppDimensions.space8),
                Row(
                  children: [
                    const Icon(
                      Icons.calendar_today_outlined,
                      size: 15,
                      color: AppColors.primaryPink,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        event.dateTimeLabel,
                        style: AppTextStyles.subtitle,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppDimensions.space8),
                Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: 16,
                      color: AppColors.primaryPink,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        event.venue,
                        style: AppTextStyles.subtitle,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppDimensions.space16),
                Text(
                  event.description,
                  style: AppTextStyles.body.copyWith(
                    color: AppColors.secondaryText,
                  ),
                ),
                const SizedBox(height: AppDimensions.space24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(sheetContext),
                    child: const Text('Done'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final artist = _artist;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.only(bottom: AppDimensions.space32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ArtistCoverHeader(
                coverAssetPath: artist.coverAssetPath,
                avatarAssetPath: artist.avatarAssetPath,
                genreBadge: artist.genreBadge,
                onBackTap: _handleBackTap,
                onShareTap: _handleShareTap,
              ),
              const SizedBox(height: AppDimensions.space12),
              ArtistInfoSection(
                artistName: artist.name,
                isVerified: artist.isVerified,
                genre: artist.genre,
                followersLabel: artist.followersLabel,
                isFollowing: _isFollowing,
                onFollowTap: _toggleFollow,
              ),
              const SizedBox(height: AppDimensions.space24),
              ArtistAboutSection(bio: artist.bio),
              const SizedBox(height: AppDimensions.space24),
              PopularSongsSection(
                songs: artist.popularSongs,
                onSongTap: (song) => _showFeedbackSnackBar(
                  'Playing "${song.title}" by ${song.artistName}',
                ),
              ),
              const SizedBox(height: AppDimensions.space24),
              ArtistUpdatesSection(
                updates: artist.latestUpdates,
                likedUpdateIds: _likedUpdateIds,
                onLikeToggle: _toggleUpdateLike,
                onCommentTap: _showCommentsSheet,
              ),
              const SizedBox(height: AppDimensions.space24),
              ArtistCommunityCard(
                community: artist.community,
                isJoined: _isCommunityJoined,
                onJoinTap: _toggleCommunityJoin,
              ),
              const SizedBox(height: AppDimensions.space24),
              UpcomingEventsSection(
                events: artist.upcomingEvents,
                onViewEventTap: _showEventDetailsSheet,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PlaceholderCommentTile extends StatelessWidget {
  final String username;
  final String comment;
  final String timeAgo;

  const _PlaceholderCommentTile({
    required this.username,
    required this.comment,
    required this.timeAgo,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: AppDimensions.cardPaddingSmall,
      decoration: BoxDecoration(
        color: AppColors.unselectedChip,
        borderRadius: BorderRadius.circular(AppDimensions.radiusM),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '@$username',
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.primaryText,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(timeAgo, style: AppTextStyles.caption),
            ],
          ),
          const SizedBox(height: 4),
          Text(comment, style: AppTextStyles.bodySmall),
        ],
      ),
    );
  }
}
