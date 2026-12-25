import '../../domain/entities/artist_relations_entity.dart';
import '../../domain/repositories/artist_relations_repository.dart';
import '../datasources/artist_relations_remote_datasource.dart';

/// Data-layer implementation of [ArtistRelationsRepository] backed by
/// Cloud Firestore.
class ArtistRelationsRepositoryImpl implements ArtistRelationsRepository {
  final ArtistRelationsRemoteDataSource remoteDataSource;

  ArtistRelationsRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Set<String>> getFollowedArtistIds() {
    return remoteDataSource.getFollowedArtistIds();
  }

  @override
  Future<Set<String>> getFavouriteArtistIds() {
    return remoteDataSource.getFavouriteArtistIds();
  }

  @override
  Future<ArtistRelationsEntity> getUserArtistRelations() async {
    final results = await Future.wait<Set<String>>([
      remoteDataSource.getFollowedArtistIds(),
      remoteDataSource.getFavouriteArtistIds(),
    ]);
    return ArtistRelationsEntity(
      followedArtistIds: results[0],
      favouriteArtistIds: results[1],
    );
  }

  @override
  Future<void> followArtist(String artistId) {
    return remoteDataSource.followArtist(artistId);
  }

  @override
  Future<void> unfollowArtist(String artistId) {
    return remoteDataSource.unfollowArtist(artistId);
  }

  @override
  Future<void> addFavouriteArtist(String artistId) {
    return remoteDataSource.addFavouriteArtist(artistId);
  }

  @override
  Future<void> removeFavouriteArtist(String artistId) {
    return remoteDataSource.removeFavouriteArtist(artistId);
  }
}
