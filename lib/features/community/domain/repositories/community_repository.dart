import '../../data/models/community_model.dart';
import '../../data/models/discussion_model.dart';
import '../../data/models/reply_model.dart';
import '../../data/models/song_attachment_model.dart';

/// Abstract domain repository interface for US13 (Public Fan Communities).
abstract class CommunityRepository {
  /// Fetches all public fan communities.
  Future<List<CommunityModel>> getPublicCommunities();

  /// Fetches an individual community by its [communityId].
  Future<CommunityModel?> getCommunityById(String communityId);

  /// Checks whether the authenticated user has joined the specified community.
  Future<bool> hasUserJoinedCommunity(String communityId);

  /// Idempotently joins an existing community and increments its fan count.
  Future<void> joinCommunity(String communityId);

  /// Idempotently leaves a community and decrements its fan count.
  Future<void> leaveCommunity(String communityId);

  /// Fetches members belonging to a community.
  Future<List<Map<String, dynamic>>> getCommunityMembers(String communityId);

  /// Fetches published (non-draft) discussions, optionally filtered by community or category.
  Future<List<DiscussionModel>> getPublishedDiscussions({
    String? communityId,
    String? category,
  });

  /// Fetches an individual discussion by [discussionId].
  Future<DiscussionModel?> getDiscussionById(String discussionId);

  /// Fetches drafts created by the currently authenticated user.
  Future<List<DiscussionModel>> getCurrentUserDrafts();

  /// Publishes a new discussion to Firestore.
  Future<DiscussionModel> publishDiscussion({
    required String title,
    required String openingMessage,
    required String category,
    String? communityId,
    SongAttachmentModel? attachedSong,
  });

  /// Saves a discussion as a private draft in Firestore.
  Future<DiscussionModel> saveDraft({
    required String title,
    required String openingMessage,
    required String category,
    String? communityId,
    SongAttachmentModel? attachedSong,
  });

  /// Updates an existing discussion owned by the authenticated user.
  Future<DiscussionModel> updateDiscussion(DiscussionModel discussion);

  /// Deletes an existing discussion and all associated subcollections owned by the authenticated user.
  Future<void> deleteDiscussion(String discussionId);

  /// Toggles like on a discussion transactionally and returns the new liked state.
  Future<bool> toggleLikeDiscussion(String discussionId);

  /// Checks whether the authenticated user has liked a discussion.
  Future<bool> hasUserLikedDiscussion(String discussionId);

  /// Toggles bookmark on a discussion and returns the new bookmarked state.
  Future<bool> toggleBookmarkDiscussion(String discussionId);

  /// Checks whether the authenticated user has bookmarked a discussion.
  Future<bool> hasUserBookmarkedDiscussion(String discussionId);

  /// Fetches all replies for a discussion.
  Future<List<ReplyModel>> getRepliesForDiscussion(String discussionId);

  /// Adds a reply (or nested reply) to a discussion with an optional stable [replyId].
  Future<ReplyModel> addReply({
    required String discussionId,
    required String content,
    String? parentReplyId,
    String? replyId,
  });

  /// Deletes an existing reply (and any nested descendants) owned by the authenticated user.
  Future<void> deleteReply(String discussionId, String replyId);

  /// Toggles like on a reply and returns the new liked state.
  Future<bool> toggleLikeReply(String discussionId, String replyId);

  /// Checks whether the authenticated user has liked a reply.
  Future<bool> hasUserLikedReply(String discussionId, String replyId);
}
