import 'package:flutter/material.dart';
import 'package:viva/app/routes/app_routes.dart';
import 'package:viva/app/theme/app_dimensions.dart';
import 'package:viva/app/theme/app_text_styles.dart';
import 'package:viva/core/constants/colors.dart';
import 'package:viva/core/widgets/viva_logo.dart';
import 'package:viva/features/profile/presentation/listener/pages/listener_profile_page.dart';
import 'package:viva/features/profile/presentation/listener/widgets/profile_bottom_navigation.dart';
import 'package:viva/features/search/presentation/widgets/custom_search_bar.dart';

import '../../domain/entities/listener_match_profile.dart';
import '../../data/mock_listener_data.dart';
import '../widgets/discovery_filter_chip.dart';
import '../widgets/listener_card.dart';
import 'listener_search_screen.dart';
import 'similar_taste_profile_screen.dart';

/// Main US09 Music Taste Matching screen: Discover Listeners.
/// Mirrors the VIVA Discover reference UI while reusing VIVA's shared
/// theme, search bar, and bottom navigation components.
class ListenerDiscoveryScreen extends StatefulWidget {
  const ListenerDiscoveryScreen({super.key});

  @override
  State<ListenerDiscoveryScreen> createState() =>
      _ListenerDiscoveryScreenState();
}

class _ListenerDiscoveryScreenState extends State<ListenerDiscoveryScreen> {
  final ScrollController _scrollController = ScrollController();

  DiscoveryFilterCategory _selectedCategory = DiscoveryFilterCategory.all;
  int _minMatchPercentage = 0;
  String? _selectedGenreFilter;
  bool _verifiedOnly = false;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  bool get _hasActiveModalFilters =>
      _minMatchPercentage > 0 ||
      _selectedGenreFilter != null ||
      _verifiedOnly;

  List<ListenerMatchProfile> get _filteredListeners {
    final filtered = MockListenerData.recommendedListeners.where((listener) {
      switch (_selectedCategory) {
        case DiscoveryFilterCategory.all:
          break;
        case DiscoveryFilterCategory.mostCompatible:
          if (listener.matchPercentage < 85) return false;
        case DiscoveryFilterCategory.online:
          if (!listener.isOnline) return false;
        case DiscoveryFilterCategory.nearby:
          if (!listener.isNearby) return false;
      }

      if (_minMatchPercentage > 0 &&
          listener.matchPercentage < _minMatchPercentage) {
        return false;
      }

      if (_selectedGenreFilter != null &&
          !listener.genres.any(
            (g) => g.toLowerCase() == _selectedGenreFilter!.toLowerCase(),
          )) {
        return false;
      }

      if (_verifiedOnly && !listener.isVerified) {
        return false;
      }

      return true;
    }).toList();

    if (_selectedCategory == DiscoveryFilterCategory.mostCompatible) {
      filtered.sort(
        (a, b) => b.matchPercentage.compareTo(a.matchPercentage),
      );
    }

    return filtered;
  }

  void _resetAllFilters() {
    setState(() {
      _selectedCategory = DiscoveryFilterCategory.all;
      _minMatchPercentage = 0;
      _selectedGenreFilter = null;
      _verifiedOnly = false;
    });
  }

  void _openListenerSearch() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const ListenerSearchScreen(),
      ),
    );
  }

  void _onBottomNavSelected(int index) {
    if (index == 0) {
      Navigator.pushReplacementNamed(context, AppRoutes.moodSelection);
    } else if (index == 1) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          0,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    } else if (index == 2) {
      _showFeedbackSnackBar('Events coming soon');
    } else if (index == 3) {
      Navigator.pushReplacementNamed(context, AppRoutes.userCommunity);
    } else if (index == 4) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const ListenerProfilePage()),
      );
    }
  }

  void _openListenerProfile(ListenerMatchProfile listener) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SimilarTasteProfileScreen(listener: listener),
      ),
    );
  }

  void _openCommunity() {
    Navigator.pushReplacementNamed(context, AppRoutes.userCommunity);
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

  void _openFilterModal() {
    var tempMinMatch = _minMatchPercentage;
    var tempGenre = _selectedGenreFilter;
    var tempVerifiedOnly = _verifiedOnly;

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
        return StatefulBuilder(
          builder: (context, setModalState) {
            return SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: AppColors.unselectedChipBorder,
                          borderRadius:
                              BorderRadius.circular(AppDimensions.radiusFull),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Filter Listeners',
                          style: AppTextStyles.heading3,
                        ),
                        TextButton(
                          onPressed: () {
                            setModalState(() {
                              tempMinMatch = 0;
                              tempGenre = null;
                              tempVerifiedOnly = false;
                            });
                          },
                          child: const Text(
                            'Reset',
                            style: TextStyle(color: AppColors.accentCyan),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Minimum Compatibility',
                      style: AppTextStyles.label,
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [0, 80, 85, 90].map((threshold) {
                        final label =
                            threshold == 0 ? 'Any' : '$threshold%+';
                        return DiscoveryFilterChip(
                          label: label,
                          isSelected: tempMinMatch == threshold,
                          onTap: () {
                            setModalState(() => tempMinMatch = threshold);
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Music Genre',
                      style: AppTextStyles.label,
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: MockListenerData.filterableGenres.map((genre) {
                        final isSelected = tempGenre == genre;
                        return DiscoveryFilterChip(
                          label: genre,
                          isSelected: isSelected,
                          onTap: () {
                            setModalState(() {
                              tempGenre = isSelected ? null : genre;
                            });
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),
                    SwitchListTile.adaptive(
                      contentPadding: EdgeInsets.zero,
                      activeThumbColor: AppColors.accentCyan,
                      activeTrackColor:
                          AppColors.primaryPurple.withValues(alpha: 0.6),
                      title: const Text(
                        'Verified listeners only',
                        style: AppTextStyles.body,
                      ),
                      value: tempVerifiedOnly,
                      onChanged: (value) {
                        setModalState(() => tempVerifiedOnly = value);
                      },
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          setState(() {
                            _minMatchPercentage = tempMinMatch;
                            _selectedGenreFilter = tempGenre;
                            _verifiedOnly = tempVerifiedOnly;
                          });
                          Navigator.pop(sheetContext);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryPurple,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              AppDimensions.buttonRadius,
                            ),
                          ),
                        ),
                        child: const Text(
                          'Apply Filters',
                          style: AppTextStyles.button,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = MockListenerData.resolveCurrentUser(context);
    final listeners = _filteredListeners;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // Subtle ambient neon purple glow in top-right background
          Positioned(
            top: -80,
            right: -70,
            child: IgnorePointer(
              child: Container(
                width: 280,
                height: 280,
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
                Expanded(
                  child: SingleChildScrollView(
                    controller: _scrollController,
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppDimensions.screenPaddingHorizontal,
                      vertical: AppDimensions.verticalScreenPadding,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _DiscoverHeader(
                          currentUser: currentUser,
                          onNotificationsTap: () => _showFeedbackSnackBar(
                            'No new listener notifications',
                          ),
                          onAvatarTap: () {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const ListenerProfilePage(),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 18),
                        const Text(
                          'Discover Listeners',
                          style: AppTextStyles.heading1,
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Find people with similar music taste ✨',
                          style: AppTextStyles.subtitle,
                        ),
                        const SizedBox(height: 18),
                        CustomSearchBar(
                          readOnly: true,
                          hintText: 'Search listeners...',
                          showFilterIcon: true,
                          hasActiveFilter: _hasActiveModalFilters,
                          onTap: _openListenerSearch,
                          onFilterTap: _openFilterModal,
                        ),
                        const SizedBox(height: 16),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          physics: const BouncingScrollPhysics(),
                          child: Row(
                            children: List.generate(
                              DiscoveryFilterCategory.values.length,
                              (index) {
                                final category =
                                    DiscoveryFilterCategory.values[index];
                                return Padding(
                                  padding: EdgeInsets.only(
                                    right: index <
                                            DiscoveryFilterCategory
                                                    .values.length -
                                                1
                                        ? 10.0
                                        : 0.0,
                                  ),
                                  child: DiscoveryFilterChip(
                                    label: category.label,
                                    isSelected: _selectedCategory == category,
                                    onTap: () {
                                      setState(() {
                                        _selectedCategory = category;
                                      });
                                    },
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        if (listeners.isEmpty)
                          _EmptyListenersState(
                            query: '',
                            onReset: _resetAllFilters,
                          )
                        else
                          ListView.separated(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: listeners.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 12.0),
                            itemBuilder: (context, index) {
                              final listener = listeners[index];
                              return TweenAnimationBuilder<double>(
                                key: ValueKey(listener.id),
                                tween: Tween<double>(begin: 0.0, end: 1.0),
                                duration: Duration(
                                  milliseconds: 240 + (index * 45).clamp(0, 220),
                                ),
                                curve: Curves.easeOutCubic,
                                builder: (context, value, child) {
                                  return Opacity(
                                    opacity: value,
                                    child: Transform.translate(
                                      offset: Offset(0, (1 - value) * 12),
                                      child: child,
                                    ),
                                  );
                                },
                                child: ListenerCard(
                                  listener: listener,
                                  onViewProfile: () =>
                                      _openListenerProfile(listener),
                                ),
                              );
                            },
                          ),
                        const SizedBox(height: 18),
                        _MusicCommunityBanner(onTap: _openCommunity),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                ),
                ProfileBottomNavigation(
                  selectedIndex: 1,
                  onTabSelected: _onBottomNavSelected,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DiscoverHeader extends StatelessWidget {
  final CurrentUserTasteProfile currentUser;
  final VoidCallback onNotificationsTap;
  final VoidCallback onAvatarTap;

  const _DiscoverHeader({
    required this.currentUser,
    required this.onNotificationsTap,
    required this.onAvatarTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // VIVA branding pill
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 30,
              height: 30,
              padding: const EdgeInsets.all(4.5),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: AppColors.primaryGradient,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primaryPurple.withValues(alpha: 0.45),
                    blurRadius: 10,
                  ),
                ],
              ),
              child: const VivaLogo(width: 20, height: 20),
            ),
            const SizedBox(width: 10),
            Text(
              'VIVA',
              style: AppTextStyles.heading3.copyWith(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.4,
              ),
            ),
          ],
        ),
        // Notification bell & profile avatar
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onNotificationsTap,
                borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
                child: Padding(
                  padding: const EdgeInsets.all(6.0),
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      const Icon(
                        Icons.notifications_none_rounded,
                        color: AppColors.primaryText,
                        size: 25,
                      ),
                      Positioned(
                        top: 1,
                        right: 1,
                        child: Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: AppColors.primaryPink,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            GestureDetector(
              onTap: onAvatarTap,
              child: ListenerAvatar(
                imageAsset: currentUser.avatarAsset,
                networkImageUrl: currentUser.photoUrl,
                fallbackLabel: currentUser.displayName,
                size: 36,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _MusicCommunityBanner extends StatelessWidget {
  final VoidCallback onTap;

  const _MusicCommunityBanner({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppDimensions.cardRadius);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
          decoration: BoxDecoration(
            borderRadius: radius,
            gradient: const LinearGradient(
              colors: [
                Color(0xFF281856),
                Color(0xFF1D133C),
                Color(0xFF2B1347),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            border: Border.all(
              color: AppColors.primaryPurple.withValues(alpha: 0.45),
              width: 1.0,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.primaryPurple.withValues(alpha: 0.24),
                blurRadius: 18.0,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    colors: [
                      AppColors.purpleAccent,
                      AppColors.primaryPurple,
                      AppColors.primaryPink,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryPurple.withValues(alpha: 0.6),
                      blurRadius: 16.0,
                      spreadRadius: 1.0,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.groups_rounded,
                  color: AppColors.primaryText,
                  size: 26,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Find Your Music Community',
                      style: AppTextStyles.sectionTitle.copyWith(
                        fontSize: 15.0,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Connect with listeners who share your vibe.',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.secondaryText,
                        fontSize: 12.0,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.unselectedChip.withValues(alpha: 0.9),
                  border: Border.all(
                    color: AppColors.primaryPurple.withValues(alpha: 0.45),
                  ),
                ),
                child: const Icon(
                  Icons.arrow_forward_rounded,
                  color: AppColors.primaryText,
                  size: 18,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyListenersState extends StatelessWidget {
  final String query;
  final VoidCallback onReset;

  const _EmptyListenersState({
    required this.query,
    required this.onReset,
  });

  @override
  Widget build(BuildContext context) {
    final trimmed = query.trim();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 28.0),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(AppDimensions.cardRadius),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.primaryPurple.withValues(alpha: 0.16),
              border: Border.all(
                color: AppColors.primaryPurple.withValues(alpha: 0.4),
              ),
            ),
            child: const Icon(
              Icons.music_off_rounded,
              color: AppColors.accentCyan,
              size: 26,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            trimmed.isEmpty
                ? 'No listeners match these filters'
                : 'No listeners found for "$trimmed"',
            textAlign: TextAlign.center,
            style: AppTextStyles.sectionTitle,
          ),
          const SizedBox(height: 6),
          const Text(
            'Try clearing your search or adjusting your filters to discover more music matches.',
            textAlign: TextAlign.center,
            style: AppTextStyles.bodySmall,
          ),
          const SizedBox(height: 16),
          OutlinedButton(
            onPressed: onReset,
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(140, 40),
              side: const BorderSide(color: AppColors.accentCyan),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
              ),
            ),
            child: Text(
              'Reset Filters',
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
