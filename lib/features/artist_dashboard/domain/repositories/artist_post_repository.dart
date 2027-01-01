import '../../data/artist_post_model.dart';

/// Abstract domain repository interface for Artist Posts & Announcements (US31).
abstract class ArtistPostRepository {
  /// Creates and publishes a new post directly.
  Future<ArtistPostModel> createAndPublishPost({
    required String content,
    required String category,
    List<String> mediaUrls = const [],
    String? attachedEventId,
  });

  /// Saves a new post as a draft.
  Future<ArtistPostModel> saveDraftPost({
    required String content,
    required String category,
    List<String> mediaUrls = const [],
    String? attachedEventId,
  });

  /// Edits an existing post or draft owned by the authenticated artist.
  Future<ArtistPostModel> editPost(ArtistPostModel post);

  /// Publishes an existing draft post.
  Future<ArtistPostModel> publishDraft(String postId);

  /// Retrieves all posts (both published and drafts) created by the logged-in artist.
  Future<List<ArtistPostModel>> getPostsByCurrentArtist();

  /// Deletes an existing post or draft owned by the authenticated artist.
  Future<void> deletePost(String postId);
}
