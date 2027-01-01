import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:viva/app/theme/app_dimensions.dart';
import 'package:viva/app/theme/app_text_styles.dart';
import 'package:viva/core/constants/colors.dart';
import 'package:viva/features/artist_view_profile/data/models/artist_view_profile_model.dart';
import 'package:viva/features/artist_view_profile/domain/entities/artist_view_profile_entity.dart';
import 'package:viva/features/artist_view_profile/presentation/viewmodels/artist_view_profile_viewmodel.dart';
import 'package:viva/features/artist_view_profile/presentation/widgets/artist_about_section.dart';
import 'package:viva/features/artist_view_profile/presentation/widgets/artist_community_card.dart';
import 'package:viva/features/artist_view_profile/presentation/widgets/artist_cover_header.dart';
import 'package:viva/features/artist_view_profile/presentation/widgets/artist_info_section.dart';
import 'package:viva/features/artist_view_profile/presentation/widgets/artist_updates_section.dart';
import 'package:viva/features/artist_view_profile/presentation/widgets/popular_songs_section.dart';
import 'package:viva/features/artist_view_profile/presentation/widgets/upcoming_events_section.dart';
import 'package:viva/features/music_discovery/presentation/viewmodels/artist_relations_viewmodel.dart';
import 'package:viva/features/sharing/presentation/widgets/share_song_bottom_sheet.dart';

/// US12: Viewing Artist Profiles & Updates.
/// Connects to [ArtistViewProfileViewModel] to display real artist data
/// retrieved via Clean Architecture from Cloud Firestore.
class ArtistViewProfileScreen extends StatefulWidget {
  final ArtistViewProfileEntity? artist;
  final String? artistId;

  const ArtistViewProfileScreen({
    super.key,
    this.artist,
    this.artistId,
  });

  @override
  State<ArtistViewProfileScreen> createState() =>
      _ArtistViewProfileScreenState();
}

class _ArtistViewProfileScreenState extends State<ArtistViewProfileScreen> {
  bool _isFollowing = false;
  bool _isFavourite = false;
  bool _isCommunityJoined = false;
  final Set<String> _likedUpdateIds = <String>{};
  bool _hasRequestedLoad = false;
  bool _hasRequestedRelationsLoad = false;

  ArtistViewProfileViewModel? _resolveViewModel({bool listen = false}) {
    try {
      return Provider.of<ArtistViewProfileViewModel>(context, listen: listen);
    } on ProviderNotFoundException {
      return null;
    }
  }

  ArtistRelationsViewModel? _resolveRelationsViewModel({bool listen = false}) {
    try {
      return Provider.of<ArtistRelationsViewModel>(context, listen: listen);
    } on ProviderNotFoundException {
      return null;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.artist != null) {
      return;
    }

    final viewModel = _resolveViewModel(listen: false);
    if (!_hasRequestedLoad && viewModel != null) {
      _hasRequestedLoad = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          viewModel.loadProfile(artistId: widget.artistId);
        }
      });
    }

    final relationsViewModel = _resolveRelationsViewModel(listen: false);
    if (!_hasRequestedRelationsLoad &&
        relationsViewModel != null &&
        relationsViewModel.activeUid != null &&
        relationsViewModel.status == ArtistRelationsStatus.initial &&
        !relationsViewModel.isLoading) {
      _hasRequestedRelationsLoad = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          relationsViewModel.loadRelationships();
        }
      });
    }
  }

  bool _isFirestoreBackedArtist(
    ArtistViewProfileEntity artist,
    ArtistViewProfileViewModel? profileVm,
  ) {
    if (widget.artist != null || profileVm == null || profileVm.profile == null) {
      return false;
    }
    final trimmedId = artist.id.trim();
    return trimmedId.isNotEmpty &&
        trimmedId != ArtistViewProfileModel.lanaDelRey.id;
  }

  ArtistViewProfileEntity? _activeArtist(ArtistViewProfileViewModel? vm) {
    if (widget.artist != null) return widget.artist;
    if (vm != null) return vm.profile;
    return ArtistViewProfileModel.lanaDelRey;
  }

  Future<void> _toggleFollow(
    ArtistViewProfileEntity artist,
    ArtistViewProfileViewModel? profileVm,
  ) async {
    final relationsVm = _resolveRelationsViewModel(listen: false);
    if (relationsVm != null && _isFirestoreBackedArtist(artist, profileVm)) {
      if (relationsVm.isFollowPending(artist.id)) return;
      final wasFollowing = relationsVm.isFollowing(artist.id);
      final success = await relationsVm.toggleFollow(artist.id);
      if (!mounted) return;
      if (success) {
        _showFeedbackSnackBar(
          !wasFollowing
              ? 'Following ${artist.name}'
              : 'Unfollowed ${artist.name}',
        );
        try {
          await profileVm?.refreshProfile();
        } catch (_) {
          // Preserve successful follow/unfollow state even if profile refresh fails.
        }
      } else {
        _showFeedbackSnackBar(
          relationsVm.errorMessage ??
              'Unable to update follow status. Please try again.',
        );
      }
      return;
    } // Closes the Firestore if block.

    // Fallback for non-Firestore artists.
    setState(() {
      _isFollowing = !_isFollowing;
    });
    _showFeedbackSnackBar(
      _isFollowing
          ? 'Following ${artist.name}'
          : 'Unfollowed ${artist.name}',
    );
  }

  Future<void> _toggleFavourite(
    ArtistViewProfileEntity artist,
    ArtistViewProfileViewModel? profileVm,
  ) async {
    final relationsVm = _resolveRelationsViewModel(listen: false);
    if (relationsVm != null && _isFirestoreBackedArtist(artist, profileVm)) {
      if (relationsVm.isFavouritePending(artist.id)) return;
      final wasFavourite = relationsVm.isFavourite(artist.id);
      final success = await relationsVm.toggleFavourite(artist.id);
      if (!mounted) return;
      if (success) {
        _showFeedbackSnackBar(
          !wasFavourite
              ? 'Added ${artist.name} to favourites'
              : 'Removed ${artist.name} from favourites',
        );
      } else {
        _showFeedbackSnackBar(
          relationsVm.errorMessage ??
              'Unable to update favourite status. Please try again.',
        );
      }
      return;
    }

    // Fallback for non-Firestore artists.
    setState(() {
      _isFavourite = !_isFavourite;
    });
    _showFeedbackSnackBar(
      _isFavourite
          ? 'Added ${artist.name} to favourites'
          : 'Removed ${artist.name} from favourites',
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

  void _handleBackTap(ArtistViewProfileEntity? artist) {
    if (Navigator.canPop(context)) {
      Navigator.pop(context);
      return;
    }
    if (artist != null) {
      _showFeedbackSnackBar('Already on ${artist.name} profile');
    }
  }

  void _handleShareTap(ArtistViewProfileEntity artist) {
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

  void _toggleCommunityJoin(ArtistViewProfileEntity artist) {
    setState(() {
      _isCommunityJoined = !_isCommunityJoined;
    });
    _showFeedbackSnackBar(
      _isCommunityJoined
          ? 'Joined ${artist.community.name}'
          : 'Left ${artist.community.name}',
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
    final viewModel = widget.artist != null
        ? null
        : _resolveViewModel(listen: true);
    final relationsViewModel = widget.artist != null
        ? null
        : _resolveRelationsViewModel(listen: true);
    final artist = _activeArtist(viewModel);

    if (viewModel != null && artist == null) {
      if (viewModel.isLoading ||
          viewModel.status == ArtistViewProfileStatus.initial) {
        return Scaffold(
          backgroundColor: AppColors.background,
          body: SafeArea(
            child: _ProfileStateView(
              icon: null,
              title: 'Loading artist profile...',
              message: 'Fetching artist details, songs, and updates.',
              onBackTap: () => _handleBackTap(null),
            ),
          ),
        );
      }

      if (viewModel.hasError) {
        return Scaffold(
          backgroundColor: AppColors.background,
          body: SafeArea(
            child: _ProfileStateView(
              icon: Icons.error_outline_rounded,
              title: 'Unable to load artist',
              message: viewModel.errorMessage ??
                  'Something went wrong while loading this profile.',
              actionLabel: 'Retry',
              onActionTap: viewModel.refreshProfile,
              onBackTap: () => _handleBackTap(null),
            ),
          ),
        );
      }

      return Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: _ProfileStateView(
            icon: Icons.person_search_rounded,
            title: 'Artist profile not found',
            message: 'This artist profile is unavailable or has not been created yet.',
            actionLabel: 'Refresh',
            onActionTap: viewModel.refreshProfile,
            onBackTap: () => _handleBackTap(null),
          ),
        ),
      );
    }

    final resolvedArtist = artist!;
    final isFirestoreArtist =
        _isFirestoreBackedArtist(resolvedArtist, viewModel);
    final isFollowing = (isFirestoreArtist && relationsViewModel != null)
        ? relationsViewModel.isFollowing(resolvedArtist.id)
        : _isFollowing;
    final isFavourite = (isFirestoreArtist && relationsViewModel != null)
        ? relationsViewModel.isFavourite(resolvedArtist.id)
        : _isFavourite;
    final isFavouritePending = isFirestoreArtist &&
        relationsViewModel != null &&
        relationsViewModel.isFavouritePending(resolvedArtist.id);

    final scrollContent = SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(
        parent: BouncingScrollPhysics(),
      ),
      padding: const EdgeInsets.only(bottom: AppDimensions.space32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ArtistCoverHeader(
            coverAssetPath: resolvedArtist.coverAssetPath,
            avatarAssetPath: resolvedArtist.avatarAssetPath,
            genreBadge: resolvedArtist.genreBadge,
            onBackTap: () => _handleBackTap(resolvedArtist),
            onShareTap: () => _handleShareTap(resolvedArtist),
          ),
          const SizedBox(height: AppDimensions.space12),
          ArtistInfoSection(
            artistName: resolvedArtist.name,
            isVerified: resolvedArtist.isVerified,
            genre: resolvedArtist.genre,
            followersLabel: resolvedArtist.followersLabel,
            isFollowing: isFollowing,
            onFollowTap: () => _toggleFollow(resolvedArtist, viewModel),
            isFavourite: isFavourite,
            isFavouritePending: isFavouritePending,
            onFavouriteTap: () => _toggleFavourite(resolvedArtist, viewModel),
          ),
          const SizedBox(height: AppDimensions.space24),
          ArtistAboutSection(bio: resolvedArtist.bio),
          const SizedBox(height: AppDimensions.space24),
          PopularSongsSection(
            songs: resolvedArtist.popularSongs,
            onSongTap: (song) => _showFeedbackSnackBar(
              'Playing "${song.title}" by ${song.artistName}',
            ),
          ),
          const SizedBox(height: AppDimensions.space24),
          ArtistUpdatesSection(
            updates: resolvedArtist.latestUpdates,
            likedUpdateIds: _likedUpdateIds,
            onLikeToggle: _toggleUpdateLike,
            onCommentTap: _showCommentsSheet,
          ),
          const SizedBox(height: AppDimensions.space24),
          ArtistCommunityCard(
            community: resolvedArtist.community,
            isJoined: _isCommunityJoined,
            onJoinTap: () => _toggleCommunityJoin(resolvedArtist),
          ),
          const SizedBox(height: AppDimensions.space24),
          UpcomingEventsSection(
            events: resolvedArtist.upcomingEvents,
            onViewEventTap: _showEventDetailsSheet,
          ),
        ],
      ),
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: viewModel != null
            ? RefreshIndicator(
                color: AppColors.primaryPink,
                backgroundColor: AppColors.cardBackground,
                onRefresh: viewModel.refreshProfile,
                child: scrollContent,
              )
            : scrollContent,
      ),
    );
  }
}

class _ProfileStateView extends StatelessWidget {
  final IconData? icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onActionTap;
  final VoidCallback onBackTap;

  const _ProfileStateView({
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onActionTap,
    required this.onBackTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppDimensions.horizontalScreenPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconButton(
            onPressed: onBackTap,
            icon: const Icon(
              Icons.arrow_back_rounded,
              color: AppColors.primaryText,
            ),
          ),
          Expanded(
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon == null)
                    const CircularProgressIndicator(
                      color: AppColors.primaryPink,
                    )
                  else
                    Icon(
                      icon,
                      size: 48,
                      color: AppColors.secondaryText,
                    ),
                  const SizedBox(height: AppDimensions.space16),
                  Text(
                    title,
                    style: AppTextStyles.heading3,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppDimensions.space8),
                  Text(
                    message,
                    style: AppTextStyles.subtitle,
                    textAlign: TextAlign.center,
                  ),
                  if (actionLabel != null && onActionTap != null) ...[
                    const SizedBox(height: AppDimensions.space24),
                    ElevatedButton(
                      onPressed: onActionTap,
                      child: Text(actionLabel!),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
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
