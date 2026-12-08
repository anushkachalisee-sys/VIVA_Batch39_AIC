/// Domain entity representing a user's music preferences for US05.
class MusicPreference {
  static const Object _unset = Object();

  final String userId;
  final List<String> genres;
  final List<String> languages;
  final List<String> artists;
  final List<String> moods;
  final List<String> listeningPreferences;
  final DateTime? updatedAt;

  const MusicPreference({
    required this.userId,
    required this.genres,
    required this.languages,
    required this.artists,
    required this.moods,
    this.listeningPreferences = const <String>[],
    this.updatedAt,
  });

  /// Creates a copy of this [MusicPreference] with optional updated fields.
  ///
  /// Passing `updatedAt: null` explicitly clears [updatedAt], whereas omitting
  /// [updatedAt] preserves the existing value.
  MusicPreference copyWith({
    String? userId,
    List<String>? genres,
    List<String>? languages,
    List<String>? artists,
    List<String>? moods,
    List<String>? listeningPreferences,
    Object? updatedAt = _unset,
  }) {
    return MusicPreference(
      userId: userId ?? this.userId,
      genres: genres ?? this.genres,
      languages: languages ?? this.languages,
      artists: artists ?? this.artists,
      moods: moods ?? this.moods,
      listeningPreferences: listeningPreferences ?? this.listeningPreferences,
      updatedAt: identical(updatedAt, _unset)
          ? this.updatedAt
          : updatedAt as DateTime?,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is MusicPreference &&
        other.userId == userId &&
        _listsEqual(other.genres, genres) &&
        _listsEqual(other.languages, languages) &&
        _listsEqual(other.artists, artists) &&
        _listsEqual(other.moods, moods) &&
        _listsEqual(other.listeningPreferences, listeningPreferences) &&
        other.updatedAt == updatedAt;
  }

  @override
  int get hashCode => Object.hash(
        userId,
        Object.hashAll(genres),
        Object.hashAll(languages),
        Object.hashAll(artists),
        Object.hashAll(moods),
        Object.hashAll(listeningPreferences),
        updatedAt,
      );

  static bool _listsEqual(List<String> a, List<String> b) {
    if (identical(a, b)) return true;
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
