import 'dart:typed_data';

import '../../../../core/errors/failures.dart';
import '../../domain/repositories/artist_profile_repository.dart';
import '../datasources/artist_profile_remote_datasource.dart';
import '../models/artist_profile_model.dart';

/// Repository implementation for [ArtistProfileRepository] backed by [ArtistProfileRemoteDataSource].
class ArtistProfileRepositoryImpl implements ArtistProfileRepository {
  final ArtistProfileRemoteDataSource remoteDataSource;

  const ArtistProfileRepositoryImpl({required this.remoteDataSource});

  @override
  Future<ArtistProfileModel> getArtistProfile() async {
    try {
      return await remoteDataSource.getArtistProfile();
    } on Failure {
      rethrow;
    } catch (e) {
      throw ServerFailure('Failed to fetch artist profile: ${e.toString()}');
    }
  }

  @override
  Future<ArtistProfileModel> updateArtistProfile({
    String? displayName,
    String? username,
    bool clearUsername = false,
    String? bio,
    bool clearBio = false,
    String? location,
    bool clearLocation = false,
    String? photoUrl,
    String? stageName,
    String? genre,
    List<String>? additionalGenres,
    Map<String, dynamic>? socialLinks,
    String? coverUrl,
  }) async {
    try {
      return await remoteDataSource.updateArtistProfile(
        displayName: displayName,
        username: username,
        clearUsername: clearUsername,
        bio: bio,
        clearBio: clearBio,
        location: location,
        clearLocation: clearLocation,
        photoUrl: photoUrl,
        stageName: stageName,
        genre: genre,
        additionalGenres: additionalGenres,
        socialLinks: socialLinks,
        coverUrl: coverUrl,
      );
    } on Failure {
      rethrow;
    } catch (e) {
      throw ServerFailure('Failed to update artist profile: ${e.toString()}');
    }
  }

  @override
  Future<String> uploadAvatar({
    required Uint8List bytes,
    required String fileName,
  }) async {
    try {
      return await remoteDataSource.uploadAvatar(
        bytes: bytes,
        fileName: fileName,
      );
    } on Failure {
      rethrow;
    } catch (e) {
      throw StorageFailure('Failed to upload avatar image: ${e.toString()}');
    }
  }

  @override
  Future<String> uploadCoverImage({
    required Uint8List bytes,
    required String fileName,
  }) async {
    try {
      return await remoteDataSource.uploadCoverImage(
        bytes: bytes,
        fileName: fileName,
      );
    } on Failure {
      rethrow;
    } catch (e) {
      throw StorageFailure('Failed to upload cover image: ${e.toString()}');
    }
  }
}
