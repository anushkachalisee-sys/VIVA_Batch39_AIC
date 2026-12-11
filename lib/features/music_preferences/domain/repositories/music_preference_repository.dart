import '../entities/music_preference_entity.dart';

/// Domain repository contract for managing a user's music preferences.
abstract class MusicPreferenceRepository {
  /// Returns the currently authenticated user's UID, or null if signed out.
  String? getCurrentUserId();

  /// Persists a user's music preferences.
  Future<void> saveMusicPreferences(MusicPreference preferences);

  /// Retrieves saved music preferences for the given [userId], or null if none exist.
  Future<MusicPreference?> getMusicPreferencesByUserId(String userId);

  /// Updates an existing user's music preferences.
  Future<void> updateMusicPreferences(MusicPreference preferences);
}
