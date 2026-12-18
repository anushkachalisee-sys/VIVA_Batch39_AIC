import '../entities/artist_view_profile_entity.dart';

/// Domain repository contract for US12 Artist View Profile.
abstract class ArtistViewProfileRepository {
  /// Retrieves the artist profile and associated sections for [artistId].
  ///
  /// When [artistId] is `null`, implementations may resolve the currently
  /// authenticated artist or a default artist profile if available.
  /// Returns `null` when no matching artist profile exists.
  Future<ArtistViewProfileEntity?> getArtistViewProfile({String? artistId});
}
