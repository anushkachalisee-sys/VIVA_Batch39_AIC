import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:viva/core/constants/colors.dart';
import 'package:viva/app/routes/app_routes.dart';
import '../../data/models/artist_item.dart';
import '../viewmodels/artist_discovery_viewmodel.dart';
import '../viewmodels/artist_relations_viewmodel.dart';
import '../viewmodels/followed_artist_notification_provider.dart';

class FollowingArtistsScreen extends StatefulWidget {
  const FollowingArtistsScreen({super.key});

  @override
  State<FollowingArtistsScreen> createState() => _FollowingArtistsScreenState();
}

class _FollowingArtistsScreenState extends State<FollowingArtistsScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  bool _hasRequestedDiscoveryLoad = false;
  bool _hasRequestedRelationsLoad = false;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.trim();
      });
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final discoveryVm = _resolveDiscoveryViewModel(listen: false);
    if (!_hasRequestedDiscoveryLoad &&
        discoveryVm != null &&
        discoveryVm.status == ArtistDiscoveryStatus.initial &&
        !discoveryVm.isLoading) {
      _hasRequestedDiscoveryLoad = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          discoveryVm.loadArtists();
        }
      });
    }

    final relationsVm = _resolveRelationsViewModel(listen: false);
    if (!_hasRequestedRelationsLoad &&
        relationsVm != null &&
        relationsVm.activeUid != null &&
        relationsVm.status == ArtistRelationsStatus.initial &&
        !relationsVm.isLoading) {
      _hasRequestedRelationsLoad = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          relationsVm.loadRelationships();
        }
      });
    }
  }

  ArtistDiscoveryViewModel? _resolveDiscoveryViewModel({bool listen = false}) {
    try {
      return Provider.of<ArtistDiscoveryViewModel>(context, listen: listen);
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
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<ArtistItem> _getAllFollowedArtists(
    ArtistDiscoveryViewModel? discoveryVm,
    ArtistRelationsViewModel? relationsVm,
  ) {
    if (discoveryVm != null && relationsVm != null) {
      return discoveryVm.artists
          .where((artist) =>
              artist.isFirestoreBacked && relationsVm.isFollowing(artist.id))
          .toList();
    }
    return ArtistRepository.artists.where((a) => a.isFollowing).toList();
  }

  List<ArtistItem> _filterBySearch(List<ArtistItem> followed) {
    if (_searchQuery.isEmpty) {
      return followed;
    }
    final query = _searchQuery.toLowerCase();
    return followed.where((artist) {
      return artist.name.toLowerCase().contains(query) ||
          artist.genre.toLowerCase().contains(query);
    }).toList();
  }

  bool _isArtistFavourite(
    ArtistItem artist,
    ArtistRelationsViewModel? relationsVm,
  ) {
    if (relationsVm != null && artist.isFirestoreBacked) {
      return relationsVm.isFavourite(artist.id);
    }
    return artist.isFavourite;
  }

  Future<void> _toggleFavourite(ArtistItem artist) async {
    final relationsVm = _resolveRelationsViewModel(listen: false);
    if (relationsVm != null && artist.isFirestoreBacked) {
      if (relationsVm.isFavouritePending(artist.id)) return;
      final wasFavourite = relationsVm.isFavourite(artist.id);
      final success = await relationsVm.toggleFavourite(artist.id);
      if (!mounted) return;
      if (success) {
        _showSnackBar(
          !wasFavourite
              ? 'Added ${artist.name} to favourites'
              : 'Removed ${artist.name} from favourites',
        );
      } else {
        _showSnackBar(
          relationsVm.errorMessage ??
              'Unable to update favourite status. Please try again.',
        );
      }
      return;
    }

    setState(() {
      artist.isFavourite = !artist.isFavourite;
    });
    _showSnackBar(
      artist.isFavourite
          ? 'Added ${artist.name} to favourites'
          : 'Removed ${artist.name} from favourites',
    );
  }

  Future<void> _unfollowArtist(ArtistItem artist) async {
    final relationsVm = _resolveRelationsViewModel(listen: false);
    if (relationsVm != null && artist.isFirestoreBacked) {
      if (relationsVm.isFollowPending(artist.id)) return;
      final success = await relationsVm.toggleFollow(artist.id);
      if (!mounted) return;
      if (success) {
        _showSnackBar('Unfollowed ${artist.name}');
      } else {
        _showSnackBar(
          relationsVm.errorMessage ??
              'Unable to unfollow ${artist.name}. Please try again.',
        );
      }
      return;
    }

    setState(() {
      artist.isFollowing = false;
    });
    _showSnackBar('Unfollowed ${artist.name}');
  }

  void _confirmUnfollow(ArtistItem artist) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.cardBackground,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: AppColors.cardBorder),
          ),
          title: Text(
            'Unfollow ${artist.name}?',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            'You will no longer receive updates or new release notifications from ${artist.name}.',
            style: const TextStyle(
              color: AppColors.secondaryText,
              fontSize: 14,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text(
                'Cancel',
                style: TextStyle(color: AppColors.secondaryText),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                _unfollowArtist(artist);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryPink,
                minimumSize: const Size(80, 36),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text(
                'Unfollow',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        );
      },
    );
  }

  void _onArtistTap(ArtistItem artist) async {
    if (artist.isFirestoreBacked) {
      await Navigator.pushNamed(
        context,
        AppRoutes.artistViewProfile,
        arguments: artist.id,
      );
    } else {
      await Navigator.pushNamed(
        context,
        AppRoutes.artistProfile,
        arguments: artist,
      );
    }
    if (mounted) {
      setState(() {});
    }
  }

  void _retryLoad(
    ArtistDiscoveryViewModel? discoveryVm,
    ArtistRelationsViewModel? relationsVm,
  ) {
    discoveryVm?.refreshArtists();
    relationsVm?.loadRelationships(forceRefresh: true);
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message, style: const TextStyle(color: Colors.white)),
          backgroundColor: AppColors.surfaceElevated,
          duration: const Duration(seconds: 1),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final discoveryVm = _resolveDiscoveryViewModel(listen: true);
    final relationsVm = _resolveRelationsViewModel(listen: true);
    final allFollowed = _getAllFollowedArtists(discoveryVm, relationsVm);
    final displayedArtists = _filterBySearch(allFollowed);

    final isUsingProviders = discoveryVm != null && relationsVm != null;
    final isLoading = isUsingProviders &&
        ((discoveryVm.isLoading && discoveryVm.artists.isEmpty) ||
            (relationsVm.isLoading && relationsVm.followedArtistIds.isEmpty));
    final hasError = isUsingProviders &&
        !isLoading &&
        ((discoveryVm.hasError && discoveryVm.artists.isEmpty) ||
            (relationsVm.hasError &&
                relationsVm.followedArtistIds.isEmpty &&
                allFollowed.isEmpty));
    final errorMessage = discoveryVm?.hasError == true
        ? discoveryVm?.errorMessage
        : relationsVm?.errorMessage;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF141126),
              AppColors.background,
            ],
            stops: [0.0, 0.35],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // A. Header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.border),
                      ),
                      child: IconButton(
                        padding: EdgeInsets.zero,
                        icon: const Icon(Icons.arrow_back_ios_new, size: 16, color: Colors.white),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ),
                    Row(
                      children: [
                        Container(
                          width: 30,
                          height: 30,
                          decoration: const BoxDecoration(
                            gradient: AppColors.primaryGradient,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.people_alt_rounded, size: 15, color: Colors.white),
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'Following Artists',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        Builder(
                          builder: (context) {
                            int unread = 0;
                            try {
                              final notifProvider =
                                  Provider.of<FollowedArtistNotificationProvider>(
                                      context);
                              unread = notifProvider.unreadCount;
                            } catch (_) {}
                            return Stack(
                              clipBehavior: Clip.none,
                              children: [
                                Container(
                                  width: 38,
                                  height: 38,
                                  decoration: BoxDecoration(
                                    color: AppColors.surface,
                                    shape: BoxShape.circle,
                                    border: Border.all(color: AppColors.border),
                                  ),
                                  child: IconButton(
                                    padding: EdgeInsets.zero,
                                    icon: const Icon(Icons.notifications_outlined,
                                        size: 18, color: Colors.white),
                                    onPressed: () {
                                      Navigator.pushNamed(
                                        context,
                                        AppRoutes.followedArtistNotifications,
                                      );
                                    },
                                  ),
                                ),
                                if (unread > 0)
                                  Positioned(
                                    top: -2,
                                    right: -2,
                                    child: Container(
                                      padding: const EdgeInsets.all(4),
                                      decoration: const BoxDecoration(
                                        color: AppColors.primaryPink,
                                        shape: BoxShape.circle,
                                      ),
                                      constraints: const BoxConstraints(
                                          minWidth: 16, minHeight: 16),
                                      child: Text(
                                        '$unread',
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 9,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            );
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Subtitle & Count
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            "Artists you're keeping up with.",
                            style: TextStyle(
                              color: AppColors.secondaryText,
                              fontSize: 14,
                            ),
                          ),
                          Text(
                            '${allFollowed.length} followed',
                            style: const TextStyle(
                              color: AppColors.accentCyan,
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),

                      // B. Search Bar
                      if (allFollowed.isNotEmpty) ...[
                        Container(
                          decoration: BoxDecoration(
                            color: AppColors.searchBackground,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColors.searchBorder),
                          ),
                          child: TextField(
                            controller: _searchController,
                            style: const TextStyle(color: Colors.white, fontSize: 15),
                            decoration: InputDecoration(
                              hintText: 'Search followed artists...',
                              hintStyle: const TextStyle(color: AppColors.searchHint, fontSize: 14),
                              prefixIcon: const Icon(Icons.search, color: AppColors.searchHint, size: 20),
                              suffixIcon: _searchQuery.isNotEmpty
                                  ? IconButton(
                                      icon: const Icon(Icons.clear, color: AppColors.searchHint, size: 18),
                                      onPressed: () {
                                        _searchController.clear();
                                      },
                                    )
                                  : null,
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                      ],

                      // Content or Empty States
                      _buildBodyContent(
                        allFollowed,
                        displayedArtists,
                        discoveryVm: discoveryVm,
                        relationsVm: relationsVm,
                        isLoading: isLoading,
                        hasError: hasError,
                        errorMessage: errorMessage,
                      ),

                      const SizedBox(height: 30),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBodyContent(
    List<ArtistItem> allFollowed,
    List<ArtistItem> displayedArtists, {
    required ArtistDiscoveryViewModel? discoveryVm,
    required ArtistRelationsViewModel? relationsVm,
    required bool isLoading,
    required bool hasError,
    required String? errorMessage,
  }) {
    if (isLoading) {
      return const Padding(
        padding: EdgeInsets.only(top: 80.0),
        child: Center(
          child: CircularProgressIndicator(color: AppColors.primaryPink),
        ),
      );
    }

    if (hasError) {
      return Padding(
        padding: const EdgeInsets.only(top: 40.0),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.error_outline_rounded,
                size: 48,
                color: AppColors.mutedText,
              ),
              const SizedBox(height: 12),
              const Text(
                'Unable to load followed artists',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Text(
                  errorMessage ?? 'Please check your connection and try again.',
                  style: const TextStyle(
                    color: AppColors.secondaryText,
                    fontSize: 13,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => _retryLoad(discoveryVm, relationsVm),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (allFollowed.isEmpty) {
      return Padding(
        padding: const EdgeInsets.only(top: 40.0),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.border),
                ),
                child: const Icon(Icons.people_outline_rounded, size: 40, color: AppColors.accentCyan),
              ),
              const SizedBox(height: 20),
              const Text(
                "You're not following anyone yet.",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 32.0),
                child: Text(
                  "Discover and follow artists to keep up with their latest music, albums, and updates.",
                  style: TextStyle(
                    color: AppColors.secondaryText,
                    fontSize: 13,
                    height: 1.4,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 30),
              SizedBox(
                width: 220,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pushReplacementNamed(context, AppRoutes.discoverArtists);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryPurple,
                    foregroundColor: Colors.white,
                    minimumSize: const Size.fromHeight(46),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    'Discover Artists',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    } else if (displayedArtists.isEmpty) {
      return Padding(
        padding: const EdgeInsets.only(top: 40.0),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.search_off_rounded, size: 48, color: AppColors.mutedText),
              const SizedBox(height: 12),
              const Text(
                'No followed artists found',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Try searching with a different name or genre.',
                style: TextStyle(color: AppColors.secondaryText, fontSize: 13),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    } else {
      return Column(
        children: displayedArtists
            .map((artist) => _buildFollowedArtistCard(artist, relationsVm))
            .toList(),
      );
    }
  }

  Widget _buildFollowedArtistCard(
    ArtistItem artist,
    ArtistRelationsViewModel? relationsVm,
  ) {
    final isFavourite = _isArtistFavourite(artist, relationsVm);
    final isFavouritePending = relationsVm != null &&
        artist.isFirestoreBacked &&
        relationsVm.isFavouritePending(artist.id);
    final isFollowPending = relationsVm != null &&
        artist.isFirestoreBacked &&
        relationsVm.isFollowPending(artist.id);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder, width: 1),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: () => _onArtistTap(artist),
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: _buildArtistImage(
                    artist.imagePath,
                    width: 56,
                    height: 56,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              artist.name,
                              style: const TextStyle(
                                color: AppColors.primaryText,
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(Icons.verified, color: AppColors.accentCyan, size: 14),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              artist.genre,
                              style: const TextStyle(
                                color: AppColors.secondaryText,
                                fontSize: 12,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              '• ${artist.followerCount}',
                              style: const TextStyle(
                                color: AppColors.mutedText,
                                fontSize: 11,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    InkWell(
                      onTap: isFavouritePending
                          ? null
                          : () => _toggleFavourite(artist),
                      borderRadius: BorderRadius.circular(20),
                      child: Padding(
                        padding: const EdgeInsets.all(6.0),
                        child: Icon(
                          isFavourite ? Icons.favorite : Icons.favorite_border,
                          color: isFavourite ? AppColors.primaryPink : AppColors.secondaryText,
                          size: 20,
                        ),
                      ),
                    ),
                    const SizedBox(width: 2),
                    OutlinedButton(
                      onPressed: isFollowPending
                          ? null
                          : () => _confirmUnfollow(artist),
                      style: OutlinedButton.styleFrom(
                        backgroundColor: AppColors.unselectedChip,
                        side: const BorderSide(color: AppColors.border),
                        minimumSize: const Size(80, 32),
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text(
                        'Following',
                        style: TextStyle(
                          color: AppColors.primaryText,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildArtistImage(
    String path, {
    required double width,
    required double height,
  }) {
    final fallback = Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppColors.avatarPlaceholder,
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Icon(Icons.person, color: AppColors.secondaryText),
    );

    final trimmed = path.trim();
    if (trimmed.isEmpty) {
      return fallback;
    }
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return Image.network(
        trimmed,
        width: width,
        height: height,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => fallback,
      );
    }
    return Image.asset(
      trimmed,
      width: width,
      height: height,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => fallback,
    );
  }
}
