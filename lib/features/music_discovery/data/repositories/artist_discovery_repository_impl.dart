import '../../domain/entities/discovered_artist_entity.dart';
import '../../domain/repositories/artist_discovery_repository.dart';
import '../datasources/artist_discovery_remote_datasource.dart';

/// Data-layer implementation of [ArtistDiscoveryRepository] backed by
/// Cloud Firestore.
class ArtistDiscoveryRepositoryImpl implements ArtistDiscoveryRepository {
  final ArtistDiscoveryRemoteDataSource remoteDataSource;

  ArtistDiscoveryRepositoryImpl({required this.remoteDataSource});

  @override
  Future<List<DiscoveredArtistEntity>> getArtists() async {
    final models = await remoteDataSource.getArtists();
    return models.map((model) => model.toEntity()).toList();
  }
}
