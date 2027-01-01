import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:viva/app/routes/app_routes.dart';
import 'package:viva/core/constants/app_assets.dart';
import 'package:viva/core/constants/colors.dart';
import 'package:viva/core/di/dependency_injection.dart';
import 'package:viva/features/community/presentation/pages/user_community_page.dart';
import 'package:viva/features/events/presentation/pages/events_discover_screen.dart';
import 'package:viva/features/music_discovery/presentation/pages/discover_screen.dart';
import 'package:viva/features/music_discovery/presentation/viewmodels/artist_relations_viewmodel.dart';
import 'package:viva/shared/domain/entities/user_entity.dart';
import 'package:viva/shared/enums/auth_role.dart';

import '../models/listener_profile_summary.dart';
import '../viewmodels/listener_profile_viewmodel.dart';
import '../widgets/achievements_section.dart';
import '../widgets/communities_section.dart';
import '../widgets/events_section.dart';
import '../widgets/music_mood_section.dart';
import '../widgets/music_taste_section.dart';
import '../widgets/profile_bottom_navigation.dart';
import '../widgets/profile_header.dart';
import '../widgets/profile_info_section.dart';
import '../widgets/profile_stats_card.dart';
import '../widgets/top_artists_section.dart';

class ListenerProfilePage extends StatefulWidget {
  const ListenerProfilePage({super.key});

  @override
  State<ListenerProfilePage> createState() => _ListenerProfilePageState();
}

class _ListenerProfilePageState extends State<ListenerProfilePage> {
  static final UserEntity _fallbackPreviewUser = UserEntity(
    uid: 'preview-listener',
    email: '',
    role: AuthRole.listener,
    displayName: 'Anushka',
    username: 'anushka',
    bio: 'Music lover • Concert explorer',
    photoUrl: AppAssets.avatarPlaceholder,
    createdAt: DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
    updatedAt: DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
  );

  ListenerProfileViewModel? _viewModel;
  bool _ownsViewModel = false;
  bool _hasTriggeredInitialLoad = false;
  bool _hasTriggeredRelationsLoad = false;
  String _activeMood = ListenerProfileSummary.defaultSummary.defaultActiveMood;
  int _currentNavIndex = 4; // 4 = Profile tab selected

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_viewModel == null) {
      final provided = _readOptionalViewModel(context);
      if (provided != null) {
        _viewModel = provided;
        _ownsViewModel = false;
      } else if (Firebase.apps.isNotEmpty) {
        _viewModel = DependencyInjection.createListenerProfileViewModel();
        _ownsViewModel = true;
      }
    }

    if (!_hasTriggeredInitialLoad && _viewModel != null) {
      _hasTriggeredInitialLoad = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || _viewModel == null) return;
        if (_viewModel!.profile == null && !_viewModel!.isLoading) {
          _viewModel!.loadProfile(notifyOnError: false);
        }
      });
    }

    final relationsVm = _readOptionalRelationsViewModel(context, listen: false);
    if (!_hasTriggeredRelationsLoad &&
        relationsVm != null &&
        relationsVm.activeUid != null &&
        relationsVm.status == ArtistRelationsStatus.initial &&
        !relationsVm.isLoading) {
      _hasTriggeredRelationsLoad = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          relationsVm.loadRelationships();
        }
      });
    }
  }

  @override
  void dispose() {
    if (_ownsViewModel) {
      _viewModel?.dispose();
    }
    super.dispose();
  }

  ListenerProfileViewModel? _readOptionalViewModel(BuildContext context) {
    try {
      return Provider.of<ListenerProfileViewModel>(context, listen: false);
    } on ProviderNotFoundException {
      return null;
    }
  }

  ArtistRelationsViewModel? _readOptionalRelationsViewModel(
    BuildContext context, {
    bool listen = false,
  }) {
    try {
      return Provider.of<ArtistRelationsViewModel>(context, listen: listen);
    } on ProviderNotFoundException {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = _viewModel;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: viewModel != null
            ? AnimatedBuilder(
                animation: viewModel,
                builder: (context, _) => _buildBody(viewModel),
              )
            : _buildBody(null),
      ),
      bottomNavigationBar: ProfileBottomNavigation(
        selectedIndex: _currentNavIndex,
        onTabSelected: (index) {
          if (_currentNavIndex != index) {
            setState(() {
              _currentNavIndex = index;
            });
          }
          if (index == 0) {
            Navigator.pushReplacementNamed(context, AppRoutes.moodSelection);
          } else if (index == 1) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const DiscoverScreen()),
            );
          } else if (index == 2) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => const EventsDiscoverScreen(),
              ),
            );
          } else if (index == 3) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => const UserCommunityPage(),
              ),
            );
          } else if (index == 4) {
            // Already on Profile
          }
        },
      ),
    );
  }

  Widget _buildBody(ListenerProfileViewModel? viewModel) {
    if (viewModel != null && viewModel.isLoading && viewModel.profile == null) {
      return const Center(
        child: CircularProgressIndicator(
          color: AppColors.primaryPurple,
        ),
      );
    }

    final userProfile = viewModel?.profile ?? _fallbackPreviewUser;
    const summary = ListenerProfileSummary.defaultSummary;
    final relationsVm = _readOptionalRelationsViewModel(context, listen: true);
    final isRelationsLoading = relationsVm != null &&
        relationsVm.isLoading &&
        relationsVm.followedArtistIds.isEmpty &&
        relationsVm.favouriteArtistIds.isEmpty;
    final followingCountText = relationsVm != null
        ? (isRelationsLoading ? '...' : '${relationsVm.followedArtistIds.length}')
        : summary.followingCount;
    final favouritesCountText = relationsVm != null
        ? (isRelationsLoading
            ? '...'
            : '${relationsVm.favouriteArtistIds.length}')
        : '0';

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // A. App Header
          ProfileHeader(
            onBackTap: () {
              if (Navigator.canPop(context)) {
                Navigator.pop(context);
              }
            },
            onSettingsTap: () {
              Navigator.pushNamed(context, AppRoutes.settings);
            },
          ),
          const SizedBox(height: 8),

          // B. User Profile Information
          ProfileInfoSection(
            profile: userProfile,
            onEditProfileTap: () async {
              await Navigator.pushNamed(
                context,
                AppRoutes.editProfile,
              );
              if (!mounted) return;
              if (_ownsViewModel && viewModel != null) {
                await viewModel.loadProfile(notifyOnError: false);
              }
            },
          ),
          const SizedBox(height: 12),

          // C. Profile Statistics
          ProfileStatsCard(
            profile: summary,
            followingCount: followingCountText,
            favouritesCount: favouritesCountText,
            onFollowingTap: () {
              Navigator.pushNamed(context, AppRoutes.followingArtists);
            },
            onFavouritesTap: () {
              Navigator.pushNamed(context, AppRoutes.favouriteArtists);
            },
            onMatchesTap: () {
              Navigator.pushNamed(context, AppRoutes.listenerDiscovery);
            },
          ),
          const SizedBox(height: 12),

          // D. My Music Taste
          const MusicTasteSection(profile: summary),
          const SizedBox(height: 12),

          // E. Top Artists
          TopArtistsSection(
            profile: summary,
            onArtistTap: (artist) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Artist: ${artist.name}'),
                  duration: const Duration(seconds: 1),
                ),
              );
            },
          ),
          const SizedBox(height: 12),

          // F. Music Mood
          MusicMoodSection(
            activeMood: _activeMood,
            onMoodSelected: (mood) {
              if (_activeMood != mood) {
                setState(() {
                  _activeMood = mood;
                });
              }
            },
          ),
          const SizedBox(height: 12),

          // G. Achievements
          const AchievementsSection(profile: summary),
          const SizedBox(height: 12),

          // H. My Communities
          CommunitiesSection(
            profile: summary,
            onCommunityTap: (community) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Community: ${community.name}'),
                  duration: const Duration(seconds: 1),
                ),
              );
            },
          ),
          const SizedBox(height: 12),

          // I. My Events
          EventsSection(
            profile: summary,
            onEventTap: (event) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Event: ${event.title}'),
                  duration: const Duration(seconds: 1),
                ),
              );
            },
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }
}
