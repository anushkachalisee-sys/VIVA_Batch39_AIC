import '../entities/artist_relations_entity.dart';

/// Domain repository contract for managing the authenticated listener's
/// followed and favourite artists in Cloud Firestore.
abstract class ArtistRelationsRepository {
  /// Returns the set of Firebase artist UIDs followed by the current listener.
  Future<Set<String>> getFollowedArtistIds();

  /// Returns the set of Firebase artist UIDs favourited by the current listener.
  Future<Set<String>> getFavouriteArtistIds();

  /// Returns both followed and favourite artist UIDs for the current listener.
  Future<ArtistRelationsEntity> getUserArtistRelations();

  /// Follows the artist identified by [artistId] (Firebase Auth UID).
  Future<void> followArtist(String artistId);

  /// Unfollows the artist identified by [artistId] (Firebase Auth UID).
  Future<void> unfollowArtist(String artistId);

  /// Adds the artist identified by [artistId] (Firebase Auth UID) to favourites.
  Future<void> addFavouriteArtist(String artistId);

  /// Removes the artist identified by [artistId] (Firebase Auth UID) from favourites.
  Future<void> removeFavouriteArtist(String artistId);
}
