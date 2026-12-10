import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:viva/core/constants/colors.dart';
import 'package:viva/core/utils/app_notifications.dart';
import '../../../app/routes/app_routes.dart';
import '../../../app/theme/app_dimensions.dart';
import '../../../core/di/dependency_injection.dart';
import '../../authentication/presentation/providers/auth_provider.dart';
import '../domain/repositories/music_preference_repository.dart';
import 'music_preferences_navigation.dart';
import 'viewmodels/music_preferences_viewmodel.dart';
import 'widgets/artist_selection_selection.dart';
import 'widgets/preference_bottom_bar.dart';
import 'widgets/preference_chip.dart';
import 'widgets/preference_header.dart';
import 'widgets/preference_section.dart';

/// Music Taste Setup Onboarding Screen for VIVA.
/// Provides [MusicPreferencesViewModel] via [ChangeNotifierProvider] and renders
/// a single vertically scrollable screen allowing users to pick genres, artists,
/// languages, moods, and listening preferences, with a fixed bottom action button.
class MusicPreferencesScreen extends StatelessWidget {
  const MusicPreferencesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<MusicPreferencesViewModel>(
      create: (context) => DependencyInjection.createMusicPreferencesViewModel(
        repository: readOptionalProvider<MusicPreferenceRepository>(context),
      ),
      child: const _MusicPreferencesView(),
    );
  }
}

class _MusicPreferencesView extends StatefulWidget {
  const _MusicPreferencesView();

  @override
  State<_MusicPreferencesView> createState() => _MusicPreferencesViewState();
}

class _MusicPreferencesViewState extends State<_MusicPreferencesView> {
  late final TextEditingController _searchController;
  AuthProvider? _authProvider;
  String? _lastAuthUid;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    _searchController.addListener(_onSearchChanged);

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _loadPreferencesForUser(_authProvider?.currentUser?.uid);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final nextAuthProvider = readOptionalProvider<AuthProvider>(context);
    if (!identical(_authProvider, nextAuthProvider)) {
      _authProvider?.removeListener(_onAuthChanged);
      _authProvider = nextAuthProvider;
      _authProvider?.addListener(_onAuthChanged);
      _lastAuthUid = _normalizeUid(_authProvider?.currentUser?.uid);
    }
  }

  @override
  void dispose() {
    _authProvider?.removeListener(_onAuthChanged);
    _searchController
      ..removeListener(_onSearchChanged)
      ..dispose();
    super.dispose();
  }

  String? _normalizeUid(String? uid) {
    final trimmed = uid?.trim();
    return (trimmed != null && trimmed.isNotEmpty) ? trimmed : null;
  }

  Future<void> _loadPreferencesForUser(String? userId) async {
    if (!mounted) return;
    final viewModel = context.read<MusicPreferencesViewModel>();
    await viewModel.loadPreferences(userId);
    if (mounted && viewModel.hasError && viewModel.errorMessage != null) {
      await AppNotifications.showError(viewModel.errorMessage!);
    }
  }

  void _onAuthChanged() {
    if (!mounted) return;
    final currentUid = _normalizeUid(_authProvider?.currentUser?.uid);
    if (currentUid == _lastAuthUid) {
      return;
    }
    _lastAuthUid = currentUid;

    final viewModel = context.read<MusicPreferencesViewModel>();
    if (currentUid == null) {
      viewModel.resetForSignedOutUser();
    } else {
      _loadPreferencesForUser(currentUid);
    }
  }

  void _onSearchChanged() {
    if (!mounted) return;
    context
        .read<MusicPreferencesViewModel>()
        .setArtistSearchQuery(_searchController.text);
  }

  Future<void> _onContinuePressed() async {
    if (_isSubmitting) return;

    final viewModel = context.read<MusicPreferencesViewModel>();
    final authProvider = readOptionalProvider<AuthProvider>(context);
    final uid = authProvider?.currentUser?.uid;

    setState(() {
      _isSubmitting = true;
    });

    try {
      await viewModel.saveOrUpdatePreferences(uid);
      if (!mounted) return;

      if (viewModel.hasError) {
        await AppNotifications.showError(
          viewModel.errorMessage ?? 'Failed to save music preferences.',
        );
        return;
      }

      if (authProvider != null &&
          authProvider.currentUser != null &&
          !authProvider.currentUser!.isProfileComplete) {
        final profileUpdated =
            await authProvider.updateUserProfile(isProfileComplete: true);
        if (!mounted) return;
        if (!profileUpdated && authProvider.errorMessage != null) {
          await AppNotifications.showWarning(
            'Preferences saved, but profile status could not be updated yet.',
          );
        }
      }

      await AppNotifications.showSuccess(
        'Saved ${viewModel.totalSelections} music preferences!',
      );

      if (!mounted) return;
      if (Navigator.of(context).canPop()) {
        Navigator.of(context).pop(true);
      } else {
        Navigator.of(context).pushNamedAndRemoveUntil(
          AppRoutes.discover,
          (route) => false,
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<MusicPreferencesViewModel>();
    final actions = context.read<MusicPreferencesViewModel>();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            // Scrollable Body
            Positioned.fill(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: AppDimensions.screenPadding,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const PreferenceHeader(),
                    const SizedBox(height: AppDimensions.largeSpacing),

                    // 2. Favourite Genres
                    PreferenceSection(
                      title: 'Choose your favorite genres',
                      indicatorColor: AppColors.primaryPurple,
                      child: Wrap(
                        spacing: AppDimensions.smallSpacing,
                        runSpacing: 10,
                        children: viewModel.availableGenres.map((genre) {
                          final isSelected =
                              viewModel.selectedGenres.contains(genre);
                          return PreferenceChip(
                            label: genre,
                            isSelected: isSelected,
                            onTap: () => actions.toggleGenre(genre),
                          );
                        }).toList(),
                      ),
                    ),

                    // 3. Favourite Artists
                    ArtistSelectionSection(
                      artists: viewModel.filteredArtists,
                      selectedArtists: viewModel.selectedArtists,
                      searchController: _searchController,
                      onArtistToggled: actions.toggleArtist,
                      onSearchCleared: actions.clearArtistSearch,
                      artistImages: viewModel.artistImages,
                    ),

                    // 4. Preferred Languages
                    PreferenceSection(
                      title: 'What languages do you listen to?',
                      indicatorColor: AppColors.accentCyan,
                      child: Wrap(
                        spacing: AppDimensions.smallSpacing,
                        runSpacing: 10,
                        children: viewModel.availableLanguages.map((language) {
                          final isSelected =
                              viewModel.selectedLanguages.contains(language);
                          return PreferenceChip(
                            label: language,
                            isSelected: isSelected,
                            onTap: () => actions.toggleLanguage(language),
                          );
                        }).toList(),
                      ),
                    ),

                    // 5. Music Moods / Vibes
                    PreferenceSection(
                      title: 'What’s your vibe?',
                      indicatorColor: AppColors.accentCoral,
                      child: Wrap(
                        spacing: AppDimensions.smallSpacing,
                        runSpacing: 10,
                        children: viewModel.availableMoods.map((mood) {
                          final isSelected =
                              viewModel.selectedMoods.contains(mood);
                          return PreferenceChip(
                            label: mood,
                            isSelected: isSelected,
                            onTap: () => actions.toggleMood(mood),
                          );
                        }).toList(),
                      ),
                    ),

                    // 6. Listening Preferences
                    PreferenceSection(
                      title: 'Listening preferences',
                      indicatorColor: AppColors.primaryPurple,
                      child: Wrap(
                        spacing: AppDimensions.smallSpacing,
                        runSpacing: 10,
                        children: viewModel.availableListeningPreferences
                            .map((pref) {
                          final isSelected = viewModel
                              .selectedListeningPreferences
                              .contains(pref);
                          return PreferenceChip(
                            label: pref,
                            isSelected: isSelected,
                            onTap: () =>
                                actions.toggleListeningPreference(pref),
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // 7. Fixed Bottom Action Bar
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: PreferenceBottomBar(
                onContinue: _onContinuePressed,
                isLoading: viewModel.isLoading || _isSubmitting,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
