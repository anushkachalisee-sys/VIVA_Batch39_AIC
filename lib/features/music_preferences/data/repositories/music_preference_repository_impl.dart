import '../../domain/entities/music_preference_entity.dart';
import '../../domain/repositories/music_preference_repository.dart';
import '../datasources/music_preference_firestore_datasource.dart';
import '../models/music_preference_model.dart';

/// Data-layer implementation of [MusicPreferenceRepository] backed by Cloud Firestore.
class MusicPreferenceRepositoryImpl implements MusicPreferenceRepository {
  final MusicPreferenceFirestoreDataSource remoteDataSource;

  MusicPreferenceRepositoryImpl({required this.remoteDataSource});

  @override
  String? getCurrentUserId() => remoteDataSource.getCurrentUserId();

  @override
  Future<void> saveMusicPreferences(MusicPreference preferences) async {
    final model = MusicPreferenceModel.fromEntity(preferences);
    await remoteDataSource.saveMusicPreferences(model);
  }

  @override
  Future<MusicPreference?> getMusicPreferencesByUserId(String userId) async {
    final model = await remoteDataSource.getMusicPreferencesByUserId(userId);
    return model?.toEntity();
  }

  @override
  Future<void> updateMusicPreferences(MusicPreference preferences) async {
    final model = MusicPreferenceModel.fromEntity(preferences);
    await remoteDataSource.updateMusicPreferences(model);
  }
}
