import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:viva/core/constants/app_assets.dart';
import 'package:viva/core/constants/colors.dart';
import 'package:viva/app/routes/app_routes.dart';
import '../../data/models/artist_item.dart';
import '../viewmodels/artist_discovery_viewmodel.dart';
import '../viewmodels/artist_relations_viewmodel.dart';
import '../viewmodels/followed_artist_notification_provider.dart';

class DiscoverArtistsScreen extends StatefulWidget {
  const DiscoverArtistsScreen({super.key});

  @override
  State<DiscoverArtistsScreen> createState() => _DiscoverArtistsScreenState();
}

class _DiscoverArtistsScreenState extends State<DiscoverArtistsScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedGenre = 'All';
  bool _hasRequestedLoad = false;
  bool _hasRequestedRelationsLoad = false;

  final List<String> _genres = [
    'All',
    'Pop',
    'Alternative',
    'Hip-Hop',
    'R&B',
    'Indie',
    'Electronic',
    'Nepali',
  ];

  final List<ArtistItem> _artists = [
    ArtistItem(
      id: '1',
      name: 'The Weeknd',
      genre: 'Pop',
      followerCount: '54.2M followers',
      imagePath: AppAssets.theWeekend,
      description: 'Global pop icon known for dark, atmospheric synth-pop anthems.',
      isFollowing: true,
      isFavourite: true,
      isFeatured: true,
    ),
    ArtistItem(
      id: '2',
      name: 'Ariana Grande',
      genre: 'Alternative Pop',
      followerCount: '48.9M followers',
      imagePath: AppAssets.arianaGrande,
      description: 'Powerhouse vocals blending R&B, alternative pop, and catchy hooks.',
      isFollowing: false,
      isFavourite: true,
      isFeatured: true,
    ),
    ArtistItem(
      id: '3',
      name: 'Daniel Caesar',
      genre: 'Indie Pop',
      followerCount: '12.4M followers',
      imagePath: AppAssets.danielCaesar,
      description: 'Soulful neo-soul and indie artist with mesmerising vocal delivery.',
      isFollowing: false,
      isFavourite: false,
      isFeatured: false,
    ),
    ArtistItem(
      id: '4',
      name: 'Justin Bieber',
      genre: 'R&B',
      followerCount: '62.1M followers',
      imagePath: AppAssets.justinBieber,
      description: 'Superstar charting global hits across pop, R&B, and electronic dance.',
      isFollowing: true,
      isFavourite: false,
      isFeatured: false,
    ),
    ArtistItem(
      id: '5',
      name: 'Lana Del Rey',
      genre: 'Electronic',
      followerCount: '28.3M followers',
      imagePath: AppAssets.lanaDelRey,
      description: 'Cinematic pop auteur crafting melancholic and ethereal soundscapes.',
      isFollowing: false,
      isFavourite: true,
      isFeatured: false,
    ),
    ArtistItem(
      id: '6',
      name: 'SZA',
      genre: 'Nepali Pop',
      followerCount: '31.5M followers',
      imagePath: AppAssets.sza,
      description: 'Genre-bending sensation fusing soulful melodies with contemporary rhythms.',
      isFollowing: false,
      isFavourite: false,
      isFeatured: false,
    ),
  ];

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
    final viewModel = _resolveViewModel(listen: false);
    if (!_hasRequestedLoad && viewModel != null) {
      _hasRequestedLoad = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          viewModel.loadArtists();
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

  ArtistDiscoveryViewModel? _resolveViewModel({bool listen = false}) {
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

  List<ArtistItem> _filterArtists(List<ArtistItem> source) {
    return source.where((artist) {
      final matchesSearch = artist.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          artist.genre.toLowerCase().contains(_searchQuery.toLowerCase());
      final matchesGenre = _selectedGenre == 'All' ||
          artist.genre.toLowerCase().contains(_selectedGenre.toLowerCase());
      return matchesSearch && matchesGenre;
    }).toList();
  }

  bool _isArtistFollowing(
    ArtistItem artist,
    ArtistRelationsViewModel? relationsVm,
  ) {
    if (relationsVm != null && artist.isFirestoreBacked) {
      return relationsVm.isFollowing(artist.id);
    }
    return artist.isFollowing;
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

  void _showFeedbackSnackBar(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            message,
            style: const TextStyle(color: Colors.white),
          ),
          backgroundColor: AppColors.surfaceElevated,
          duration: const Duration(seconds: 1),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  Future<void> _toggleFollow(ArtistItem artist) async {
    final relationsVm = _resolveRelationsViewModel(listen: false);
    if (relationsVm != null && artist.isFirestoreBacked) {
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
      } else {
        _showFeedbackSnackBar(
          relationsVm.errorMessage ??
              'Unable to update follow status. Please try again.',
        );
      }
      return;
    }

    setState(() {
      artist.isFollowing = !artist.isFollowing;
    });
    _showFeedbackSnackBar(
      artist.isFollowing
          ? 'Following ${artist.name}'
          : 'Unfollowed ${artist.name}',
    );
  }

  Future<void> _toggleFavourite(ArtistItem artist) async {
    final relationsVm = _resolveRelationsViewModel(listen: false);
    if (relationsVm != null && artist.isFirestoreBacked) {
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

    setState(() {
      artist.isFavourite = !artist.isFavourite;
    });
    _showFeedbackSnackBar(
      artist.isFavourite
          ? 'Added ${artist.name} to favourites'
          : 'Removed ${artist.name} from favourites',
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

  @override
  Widget build(BuildContext context) {
    final viewModel = _resolveViewModel(listen: true);
    final relationsViewModel = _resolveRelationsViewModel(listen: true);
    final sourceArtists = viewModel != null ? viewModel.artists : _artists;
    final displayArtists = _filterArtists(sourceArtists);
    final featuredList = displayArtists.where((a) => a.isFeatured).toList();
    final recommendedList = displayArtists.where((a) => !a.isFeatured).toList();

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
              // 1. Header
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
                          child: const Icon(Icons.auto_awesome, size: 15, color: Colors.white),
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'Discover Artists',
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
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            shape: BoxShape.circle,
                            border: Border.all(color: AppColors.border),
                          ),
                          child: IconButton(
                            padding: EdgeInsets.zero,
                            icon: const Icon(Icons.people_alt_outlined, size: 16, color: AppColors.accentCyan),
                            onPressed: () async {
                              await Navigator.pushNamed(context, AppRoutes.followingArtists);
                              setState(() {});
                            },
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            shape: BoxShape.circle,
                            border: Border.all(color: AppColors.border),
                          ),
                          child: IconButton(
                            padding: EdgeInsets.zero,
                            icon: const Icon(Icons.favorite_border, size: 16, color: AppColors.primaryPink),
                            onPressed: () async {
                              await Navigator.pushNamed(context, AppRoutes.favouriteArtists);
                              setState(() {});
                            },
                          ),
                        ),
                        const SizedBox(width: 8),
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
                                  width: 36,
                                  height: 36,
                                  decoration: BoxDecoration(
                                    color: AppColors.surface,
                                    shape: BoxShape.circle,
                                    border: Border.all(color: AppColors.border),
                                  ),
                                  child: IconButton(
                                    padding: EdgeInsets.zero,
                                    icon: const Icon(
                                      Icons.notifications_outlined,
                                      size: 16,
                                      color: Colors.white,
                                    ),
                                    onPressed: () async {
                                      await Navigator.pushNamed(
                                        context,
                                        AppRoutes.followedArtistNotifications,
                                      );
                                      if (mounted) setState(() {});
                                    },
                                  ),
                                ),
                                if (unread > 0)
                                  Positioned(
                                    top: -2,
                                    right: -2,
                                    child: Container(
                                      padding: const EdgeInsets.all(3),
                                      decoration: const BoxDecoration(
                                        color: AppColors.primaryPink,
                                        shape: BoxShape.circle,
                                      ),
                                      constraints: const BoxConstraints(
                                        minWidth: 14,
                                        minHeight: 14,
                                      ),
                                      child: Text(
                                        '$unread',
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 8,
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

              // Scrollable Body
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Subtitle
                      const Text(
                        'Find artists that match your sound.',
                        style: TextStyle(
                          color: AppColors.secondaryText,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 18),

                      // B. Search Bar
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
                            hintText: 'Search artists by name...',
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

                      // C. Genre Filters
                      SizedBox(
                        height: 38,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          physics: const BouncingScrollPhysics(),
                          itemCount: _genres.length,
                          separatorBuilder: (context, index) => const SizedBox(width: 8),
                          itemBuilder: (context, index) {
                            final genre = _genres[index];
                            final isSelected = _selectedGenre == genre;
                            return GestureDetector(
                              onTap: () {
                                setState(() {
                                  _selectedGenre = genre;
                                });
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                decoration: BoxDecoration(
                                  gradient: isSelected ? AppColors.primaryGradient : null,
                                  color: isSelected ? null : AppColors.unselectedChip,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: isSelected ? Colors.transparent : AppColors.unselectedChipBorder,
                                  ),
                                ),
                                child: Center(
                                  child: Text(
                                    genre,
                                    style: TextStyle(
                                      color: isSelected ? Colors.white : AppColors.secondaryText,
                                      fontSize: 13,
                                      fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Loading / Error / Empty state check
                      if (viewModel != null &&
                          (viewModel.isLoading ||
                              viewModel.status ==
                                  ArtistDiscoveryStatus.initial)) ...[
                        const SizedBox(height: 60),
                        const Center(
                          child: CircularProgressIndicator(
                            color: AppColors.primaryPink,
                          ),
                        ),
                      ] else if (viewModel != null && viewModel.hasError) ...[
                        const SizedBox(height: 40),
                        Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.error_outline_rounded,
                                  size: 48, color: AppColors.mutedText),
                              const SizedBox(height: 12),
                              const Text(
                                'Unable to load artists',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                viewModel.errorMessage ??
                                    'Please check your connection and try again.',
                                style: const TextStyle(
                                    color: AppColors.secondaryText,
                                    fontSize: 13),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 16),
                              ElevatedButton(
                                onPressed: viewModel.refreshArtists,
                                child: const Text('Retry'),
                              ),
                            ],
                          ),
                        ),
                      ] else if (displayArtists.isEmpty) ...[
                        const SizedBox(height: 40),
                        Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.search_off_rounded, size: 48, color: AppColors.mutedText),
                              const SizedBox(height: 12),
                              const Text(
                                'No artists found',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                'Try searching for something else or changing genre.',
                                style: TextStyle(color: AppColors.secondaryText, fontSize: 13),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      ] else ...[
                        // D. Featured Artists Section
                        if (featuredList.isNotEmpty) ...[
                          const Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Featured Artists',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          ...featuredList.map(
                            (artist) =>
                                _buildFeaturedCard(artist, relationsViewModel),
                          ),
                          const SizedBox(height: 24),
                        ],

                        // E. Recommended Artists Section
                        if (recommendedList.isNotEmpty || (_selectedGenre == 'All' && _searchQuery.isEmpty)) ...[
                          const Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Recommended Artists',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          ...(recommendedList.isNotEmpty ? recommendedList : displayArtists)
                              .map(
                                (artist) => _buildRecommendedCard(
                                  artist,
                                  relationsViewModel,
                                ),
                              ),
                        ],
                      ],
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

  Widget _buildFeaturedCard(
    ArtistItem artist,
    ArtistRelationsViewModel? relationsVm,
  ) {
    final isFollowing = _isArtistFollowing(artist, relationsVm);
    final isFavourite = _isArtistFavourite(artist, relationsVm);
    final isFollowPending = relationsVm != null &&
        artist.isFirestoreBacked &&
        relationsVm.isFollowPending(artist.id);
    final isFavouritePending = relationsVm != null &&
        artist.isFirestoreBacked &&
        relationsVm.isFavouritePending(artist.id);
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.cardBorder, width: 1),
      ),
      child: InkWell(
        onTap: () => _onArtistTap(artist),
        borderRadius: BorderRadius.circular(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                  child: _buildArtistImage(
                    artist.imagePath,
                    height: 190,
                    width: double.infinity,
                    fallback: Container(
                      height: 190,
                      width: double.infinity,
                      decoration: const BoxDecoration(
                        gradient: AppColors.primaryGradient,
                      ),
                      child: const Center(
                        child: Icon(Icons.person, size: 64, color: Colors.white),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 12,
                  left: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.6),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Text(
                      artist.followerCount,
                      style: const TextStyle(
                        color: AppColors.accentCyan,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 12,
                  right: 12,
                  child: GestureDetector(
                    onTap: isFavouritePending
                        ? null
                        : () => _toggleFavourite(artist),
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.6),
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Center(
                        child: Icon(
                          isFavourite ? Icons.favorite : Icons.favorite_border,
                          color: isFavourite ? AppColors.primaryPink : Colors.white,
                          size: 18,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              artist.name,
                              style: const TextStyle(
                                color: AppColors.primaryText,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              artist.genre,
                              style: const TextStyle(
                                color: AppColors.accentCyan,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: isFollowPending
                            ? null
                            : () => _toggleFollow(artist),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isFollowing
                              ? AppColors.unselectedChip
                              : AppColors.primaryPurple,
                          foregroundColor: AppColors.primaryText,
                          minimumSize: const Size(90, 36),
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                            side: BorderSide(
                              color: isFollowing
                                  ? AppColors.border
                                  : Colors.transparent,
                            ),
                          ),
                          elevation: 0,
                        ),
                        child: Text(
                          isFollowing ? 'Following' : 'Follow',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    artist.description,
                    style: const TextStyle(
                      color: AppColors.secondaryText,
                      fontSize: 13,
                      height: 1.4,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecommendedCard(
    ArtistItem artist,
    ArtistRelationsViewModel? relationsVm,
  ) {
    final isFollowing = _isArtistFollowing(artist, relationsVm);
    final isFavourite = _isArtistFavourite(artist, relationsVm);
    final isFollowPending = relationsVm != null &&
        artist.isFirestoreBacked &&
        relationsVm.isFollowPending(artist.id);
    final isFavouritePending = relationsVm != null &&
        artist.isFirestoreBacked &&
        relationsVm.isFavouritePending(artist.id);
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
                    fallback: Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: AppColors.avatarPlaceholder,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.person, color: AppColors.secondaryText),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        artist.name,
                        style: const TextStyle(
                          color: AppColors.primaryText,
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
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
                          : () => _toggleFollow(artist),
                      style: OutlinedButton.styleFrom(
                        backgroundColor: isFollowing
                            ? AppColors.unselectedChip
                            : Colors.transparent,
                        side: BorderSide(
                          color: isFollowing ? AppColors.border : AppColors.primaryPurple,
                        ),
                        minimumSize: const Size(72, 32),
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: Text(
                        isFollowing ? 'Following' : 'Follow',
                        style: const TextStyle(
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
    double? width,
    required double height,
    required Widget fallback,
  }) {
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
