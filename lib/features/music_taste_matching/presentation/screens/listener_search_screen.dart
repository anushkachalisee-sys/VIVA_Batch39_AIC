import 'package:flutter/material.dart';
import 'package:viva/app/theme/app_dimensions.dart';
import 'package:viva/app/theme/app_text_styles.dart';
import 'package:viva/core/constants/colors.dart';
import 'package:viva/features/search/presentation/widgets/custom_search_bar.dart';

import '../../domain/entities/listener_match_profile.dart';
import '../../data/mock_listener_data.dart';
import '../widgets/discovery_filter_chip.dart';
import '../widgets/listener_card.dart';
import '../widgets/music_interest_chip.dart';
import 'similar_taste_profile_screen.dart';

/// Dedicated US09 Listener Search Screen opened from the Discover Listeners
/// search bar. Supports dynamic local search across username, display name,
/// bio, favourite genres, and favourite artists, combined with filter chips.
class ListenerSearchScreen extends StatefulWidget {
  const ListenerSearchScreen({super.key});

  @override
  State<ListenerSearchScreen> createState() => _ListenerSearchScreenState();
}

class _ListenerSearchScreenState extends State<ListenerSearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();

  String _searchQuery = '';
  DiscoveryFilterCategory _selectedCategory = DiscoveryFilterCategory.all;
  bool _sameGenresOnly = false;
  bool _sameArtistsOnly = false;

  static const List<String> _popularGenres = [
    'Pop',
    'Indie',
    'R&B',
    'K-Pop',
    'Electronic',
    'Hip-Hop',
    'Rock',
    'Dream Pop',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  bool get _isInitialState =>
      _searchQuery.trim().isEmpty &&
      _selectedCategory == DiscoveryFilterCategory.all &&
      !_sameGenresOnly &&
      !_sameArtistsOnly;

  List<ListenerMatchProfile> _getMatchingListeners(
    CurrentUserTasteProfile currentUser,
  ) {
    final normalizedQuery = _searchQuery.trim().toLowerCase();

    final results = MockListenerData.recommendedListeners.where((listener) {
      final matchesQuery = normalizedQuery.isEmpty ||
          listener.username.toLowerCase().contains(normalizedQuery) ||
          listener.displayName.toLowerCase().contains(normalizedQuery) ||
          listener.bio.toLowerCase().contains(normalizedQuery) ||
          listener.genres.any(
            (genre) => genre.toLowerCase().contains(normalizedQuery),
          ) ||
          listener.favoriteArtists.any(
            (artist) => artist.toLowerCase().contains(normalizedQuery),
          );

      if (!matchesQuery) return false;

      switch (_selectedCategory) {
        case DiscoveryFilterCategory.all:
        case DiscoveryFilterCategory.nearby:
          break;
        case DiscoveryFilterCategory.mostCompatible:
          if (listener.matchPercentage < 85) return false;
        case DiscoveryFilterCategory.online:
          if (!listener.isOnline) return false;
      }

      if (_sameGenresOnly || _sameArtistsOnly) {
        final breakdown = TasteComparisonBreakdown.fromProfiles(
          currentUser: currentUser,
          listener: listener,
        );
        if (_sameGenresOnly && breakdown.sharedGenres.isEmpty) {
          return false;
        }
        if (_sameArtistsOnly && breakdown.sharedArtists.isEmpty) {
          return false;
        }
      }

      return true;
    }).toList();

    if (_selectedCategory == DiscoveryFilterCategory.mostCompatible) {
      results.sort((a, b) => b.matchPercentage.compareTo(a.matchPercentage));
    }

    return results;
  }

  void _clearSearchAndFilters() {
    _searchController.clear();
    setState(() {
      _searchQuery = '';
      _selectedCategory = DiscoveryFilterCategory.all;
      _sameGenresOnly = false;
      _sameArtistsOnly = false;
    });
  }

  void _selectPopularGenre(String genre) {
    _searchController.text = genre;
    _searchController.selection = TextSelection.collapsed(
      offset: genre.length,
    );
    setState(() {
      _searchQuery = genre;
    });
  }

  void _openListenerProfile(ListenerMatchProfile listener) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SimilarTasteProfileScreen(listener: listener),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = MockListenerData.resolveCurrentUser(context);
    final matchingListeners = _getMatchingListeners(currentUser);
    final suggestedListeners =
        MockListenerData.recommendedListeners.take(3).toList(growable: false);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          Positioned(
            top: -80,
            right: -60,
            child: IgnorePointer(
              child: Container(
                width: 260,
                height: 260,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppColors.primaryPurple.withValues(alpha: 0.24),
                      AppColors.primaryPink.withValues(alpha: 0.08),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                _SearchScreenHeader(
                  onBackTap: () => Navigator.pop(context),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppDimensions.screenPaddingHorizontal,
                      vertical: 8.0,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Find Your Music People',
                          style: AppTextStyles.heading1,
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Discover listeners who share your vibe',
                          style: AppTextStyles.subtitle,
                        ),
                        const SizedBox(height: 16),
                        CustomSearchBar(
                          controller: _searchController,
                          focusNode: _searchFocusNode,
                          autofocus: true,
                          hintText: 'Search username, artist, or genre...',
                          onChanged: (value) {
                            setState(() => _searchQuery = value);
                          },
                          onClear: () {
                            setState(() => _searchQuery = '');
                          },
                        ),
                        const SizedBox(height: 14),
                        _SearchFilterRow(
                          selectedCategory: _selectedCategory,
                          sameGenresOnly: _sameGenresOnly,
                          sameArtistsOnly: _sameArtistsOnly,
                          onSelectAll: () {
                            setState(() {
                              _selectedCategory = DiscoveryFilterCategory.all;
                              _sameGenresOnly = false;
                              _sameArtistsOnly = false;
                            });
                          },
                          onSelectCategory: (category) {
                            setState(() {
                              _selectedCategory = category;
                            });
                          },
                          onToggleSameGenres: () {
                            setState(() {
                              _sameGenresOnly = !_sameGenresOnly;
                            });
                          },
                          onToggleSameArtists: () {
                            setState(() {
                              _sameArtistsOnly = !_sameArtistsOnly;
                            });
                          },
                        ),
                        const SizedBox(height: 20),
                        if (_isInitialState)
                          _InitialSearchContent(
                            popularGenres: _popularGenres,
                            suggestedListeners: suggestedListeners,
                            onGenreTap: _selectPopularGenre,
                            onListenerTap: _openListenerProfile,
                          )
                        else if (matchingListeners.isEmpty)
                          _EmptySearchState(
                            onClearSearch: _clearSearchAndFilters,
                          )
                        else
                          _SearchResultsSection(
                            listeners: matchingListeners,
                            onListenerTap: _openListenerProfile,
                          ),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SearchScreenHeader extends StatelessWidget {
  final VoidCallback onBackTap;

  const _SearchScreenHeader({required this.onBackTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
      child: Row(
        children: [
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onBackTap,
              borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
              child: Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: AppColors.cardBackground,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.cardBorder),
                ),
                child: const Icon(
                  Icons.arrow_back_ios_new_rounded,
                  size: 17,
                  color: AppColors.primaryText,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Search Listeners',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.heading3.copyWith(fontSize: 17.0),
            ),
          ),
          const Icon(
            Icons.auto_awesome_rounded,
            size: 20,
            color: AppColors.accentCyan,
          ),
        ],
      ),
    );
  }
}

class _SearchFilterRow extends StatelessWidget {
  final DiscoveryFilterCategory selectedCategory;
  final bool sameGenresOnly;
  final bool sameArtistsOnly;
  final VoidCallback onSelectAll;
  final ValueChanged<DiscoveryFilterCategory> onSelectCategory;
  final VoidCallback onToggleSameGenres;
  final VoidCallback onToggleSameArtists;

  const _SearchFilterRow({
    required this.selectedCategory,
    required this.sameGenresOnly,
    required this.sameArtistsOnly,
    required this.onSelectAll,
    required this.onSelectCategory,
    required this.onToggleSameGenres,
    required this.onToggleSameArtists,
  });

  @override
  Widget build(BuildContext context) {
    final isAllSelected = selectedCategory == DiscoveryFilterCategory.all &&
        !sameGenresOnly &&
        !sameArtistsOnly;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: [
          DiscoveryFilterChip(
            label: 'All Listeners',
            isSelected: isAllSelected,
            onTap: onSelectAll,
          ),
          const SizedBox(width: 8),
          DiscoveryFilterChip(
            label: DiscoveryFilterCategory.mostCompatible.label,
            isSelected:
                selectedCategory == DiscoveryFilterCategory.mostCompatible,
            onTap: () =>
                onSelectCategory(DiscoveryFilterCategory.mostCompatible),
          ),
          const SizedBox(width: 8),
          DiscoveryFilterChip(
            label: DiscoveryFilterCategory.online.label,
            isSelected: selectedCategory == DiscoveryFilterCategory.online,
            onTap: () => onSelectCategory(DiscoveryFilterCategory.online),
          ),
          const SizedBox(width: 8),
          DiscoveryFilterChip(
            label: 'Same Genres',
            isSelected: sameGenresOnly,
            onTap: onToggleSameGenres,
          ),
          const SizedBox(width: 8),
          DiscoveryFilterChip(
            label: 'Same Artists',
            isSelected: sameArtistsOnly,
            onTap: onToggleSameArtists,
          ),
        ],
      ),
    );
  }
}

class _InitialSearchContent extends StatelessWidget {
  final List<String> popularGenres;
  final List<ListenerMatchProfile> suggestedListeners;
  final ValueChanged<String> onGenreTap;
  final ValueChanged<ListenerMatchProfile> onListenerTap;

  const _InitialSearchContent({
    required this.popularGenres,
    required this.suggestedListeners,
    required this.onGenreTap,
    required this.onListenerTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14.0),
          decoration: BoxDecoration(
            color: AppColors.cardBackground,
            borderRadius: BorderRadius.circular(AppDimensions.cardRadius),
            border: Border.all(
              color: AppColors.primaryPurple.withValues(alpha: 0.35),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: AppColors.primaryGradient,
                ),
                child: const Icon(
                  Icons.headphones_rounded,
                  color: AppColors.primaryText,
                  size: 18,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Discover people who share your music taste',
                  style: AppTextStyles.body.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            const Icon(
              Icons.local_fire_department_rounded,
              size: 18,
              color: AppColors.primaryPink,
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                'Popular Music Genres',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.heading3.copyWith(fontSize: 16.5),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8.0,
          runSpacing: 8.0,
          children: popularGenres.map((genre) {
            return Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => onGenreTap(genre),
                borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
                child: MusicInterestChip(
                  label: genre,
                  style: MusicInterestChipStyle.mood,
                ),
              ),
            );
          }).toList(growable: false),
        ),
        const SizedBox(height: 22),
        Row(
          children: [
            const Icon(
              Icons.people_alt_rounded,
              size: 18,
              color: AppColors.accentCyan,
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                'Suggested Listeners',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.heading3.copyWith(fontSize: 16.5),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: suggestedListeners.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12.0),
          itemBuilder: (context, index) {
            final listener = suggestedListeners[index];
            return ListenerCard(
              listener: listener,
              onViewProfile: () => onListenerTap(listener),
            );
          },
        ),
      ],
    );
  }
}

class _SearchResultsSection extends StatelessWidget {
  final List<ListenerMatchProfile> listeners;
  final ValueChanged<ListenerMatchProfile> onListenerTap;

  const _SearchResultsSection({
    required this.listeners,
    required this.onListenerTap,
  });

  @override
  Widget build(BuildContext context) {
    final countLabel = listeners.length == 1
        ? '1 Listener Found'
        : '${listeners.length} Listeners Found';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                'Search Results',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.heading3.copyWith(fontSize: 16.5),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              countLabel,
              style: AppTextStyles.caption.copyWith(
                color: AppColors.accentCyan,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: listeners.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12.0),
          itemBuilder: (context, index) {
            final listener = listeners[index];
            return ListenerCard(
              listener: listener,
              onViewProfile: () => onListenerTap(listener),
            );
          },
        ),
      ],
    );
  }
}

class _EmptySearchState extends StatelessWidget {
  final VoidCallback onClearSearch;

  const _EmptySearchState({required this.onClearSearch});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 30.0),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(AppDimensions.cardRadius),
        border: Border.all(
          color: AppColors.primaryPurple.withValues(alpha: 0.35),
        ),
      ),
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.primaryPurple.withValues(alpha: 0.16),
              border: Border.all(
                color: AppColors.primaryPurple.withValues(alpha: 0.45),
              ),
            ),
            child: const Icon(
              Icons.search_off_rounded,
              color: AppColors.accentCyan,
              size: 28,
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'No listeners found',
            textAlign: TextAlign.center,
            style: AppTextStyles.sectionTitle,
          ),
          const SizedBox(height: 6),
          const Text(
            'Try searching with another username, artist or genre.',
            textAlign: TextAlign.center,
            style: AppTextStyles.bodySmall,
          ),
          const SizedBox(height: 18),
          OutlinedButton(
            onPressed: onClearSearch,
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(150, 42),
              side: const BorderSide(color: AppColors.accentCyan),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
              ),
            ),
            child: Text(
              'Clear Search',
              style: AppTextStyles.buttonSmall.copyWith(
                color: AppColors.accentCyan,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
