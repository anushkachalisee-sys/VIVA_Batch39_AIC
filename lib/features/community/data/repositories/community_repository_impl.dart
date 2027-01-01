import '../../../../core/errors/failures.dart';
import '../../domain/repositories/community_repository.dart';
import '../datasources/community_remote_datasource.dart';
import '../models/community_model.dart';
import '../models/discussion_model.dart';
import '../models/reply_model.dart';
import '../models/song_attachment_model.dart';

/// Repository implementation for [CommunityRepository] backed by [CommunityRemoteDataSource].
class CommunityRepositoryImpl implements CommunityRepository {
  final CommunityRemoteDataSource remoteDataSource;

  const CommunityRepositoryImpl({required this.remoteDataSource});

  @override
  Future<List<CommunityModel>> getPublicCommunities() async {
    try {
      return await remoteDataSource.getPublicCommunities();
    } on Failure {
      rethrow;
    } catch (e) {
      throw ServerFailure('Failed to fetch public communities: ${e.toString()}');
    }
  }

  @override
  Future<CommunityModel?> getCommunityById(String communityId) async {
    try {
      return await remoteDataSource.getCommunityById(communityId);
    } on Failure {
      rethrow;
    } catch (e) {
      throw ServerFailure('Failed to fetch community: ${e.toString()}');
    }
  }

  @override
  Future<bool> hasUserJoinedCommunity(String communityId) async {
    try {
      return await remoteDataSource.hasUserJoinedCommunity(communityId);
    } on Failure {
      rethrow;
    } catch (e) {
      throw ServerFailure('Failed to check community membership: ${e.toString()}');
    }
  }

  @override
  Future<void> joinCommunity(String communityId) async {
    try {
      return await remoteDataSource.joinCommunity(communityId);
    } on Failure {
      rethrow;
    } catch (e) {
      throw ServerFailure('Failed to join community: ${e.toString()}');
    }
  }

  @override
  Future<void> leaveCommunity(String communityId) async {
    try {
      return await remoteDataSource.leaveCommunity(communityId);
    } on Failure {
      rethrow;
    } catch (e) {
      throw ServerFailure('Failed to leave community: ${e.toString()}');
    }
  }

  @override
  Future<List<Map<String, dynamic>>> getCommunityMembers(String communityId) async {
    try {
      return await remoteDataSource.getCommunityMembers(communityId);
    } on Failure {
      rethrow;
    } catch (e) {
      throw ServerFailure('Failed to fetch community members: ${e.toString()}');
    }
  }

  @override
  Future<List<DiscussionModel>> getPublishedDiscussions({
    String? communityId,
    String? category,
  }) async {
    try {
      return await remoteDataSource.getPublishedDiscussions(
        communityId: communityId,
        category: category,
      );
    } on Failure {
      rethrow;
    } catch (e) {
      throw ServerFailure('Failed to fetch published discussions: ${e.toString()}');
    }
  }

  @override
  Future<DiscussionModel?> getDiscussionById(String discussionId) async {
    try {
      return await remoteDataSource.getDiscussionById(discussionId);
    } on Failure {
      rethrow;
    } catch (e) {
      throw ServerFailure('Failed to fetch discussion: ${e.toString()}');
    }
  }

  @override
  Future<List<DiscussionModel>> getCurrentUserDrafts() async {
    try {
      return await remoteDataSource.getCurrentUserDrafts();
    } on Failure {
      rethrow;
    } catch (e) {
      throw ServerFailure('Failed to fetch user drafts: ${e.toString()}');
    }
  }

  @override
  Future<DiscussionModel> publishDiscussion({
    required String title,
    required String openingMessage,
    required String category,
    String? communityId,
    SongAttachmentModel? attachedSong,
  }) async {
    try {
      return await remoteDataSource.publishDiscussion(
        title: title,
        openingMessage: openingMessage,
        category: category,
        communityId: communityId,
        attachedSong: attachedSong,
      );
    } on Failure {
      rethrow;
    } catch (e) {
      throw ServerFailure('Failed to publish discussion: ${e.toString()}');
    }
  }

  @override
  Future<DiscussionModel> saveDraft({
    required String title,
    required String openingMessage,
    required String category,
    String? communityId,
    SongAttachmentModel? attachedSong,
  }) async {
    try {
      return await remoteDataSource.saveDraft(
        title: title,
        openingMessage: openingMessage,
        category: category,
        communityId: communityId,
        attachedSong: attachedSong,
      );
    } on Failure {
      rethrow;
    } catch (e) {
      throw ServerFailure('Failed to save draft: ${e.toString()}');
    }
  }

  @override
  Future<DiscussionModel> updateDiscussion(DiscussionModel discussion) async {
    try {
      return await remoteDataSource.updateDiscussion(discussion);
    } on Failure {
      rethrow;
    } catch (e) {
      throw ServerFailure('Failed to update discussion: ${e.toString()}');
    }
  }

  @override
  Future<void> deleteDiscussion(String discussionId) async {
    try {
      return await remoteDataSource.deleteDiscussion(discussionId);
    } on Failure {
      rethrow;
    } catch (e) {
      throw ServerFailure('Failed to delete discussion: ${e.toString()}');
    }
  }

  @override
  Future<bool> toggleLikeDiscussion(String discussionId) async {
    try {
      return await remoteDataSource.toggleLikeDiscussion(discussionId);
    } on Failure {
      rethrow;
    } catch (e) {
      throw ServerFailure('Failed to toggle discussion like: ${e.toString()}');
    }
  }

  @override
  Future<bool> hasUserLikedDiscussion(String discussionId) async {
    try {
      return await remoteDataSource.hasUserLikedDiscussion(discussionId);
    } on Failure {
      rethrow;
    } catch (e) {
      throw ServerFailure('Failed to check discussion like status: ${e.toString()}');
    }
  }

  @override
  Future<bool> toggleBookmarkDiscussion(String discussionId) async {
    try {
      return await remoteDataSource.toggleBookmarkDiscussion(discussionId);
    } on Failure {
      rethrow;
    } catch (e) {
      throw ServerFailure('Failed to toggle discussion bookmark: ${e.toString()}');
    }
  }

  @override
  Future<bool> hasUserBookmarkedDiscussion(String discussionId) async {
    try {
      return await remoteDataSource.hasUserBookmarkedDiscussion(discussionId);
    } on Failure {
      rethrow;
    } catch (e) {
      throw ServerFailure('Failed to check discussion bookmark status: ${e.toString()}');
    }
  }

  @override
  Future<List<ReplyModel>> getRepliesForDiscussion(String discussionId) async {
    try {
      return await remoteDataSource.getRepliesForDiscussion(discussionId);
    } on Failure {
      rethrow;
    } catch (e) {
      throw ServerFailure('Failed to fetch discussion replies: ${e.toString()}');
    }
  }

  @override
  Future<ReplyModel> addReply({
    required String discussionId,
    required String content,
    String? parentReplyId,
    String? replyId,
  }) async {
    try {
      return await remoteDataSource.addReply(
        discussionId: discussionId,
        content: content,
        parentReplyId: parentReplyId,
        replyId: replyId,
      );
    } on Failure {
      rethrow;
    } catch (e) {
      throw ServerFailure('Failed to add reply: ${e.toString()}');
    }
  }

  @override
  Future<void> deleteReply(String discussionId, String replyId) async {
    try {
      return await remoteDataSource.deleteReply(discussionId, replyId);
    } on Failure {
      rethrow;
    } catch (e) {
      throw ServerFailure('Failed to delete reply: ${e.toString()}');
    }
  }

  @override
  Future<bool> toggleLikeReply(String discussionId, String replyId) async {
    try {
      return await remoteDataSource.toggleLikeReply(discussionId, replyId);
    } on Failure {
      rethrow;
    } catch (e) {
      throw ServerFailure('Failed to toggle reply like: ${e.toString()}');
    }
  }

  @override
  Future<bool> hasUserLikedReply(String discussionId, String replyId) async {
    try {
      return await remoteDataSource.hasUserLikedReply(discussionId, replyId);
    } on Failure {
      rethrow;
    } catch (e) {
      throw ServerFailure('Failed to check reply like status: ${e.toString()}');
    }
  }
}
