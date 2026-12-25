/// Domain entity representing an artist discovered from Cloud Firestore.
class DiscoveredArtistEntity {
  final String uid;
  final String displayName;
  final String? photoUrl;
  final String? bio;
  final String genre;
  final String? artistType;
  final String followersLabel;
  final bool isFeatured;

  const DiscoveredArtistEntity({
    required this.uid,
    required this.displayName,
    this.photoUrl,
    this.bio,
    required this.genre,
    this.artistType,
    this.followersLabel = '0 followers',
    this.isFeatured = false,
  });
}
