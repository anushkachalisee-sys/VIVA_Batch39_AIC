import 'package:flutter/foundation.dart';
import 'package:viva/core/constants/app_assets.dart';
import 'package:viva/core/errors/error_message_mapper.dart';
import '../../domain/entities/music_preference_entity.dart';
import '../../domain/repositories/music_preference_repository.dart';

/// Represents the asynchronous operation state of [MusicPreferencesViewModel].
enum MusicPreferencesStatus {
  initial,
  loading,
  success,
  error,
}

/// ViewModel managing state and business logic for US05 (Music Preferences & Genre Selection).
/// Communicates exclusively with the Domain layer via [MusicPreferenceRepository].
class MusicPreferencesViewModel extends ChangeNotifier {
  final MusicPreferenceRepository repository;

  MusicPreferencesViewModel({
    required this.repository,
  });

  final List<String> availableGenres = const [
    'Pop',
    'Hip-Hop',
    'R&B',
    'Rock',
    'Indie',
    'EDM',
    'K-Pop',
    'J-Pop',
    'Bollywood',
    'Nepali',
    'Classical',
    'Folk',
  ];

  final List<String> availableArtists = const [
    'Lana Del Rey',
    'Ariana Grande',
    'Justin Bieber',
    'Daniel Caesar',
    'SZA',
    'The Weekend',
  ];

  final Map<String, String> artistImages = const {
    'Lana Del Rey': AppAssets.lanaDelRey,
    'Ariana Grande': AppAssets.arianaGrande,
    'Justin Bieber': AppAssets.justinBieber,
    'Daniel Caesar': AppAssets.danielCaesar,
    'SZA': AppAssets.sza,
    'The Weekend': AppAssets.theWeekend,
  };

  final List<String> availableLanguages = const [
    'English',
    'Nepali',
    'Hindi',
    'Korean',
    'Japanese',
    'Spanish',
    'Other',
  ];

  final List<String> availableMoods = const [
    'Happy',
    'Chill',
    'Romantic',
    'Sad',
    'Energetic',
    'Late Night',
    'Study',
    'Workout',
    'Party',
    'Rainy Day',
  ];

  final List<String> availableListeningPreferences = const [
    'Headphones / Hi-Res',
    'Background',
    'Lyrics Focused',
    'Discovery',
    'Concerts / Live',
    'Instrumental',
    'Bass Boosted',
  ];

  final Set<String> _selectedGenres = <String>{};
  final Set<String> _selectedLanguages = <String>{};
  final Set<String> _selectedArtists = <String>{};
  final Set<String> _selectedMoods = <String>{};
  final Set<String> _selectedListeningPreferences = <String>{};

  String _artistSearchQuery = '';
  MusicPreferencesStatus _status = MusicPreferencesStatus.initial;
  String? _errorMessage;
  String? _successMessage;
  String? _activeUserId;
  MusicPreference? _loadedPreferences;
  bool _hasSavedPreferences = false;
  bool _isDisposed = false;

  Set<String> get selectedGenres => Set.unmodifiable(_selectedGenres);
  Set<String> get selectedLanguages => Set.unmodifiable(_selectedLanguages);
  Set<String> get selectedArtists => Set.unmodifiable(_selectedArtists);
  Set<String> get selectedMoods => Set.unmodifiable(_selectedMoods);
  Set<String> get selectedListeningPreferences =>
      Set.unmodifiable(_selectedListeningPreferences);

  String get artistSearchQuery => _artistSearchQuery;
  MusicPreferencesStatus get status => _status;
  bool get isLoading => _status == MusicPreferencesStatus.loading;
  bool get isSuccess => _status == MusicPreferencesStatus.success;
  bool get hasError => _status == MusicPreferencesStatus.error;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;
  MusicPreference? get loadedPreferences => _loadedPreferences;
  bool get hasSavedPreferences => _hasSavedPreferences;

  List<String> get filteredArtists {
    if (_artistSearchQuery.isEmpty) {
      return availableArtists;
    }
    final query = _artistSearchQuery.toLowerCase();
    return availableArtists
        .where((artist) => artist.toLowerCase().contains(query))
        .toList();
  }

  int get totalSelections =>
      _selectedGenres.length +
      _selectedLanguages.length +
      _selectedArtists.length +
      _selectedMoods.length +
      _selectedListeningPreferences.length;

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }

  @override
  void notifyListeners() {
    if (!_isDisposed) {
      super.notifyListeners();
    }
  }

  /// Loads preferences for [userId] (or the currently authenticated user)
  /// from the domain repository.
  Future<void> loadPreferences([String? userId]) async {
    final resolvedUserId = _resolveUserId(userId);
    if (resolvedUserId == null) {
      _resetUserScopedState();
      _setErrorState(
        'Please sign in to load your saved music preferences.',
      );
      return;
    }

    if (_activeUserId != resolvedUserId) {
      _resetUserScopedState();
      _activeUserId = resolvedUserId;
    }

    _setLoadingState();

    try {
      final preferences =
          await repository.getMusicPreferencesByUserId(resolvedUserId);
      if (preferences != null) {
        final preferenceOwner = preferences.userId.trim();
        if (preferenceOwner.isNotEmpty && preferenceOwner != resolvedUserId) {
          throw StateError(
            'Loaded preferences do not match the authenticated user.',
          );
        }
        _loadedPreferences = preferences;
        _hasSavedPreferences = true;
        _applyPreferenceLists(preferences);
        _successMessage = 'Music preferences loaded successfully.';
      } else {
        _loadedPreferences = null;
        _hasSavedPreferences = false;
        _clearAllSelections();
        _successMessage = 'No saved preferences found yet.';
      }
      _status = MusicPreferencesStatus.success;
    } catch (e) {
      _loadedPreferences = null;
      _hasSavedPreferences = false;
      _clearAllSelections();
      _status = MusicPreferencesStatus.error;
      _errorMessage = _formatErrorMessage(e);
    } finally {
      notifyListeners();
    }
  }

  /// Clears all user-specific selections and cached state on sign-out or account switch.
  void resetForSignedOutUser() {
    _resetUserScopedState();
    _artistSearchQuery = '';
    _status = MusicPreferencesStatus.initial;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }

  /// Saves current selections as music preferences for [userId]
  /// (or the currently authenticated user).
  Future<void> savePreferences([String? userId]) =>
      _persistPreferences(userId, isUpdate: false);

  /// Updates existing music preferences for [userId]
  /// (or the currently authenticated user) with current selections.
  Future<void> updatePreferences([String? userId]) =>
      _persistPreferences(userId, isUpdate: true);

  /// Updates existing preferences when already saved, otherwise creates them.
  Future<void> saveOrUpdatePreferences([String? userId]) =>
      _persistPreferences(userId, isUpdate: _hasSavedPreferences);

  // Genre selection
  void selectGenre(String genre) =>
      _setSelection(_selectedGenres, genre, selected: true);

  void deselectGenre(String genre) =>
      _setSelection(_selectedGenres, genre, selected: false);

  void toggleGenre(String genre) => _toggleSelection(_selectedGenres, genre);

  // Language selection
  void selectLanguage(String language) =>
      _setSelection(_selectedLanguages, language, selected: true);

  void deselectLanguage(String language) =>
      _setSelection(_selectedLanguages, language, selected: false);

  void toggleLanguage(String language) =>
      _toggleSelection(_selectedLanguages, language);

  // Artist selection
  void selectArtist(String artist) =>
      _setSelection(_selectedArtists, artist, selected: true);

  void deselectArtist(String artist) =>
      _setSelection(_selectedArtists, artist, selected: false);

  void toggleArtist(String artist) => _toggleSelection(_selectedArtists, artist);

  // Mood selection
  void selectMood(String mood) =>
      _setSelection(_selectedMoods, mood, selected: true);

  void deselectMood(String mood) =>
      _setSelection(_selectedMoods, mood, selected: false);

  void toggleMood(String mood) => _toggleSelection(_selectedMoods, mood);

  // Listening preference selection
  void selectListeningPreference(String preference) =>
      _setSelection(_selectedListeningPreferences, preference, selected: true);

  void deselectListeningPreference(String preference) =>
      _setSelection(_selectedListeningPreferences, preference, selected: false);

  void toggleListeningPreference(String preference) =>
      _toggleSelection(_selectedListeningPreferences, preference);

  void setArtistSearchQuery(String query) {
    final trimmed = query.trim();
    if (_artistSearchQuery != trimmed) {
      _artistSearchQuery = trimmed;
      notifyListeners();
    }
  }

  void clearArtistSearch() {
    if (_artistSearchQuery.isNotEmpty) {
      _artistSearchQuery = '';
      notifyListeners();
    }
  }

  /// Resets status and feedback messages back to [MusicPreferencesStatus.initial].
  void clearStatus() {
    _status = MusicPreferencesStatus.initial;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }

  /// Builds a [MusicPreference] entity from the current ViewModel selections.
  MusicPreference toEntity(String userId) {
    return MusicPreference(
      userId: userId,
      genres: List<String>.unmodifiable(_selectedGenres),
      languages: List<String>.unmodifiable(_selectedLanguages),
      artists: List<String>.unmodifiable(_selectedArtists),
      moods: List<String>.unmodifiable(_selectedMoods),
      listeningPreferences: List<String>.unmodifiable(
        _selectedListeningPreferences,
      ),
      updatedAt: DateTime.now().toUtc(),
    );
  }

  Future<void> _persistPreferences(
    String? userId, {
    required bool isUpdate,
  }) async {
    final resolvedUserId = _resolveUserId(userId);
    if (resolvedUserId == null) {
      _setErrorState(
        'Please sign in to save your music preferences.',
      );
      return;
    }

    _setLoadingState();

    try {
      _activeUserId = resolvedUserId;
      final preference = toEntity(resolvedUserId);
      if (isUpdate) {
        await repository.updateMusicPreferences(preference);
      } else {
        await repository.saveMusicPreferences(preference);
      }
      _hasSavedPreferences = true;
      _loadedPreferences = preference;
      _status = MusicPreferencesStatus.success;
      _successMessage = isUpdate
          ? 'Music preferences updated successfully.'
          : 'Music preferences saved successfully.';
    } catch (e) {
      _status = MusicPreferencesStatus.error;
      _errorMessage = _formatErrorMessage(e);
    } finally {
      notifyListeners();
    }
  }

  String? _resolveUserId([String? userId]) {
    if (userId != null && userId.trim().isNotEmpty) {
      return userId.trim();
    }
    final currentUserId = repository.getCurrentUserId();
    if (currentUserId != null && currentUserId.trim().isNotEmpty) {
      return currentUserId.trim();
    }
    return null;
  }

  void _setLoadingState() {
    _status = MusicPreferencesStatus.loading;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }

  void _setErrorState(String message) {
    _status = MusicPreferencesStatus.error;
    _errorMessage = message;
    _successMessage = null;
    notifyListeners();
  }

  void _resetUserScopedState() {
    _activeUserId = null;
    _loadedPreferences = null;
    _hasSavedPreferences = false;
    _clearAllSelections();
  }

  void _clearAllSelections() {
    _selectedGenres.clear();
    _selectedLanguages.clear();
    _selectedArtists.clear();
    _selectedMoods.clear();
    _selectedListeningPreferences.clear();
  }

  void _applyPreferenceLists(MusicPreference preferences) {
    _selectedGenres
      ..clear()
      ..addAll(preferences.genres);
    _selectedLanguages
      ..clear()
      ..addAll(preferences.languages);
    _selectedArtists
      ..clear()
      ..addAll(preferences.artists);
    _selectedMoods
      ..clear()
      ..addAll(preferences.moods);
    _selectedListeningPreferences
      ..clear()
      ..addAll(preferences.listeningPreferences);
  }

  void _setSelection(
    Set<String> target,
    String value, {
    required bool selected,
  }) {
    final normalized = value.trim();
    if (normalized.isEmpty) return;

    final changed =
        selected ? target.add(normalized) : target.remove(normalized);
    if (changed) {
      notifyListeners();
    }
  }

  void _toggleSelection(Set<String> target, String value) {
    final normalized = value.trim();
    if (normalized.isEmpty) return;

    if (!target.remove(normalized)) {
      target.add(normalized);
    }
    notifyListeners();
  }

  String _formatErrorMessage(Object error) {
    return ErrorMessageMapper.map(error);
  }
}
