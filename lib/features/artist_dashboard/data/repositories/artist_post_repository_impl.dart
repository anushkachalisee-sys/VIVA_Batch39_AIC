import '../../../../core/errors/failures.dart';
import '../../domain/repositories/artist_post_repository.dart';
import '../artist_post_model.dart';
import '../datasources/artist_post_remote_datasource.dart';

/// Repository implementation for [ArtistPostRepository] backed by [ArtistPostRemoteDataSource].
class ArtistPostRepositoryImpl implements ArtistPostRepository {
  final ArtistPostRemoteDataSource remoteDataSource;

  ArtistPostRepositoryImpl({required this.remoteDataSource});

  @override
  Future<ArtistPostModel> createAndPublishPost({
    required String content,
    required String category,
    List<String> mediaUrls = const [],
    String? attachedEventId,
  }) async {
    try {
      return await remoteDataSource.createPost(
        content: content,
        category: category,
        mediaUrls: mediaUrls,
        attachedEventId: attachedEventId,
        isDraft: false,
      );
    } on Failure {
      rethrow;
    } catch (e) {
      throw ServerFailure('Failed to publish post: ${e.toString()}');
    }
  }

  @override
  Future<ArtistPostModel> saveDraftPost({
    required String content,
    required String category,
    List<String> mediaUrls = const [],
    String? attachedEventId,
  }) async {
    try {
      return await remoteDataSource.createPost(
        content: content,
        category: category,
        mediaUrls: mediaUrls,
        attachedEventId: attachedEventId,
        isDraft: true,
      );
    } on Failure {
      rethrow;
    } catch (e) {
      throw ServerFailure('Failed to save draft: ${e.toString()}');
    }
  }

  @override
  Future<ArtistPostModel> editPost(ArtistPostModel post) async {
    try {
      return await remoteDataSource.updatePost(post);
    } on Failure {
      rethrow;
    } catch (e) {
      throw ServerFailure('Failed to update post: ${e.toString()}');
    }
  }

  @override
  Future<ArtistPostModel> publishDraft(String postId) async {
    try {
      return await remoteDataSource.publishDraft(postId);
    } on Failure {
      rethrow;
    } catch (e) {
      throw ServerFailure('Failed to publish draft: ${e.toString()}');
    }
  }

  @override
  Future<List<ArtistPostModel>> getPostsByCurrentArtist() async {
    try {
      return await remoteDataSource.getPostsByCurrentArtist();
    } on Failure {
      rethrow;
    } catch (e) {
      throw ServerFailure('Failed to fetch artist posts: ${e.toString()}');
    }
  }

  @override
  Future<void> deletePost(String postId) async {
    try {
      await remoteDataSource.deletePost(postId);
    } on Failure {
      rethrow;
    } catch (e) {
      throw ServerFailure('Failed to delete post: ${e.toString()}');
    }
  }
}
