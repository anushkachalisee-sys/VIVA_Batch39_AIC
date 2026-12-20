import '../entities/discovered_artist_entity.dart';

/// Domain repository contract for retrieving registered artists for discovery.
abstract class ArtistDiscoveryRepository {
  /// Fetches registered artists from Cloud Firestore.
  Future<List<DiscoveredArtistEntity>> getArtists();
}
