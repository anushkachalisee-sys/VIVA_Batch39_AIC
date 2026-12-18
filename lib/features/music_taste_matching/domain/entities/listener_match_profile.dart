/// Filter categories displayed on the US09 Listener Discovery Screen.
enum DiscoveryFilterCategory {
  all('All'),
  mostCompatible('Most Compatible'),
  online('Online'),
  nearby('Nearby');

  final String label;

  const DiscoveryFilterCategory(this.label);
}

/// Pure domain entity representing a recommended listener profile for US09
/// Music Taste Matching. Structured so a backend datasource can hydrate it
/// later without changing presentation widgets.
class ListenerMatchProfile {
  final String id;
  final String username;
  final String displayName;
  final String bio;
  final String avatarAsset;
  final bool isVerified;
  final bool isOnline;
  final bool isNearby;
  final String? distanceLabel;
  final int matchPercentage;
  final List<String> genres;
  final List<String> favoriteArtists;
  final List<String> favoriteMoods;
  final List<String> commonInterests;
  final String? currentVibeTrack;
  final int mutualCommunitiesCount;

  const ListenerMatchProfile({
    required this.id,
    required this.username,
    required this.displayName,
    required this.bio,
    required this.avatarAsset,
    required this.isVerified,
    required this.isOnline,
    required this.isNearby,
    this.distanceLabel,
    required this.matchPercentage,
    required this.genres,
    required this.favoriteArtists,
    required this.favoriteMoods,
    required this.commonInterests,
    this.currentVibeTrack,
    this.mutualCommunitiesCount = 1,
  });
}

/// Frontend view-model entity representing the active user's music taste profile
/// used in the header and Taste Comparison screen.
class CurrentUserTasteProfile {
  final String displayName;
  final String username;
  final String bio;
  final String? photoUrl;
  final String avatarAsset;
  final List<String> genres;
  final List<String> favoriteArtists;
  final List<String> favoriteMoods;
  final List<String> musicInterests;

  const CurrentUserTasteProfile({
    required this.displayName,
    required this.username,
    required this.bio,
    this.photoUrl,
    required this.avatarAsset,
    required this.genres,
    required this.favoriteArtists,
    required this.favoriteMoods,
    required this.musicInterests,
  });

  CurrentUserTasteProfile copyWith({
    String? displayName,
    String? username,
    String? bio,
    String? photoUrl,
    String? avatarAsset,
    List<String>? genres,
    List<String>? favoriteArtists,
    List<String>? favoriteMoods,
    List<String>? musicInterests,
  }) {
    return CurrentUserTasteProfile(
      displayName: displayName ?? this.displayName,
      username: username ?? this.username,
      bio: bio ?? this.bio,
      photoUrl: photoUrl ?? this.photoUrl,
      avatarAsset: avatarAsset ?? this.avatarAsset,
      genres: genres ?? this.genres,
      favoriteArtists: favoriteArtists ?? this.favoriteArtists,
      favoriteMoods: favoriteMoods ?? this.favoriteMoods,
      musicInterests: musicInterests ?? this.musicInterests,
    );
  }
}

/// Structured comparison breakdown between [currentUser] and [listener]
/// derived purely from their profile lists for UI presentation.
class TasteComparisonBreakdown {
  final List<String> sharedGenres;
  final List<String> sharedArtists;
  final List<String> sharedMoods;
  final List<String> currentUserOnlyGenres;
  final List<String> listenerOnlyGenres;
  final List<String> currentUserOnlyArtists;
  final List<String> listenerOnlyArtists;
  final List<String> currentUserOnlyMoods;
  final List<String> listenerOnlyMoods;

  const TasteComparisonBreakdown({
    required this.sharedGenres,
    required this.sharedArtists,
    required this.sharedMoods,
    required this.currentUserOnlyGenres,
    required this.listenerOnlyGenres,
    required this.currentUserOnlyArtists,
    required this.listenerOnlyArtists,
    required this.currentUserOnlyMoods,
    required this.listenerOnlyMoods,
  });

  factory TasteComparisonBreakdown.fromProfiles({
    required CurrentUserTasteProfile currentUser,
    required ListenerMatchProfile listener,
  }) {
    final userGenreSet = currentUser.genres.toSet();
    final listenerGenreSet = listener.genres.toSet();
    final userArtistSet = currentUser.favoriteArtists.toSet();
    final listenerArtistSet = listener.favoriteArtists.toSet();
    final userMoodSet = currentUser.favoriteMoods.toSet();
    final listenerMoodSet = listener.favoriteMoods.toSet();

    return TasteComparisonBreakdown(
      sharedGenres: currentUser.genres
          .where(listenerGenreSet.contains)
          .toList(growable: false),
      sharedArtists: currentUser.favoriteArtists
          .where(listenerArtistSet.contains)
          .toList(growable: false),
      sharedMoods: currentUser.favoriteMoods
          .where(listenerMoodSet.contains)
          .toList(growable: false),
      currentUserOnlyGenres: currentUser.genres
          .where((g) => !listenerGenreSet.contains(g))
          .toList(growable: false),
      listenerOnlyGenres: listener.genres
          .where((g) => !userGenreSet.contains(g))
          .toList(growable: false),
      currentUserOnlyArtists: currentUser.favoriteArtists
          .where((a) => !listenerArtistSet.contains(a))
          .toList(growable: false),
      listenerOnlyArtists: listener.favoriteArtists
          .where((a) => !userArtistSet.contains(a))
          .toList(growable: false),
      currentUserOnlyMoods: currentUser.favoriteMoods
          .where((m) => !listenerMoodSet.contains(m))
          .toList(growable: false),
      listenerOnlyMoods: listener.favoriteMoods
          .where((m) => !userMoodSet.contains(m))
          .toList(growable: false),
    );
  }

  int get totalSharedCount =>
      sharedGenres.length + sharedArtists.length + sharedMoods.length;
}
