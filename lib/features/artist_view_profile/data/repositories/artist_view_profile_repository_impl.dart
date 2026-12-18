import '../../domain/entities/artist_view_profile_entity.dart';
import '../../domain/repositories/artist_view_profile_repository.dart';
import '../datasources/artist_view_profile_remote_datasource.dart';

/// Data-layer implementation of [ArtistViewProfileRepository] backed by
/// Cloud Firestore.
class ArtistViewProfileRepositoryImpl implements ArtistViewProfileRepository {
  final ArtistViewProfileRemoteDataSource remoteDataSource;

  ArtistViewProfileRepositoryImpl({required this.remoteDataSource});

  @override
  Future<ArtistViewProfileEntity?> getArtistViewProfile({
    String? artistId,
  }) async {
    final model = await remoteDataSource.getArtistViewProfile(
      artistId: artistId,
    );
    return model?.toEntity();
  }
}
