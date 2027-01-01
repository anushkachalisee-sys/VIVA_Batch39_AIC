import 'package:flutter/foundation.dart';
import '../../../core/errors/failures.dart';
import '../data/artist_post_model.dart';
import '../domain/repositories/artist_post_repository.dart';

/// Presentation state management for Artist Posts & Announcements (US31).
/// Extends [ChangeNotifier] to update UI screens when posts loading state or data changes.
class ArtistPostProvider extends ChangeNotifier {
  final ArtistPostRepository repository;

  ArtistPostProvider({required this.repository});

  bool _isLoading = false;
  String? _errorMessage;
  List<ArtistPostModel> _artistPosts = [];

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<ArtistPostModel> get artistPosts => List.unmodifiable(_artistPosts);

  List<ArtistPostModel> get publishedPosts =>
      _artistPosts.where((post) => !post.isDraft).toList();

  List<ArtistPostModel> get draftPosts =>
      _artistPosts.where((post) => post.isDraft).toList();

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  /// Fetches all posts for the current artist.
  Future<void> fetchArtistPosts() async {
    _setLoading(true);
    _errorMessage = null;

    try {
      _artistPosts = await repository.getPostsByCurrentArtist();
    } on Failure catch (f) {
      _errorMessage = f.message;
    } catch (e) {
      _errorMessage = 'An unexpected error occurred: ${e.toString()}';
    } finally {
      _setLoading(false);
    }
  }

  /// Creates and directly publishes a new artist post.
  Future<bool> publishPost({
    required String content,
    required String category,
    List<String> mediaUrls = const [],
    String? attachedEventId,
  }) async {
    _setLoading(true);
    _errorMessage = null;

    try {
      final newPost = await repository.createAndPublishPost(
        content: content,
        category: category,
        mediaUrls: mediaUrls,
        attachedEventId: attachedEventId,
      );
      _artistPosts.insert(0, newPost);
      notifyListeners();
      return true;
    } on Failure catch (f) {
      _errorMessage = f.message;
      return false;
    } catch (e) {
      _errorMessage = 'Failed to publish post: ${e.toString()}';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Saves a new post as a draft.
  Future<bool> saveDraft({
    required String content,
    required String category,
    List<String> mediaUrls = const [],
    String? attachedEventId,
  }) async {
    _setLoading(true);
    _errorMessage = null;

    try {
      final draftPost = await repository.saveDraftPost(
        content: content,
        category: category,
        mediaUrls: mediaUrls,
        attachedEventId: attachedEventId,
      );
      _artistPosts.insert(0, draftPost);
      notifyListeners();
      return true;
    } on Failure catch (f) {
      _errorMessage = f.message;
      return false;
    } catch (e) {
      _errorMessage = 'Failed to save draft: ${e.toString()}';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Edits an existing post or draft.
  Future<bool> editPost(ArtistPostModel post) async {
    _setLoading(true);
    _errorMessage = null;

    try {
      final updatedPost = await repository.editPost(post);
      final index = _artistPosts.indexWhere((p) => p.postId == post.postId);
      if (index != -1) {
        _artistPosts[index] = updatedPost;
      }
      notifyListeners();
      return true;
    } on Failure catch (f) {
      _errorMessage = f.message;
      return false;
    } catch (e) {
      _errorMessage = 'Failed to edit post: ${e.toString()}';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Publishes an existing draft post.
  Future<bool> publishDraft(String postId) async {
    _setLoading(true);
    _errorMessage = null;

    try {
      final publishedPost = await repository.publishDraft(postId);
      final index = _artistPosts.indexWhere((p) => p.postId == postId);
      if (index != -1) {
        _artistPosts[index] = publishedPost;
      }
      notifyListeners();
      return true;
    } on Failure catch (f) {
      _errorMessage = f.message;
      return false;
    } catch (e) {
      _errorMessage = 'Failed to publish draft: ${e.toString()}';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Deletes an existing post or announcement.
  Future<bool> deletePost(String postId) async {
    _setLoading(true);
    _errorMessage = null;

    try {
      await repository.deletePost(postId);
      _artistPosts.removeWhere((p) => p.postId == postId);
      notifyListeners();
      return true;
    } on Failure catch (f) {
      _errorMessage = f.message;
      return false;
    } catch (e) {
      _errorMessage = 'Failed to delete post: ${e.toString()}';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}
