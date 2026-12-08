import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:viva/core/constants/colors.dart';
import '../../../app/theme/app_dimensions.dart';
import '../data/datasources/music_preference_firestore_datasource.dart';
import '../data/repositories/music_preference_repository_impl.dart';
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
      create: (_) => MusicPreferencesViewModel(
        repository: MusicPreferenceRepositoryImpl(
          remoteDataSource: MusicPreferenceFirestoreDataSourceImpl(),
        ),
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

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    _searchController.addListener(_onSearchChanged);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<MusicPreferencesViewModel>().loadPreferences();
      }
    });
  }

  @override
  void dispose() {
    _searchController
      ..removeListener(_onSearchChanged)
      ..dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    if (!mounted) return;
    context
        .read<MusicPreferencesViewModel>()
        .setArtistSearchQuery(_searchController.text);
  }

  Future<void> _onContinuePressed() async {
    final viewModel = context.read<MusicPreferencesViewModel>();
    await viewModel.saveOrUpdatePreferences();
    if (!mounted) return;

    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    if (viewModel.hasError) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.cardBackground,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: const BorderSide(color: AppColors.accentCoral, width: 1),
          ),
          content: Text(
            viewModel.errorMessage ?? 'Failed to save preferences.',
            style: const TextStyle(
              color: AppColors.primaryText,
              fontSize: 13,
            ),
          ),
        ),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppColors.cardBackground,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: AppColors.primaryPurple, width: 1),
        ),
        content: Row(
          children: [
            const Icon(
              Icons.check_circle,
              color: AppColors.accentCyan,
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Saved ${viewModel.totalSelections} preferences! (Genres: ${viewModel.selectedGenres.length}, Artists: ${viewModel.selectedArtists.length}, Languages: ${viewModel.selectedLanguages.length}, Vibes: ${viewModel.selectedMoods.length}, Listening: ${viewModel.selectedListeningPreferences.length})',
                style: const TextStyle(
                  color: AppColors.primaryText,
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ),
      ),
    );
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
                isLoading: viewModel.isLoading,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
