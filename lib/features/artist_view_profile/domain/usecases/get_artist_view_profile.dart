import '../entities/artist_view_profile_entity.dart';
import '../repositories/artist_view_profile_repository.dart';

/// Use case for retrieving an artist's public profile, songs, updates,
/// community summary, and upcoming events.
class GetArtistViewProfileUseCase {
  final ArtistViewProfileRepository _repository;

  const GetArtistViewProfileUseCase(this._repository);

  Future<ArtistViewProfileEntity?> execute({String? artistId}) {
    return _repository.getArtistViewProfile(artistId: artistId);
  }
}
