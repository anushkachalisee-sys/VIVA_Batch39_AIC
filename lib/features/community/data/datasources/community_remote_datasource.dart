import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../../core/errors/failures.dart';
import '../models/community_model.dart';
import '../models/discussion_model.dart';
import '../models/reply_model.dart';
import '../models/song_attachment_model.dart';

/// Abstract contract for [CommunityRemoteDataSource] operations on Cloud Firestore and Cloud Functions
/// supporting public fan communities, discussions, replies, likes, bookmarks, and memberships.
abstract class CommunityRemoteDataSource {
  /// Fetches all public fan communities.
  Future<List<CommunityModel>> getPublicCommunities();

  /// Fetches an individual community by its [communityId].
  Future<CommunityModel?> getCommunityById(String communityId);

  /// Checks whether the authenticated user has joined the specified community.
  Future<bool> hasUserJoinedCommunity(String communityId);

  /// Idempotently joins an existing community via Cloud Functions and increments its fan count.
  Future<void> joinCommunity(String communityId);

  /// Idempotently leaves a community via Cloud Functions and decrements its fan count.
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

  /// Deletes an existing discussion and all associated subcollections via Cloud Functions.
  Future<void> deleteDiscussion(String discussionId);

  /// Toggles like on a discussion via Cloud Functions and returns the new liked state.
  Future<bool> toggleLikeDiscussion(String discussionId);

  /// Checks whether the authenticated user has liked a discussion.
  Future<bool> hasUserLikedDiscussion(String discussionId);

  /// Toggles bookmark on a discussion and returns the new bookmarked state.
  Future<bool> toggleBookmarkDiscussion(String discussionId);

  /// Checks whether the authenticated user has bookmarked a discussion.
  Future<bool> hasUserBookmarkedDiscussion(String discussionId);

  /// Fetches all replies for a discussion.
  Future<List<ReplyModel>> getRepliesForDiscussion(String discussionId);

  /// Adds a reply (or nested reply) to a discussion via Cloud Functions with an optional stable [replyId].
  Future<ReplyModel> addReply({
    required String discussionId,
    required String content,
    String? parentReplyId,
    String? replyId,
  });

  /// Deletes an existing reply (and any nested descendants) via Cloud Functions.
  Future<void> deleteReply(String discussionId, String replyId);

  /// Toggles like on a reply via Cloud Functions and returns the new liked state.
  Future<bool> toggleLikeReply(String discussionId, String replyId);

  /// Checks whether the authenticated user has liked a reply.
  Future<bool> hasUserLikedReply(String discussionId, String replyId);
}

/// Cloud Firestore & Cloud Functions implementation of [CommunityRemoteDataSource].
/// Enforces authentication, trusted backend execution for counter/membership mutations,
/// and robust client-side error handling.
class CommunityRemoteDataSourceImpl implements CommunityRemoteDataSource {
  static const String communitiesCollection = 'communities';
  static const String discussionsCollection = 'discussions';
  static const String repliesSubcollection = 'replies';
  static const String membersSubcollection = 'members';
  static const String likesSubcollection = 'likes';
  static const String bookmarksSubcollection = 'bookmarks';
  static const String participantsSubcollection = 'participants';

  final FirebaseFirestore _firestore;
  final FirebaseAuth _firebaseAuth;
  final FirebaseFunctions _functions;

  CommunityRemoteDataSourceImpl({
    FirebaseFirestore? firestore,
    FirebaseAuth? firebaseAuth,
    FirebaseFunctions? functions,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance,
        _functions = functions ?? FirebaseFunctions.instance;

  User _requireCurrentUser() {
    final user = _firebaseAuth.currentUser;
    if (user == null) {
      throw const AuthFailure('User is not authenticated. Please log in.');
    }
    return user;
  }

  Future<Map<String, String>> _fetchUserData(String uid) async {
    try {
      final userDoc = await _firestore.collection('users').doc(uid).get();
      if (userDoc.exists && userDoc.data() != null) {
        final data = userDoc.data()!;
        final username = (data['displayName'] as String?)?.trim().isNotEmpty == true
            ? data['displayName'] as String
            : (data['username'] as String?)?.trim().isNotEmpty == true
                ? data['username'] as String
                : 'VIVA User';
        final photoUrl = (data['photoUrl'] as String?)?.trim().isNotEmpty == true
            ? data['photoUrl'] as String
            : (data['avatarUrl'] as String?)?.trim().isNotEmpty == true
                ? data['avatarUrl'] as String
                : '';
        return {'username': username, 'userProfileImage': photoUrl};
      }
    } catch (_) {}
    return {'username': 'VIVA User', 'userProfileImage': ''};
  }

  Future<T> _runOperation<T>(Future<T> Function() operation) async {
    try {
      return await operation();
    } on Failure {
      rethrow;
    } on FirebaseFunctionsException catch (e) {
      if (e.code == 'unauthenticated' || e.code == 'permission-denied') {
        throw AuthFailure(e.message ?? 'Authentication or permission failure.');
      } else {
        throw ServerFailure(e.message ?? 'Cloud function failed.', code: e.code);
      }
    } on FirebaseException catch (e) {
      throw ServerFailure(e.message ?? 'Firebase operation failed.', code: e.code);
    } catch (e) {
      throw ServerFailure('An unexpected error occurred: ${e.toString()}');
    }
  }

  @override
  Future<List<CommunityModel>> getPublicCommunities() async {
    return _runOperation(() async {
      final snapshot = await _firestore
          .collection(communitiesCollection)
          .orderBy('fansCount', descending: true)
          .get();
      return snapshot.docs.map((doc) => CommunityModel.fromFirestore(doc)).toList();
    });
  }

  @override
  Future<CommunityModel?> getCommunityById(String communityId) async {
    return _runOperation(() async {
      final doc = await _firestore.collection(communitiesCollection).doc(communityId).get();
      if (!doc.exists || doc.data() == null) return null;
      return CommunityModel.fromFirestore(doc);
    });
  }

  @override
  Future<bool> hasUserJoinedCommunity(String communityId) async {
    final currentUser = _requireCurrentUser();
    return _runOperation(() async {
      final memberDoc = await _firestore
          .collection(communitiesCollection)
          .doc(communityId)
          .collection(membersSubcollection)
          .doc(currentUser.uid)
          .get();
      return memberDoc.exists;
    });
  }

  @override
  Future<void> joinCommunity(String communityId) async {
    _requireCurrentUser();
    return _runOperation(() async {
      await _functions.httpsCallable('joinCommunity').call({'communityId': communityId});
    });
  }

  @override
  Future<void> leaveCommunity(String communityId) async {
    _requireCurrentUser();
    return _runOperation(() async {
      await _functions.httpsCallable('leaveCommunity').call({'communityId': communityId});
    });
  }

  @override
  Future<List<Map<String, dynamic>>> getCommunityMembers(String communityId) async {
    return _runOperation(() async {
      final snapshot = await _firestore
          .collection(communitiesCollection)
          .doc(communityId)
          .collection(membersSubcollection)
          .get();
      return snapshot.docs.map((doc) => {'id': doc.id, ...doc.data()}).toList();
    });
  }

  @override
  Future<List<DiscussionModel>> getPublishedDiscussions({
    String? communityId,
    String? category,
  }) async {
    return _runOperation(() async {
      Query<Map<String, dynamic>> query = _firestore
          .collection(discussionsCollection)
          .where('isDraft', isEqualTo: false);

      if (communityId != null && communityId.isNotEmpty) {
        query = query.where('communityId', isEqualTo: communityId);
      }
      if (category != null && category.isNotEmpty && category != 'All') {
        query = query.where('category', isEqualTo: category);
      }

      query = query.orderBy('createdAt', descending: true);

      final snapshot = await query.get();
      final discussions = <DiscussionModel>[];

      for (final doc in snapshot.docs) {
        final discussion = DiscussionModel.fromFirestore(doc);
        discussion.isLiked = await hasUserLikedDiscussion(discussion.discussionId);
        discussion.isBookmarked = await hasUserBookmarkedDiscussion(discussion.discussionId);
        discussions.add(discussion);
      }

      return discussions;
    });
  }

  @override
  Future<DiscussionModel?> getDiscussionById(String discussionId) async {
    return _runOperation(() async {
      final doc = await _firestore.collection(discussionsCollection).doc(discussionId).get();
      if (!doc.exists || doc.data() == null) return null;
      final discussion = DiscussionModel.fromFirestore(doc);
      discussion.isLiked = await hasUserLikedDiscussion(discussionId);
      discussion.isBookmarked = await hasUserBookmarkedDiscussion(discussionId);
      return discussion;
    });
  }

  @override
  Future<List<DiscussionModel>> getCurrentUserDrafts() async {
    final currentUser = _requireCurrentUser();
    return _runOperation(() async {
      final snapshot = await _firestore
          .collection(discussionsCollection)
          .where('userId', isEqualTo: currentUser.uid)
          .where('isDraft', isEqualTo: true)
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs.map((doc) => DiscussionModel.fromFirestore(doc)).toList();
    });
  }

  @override
  Future<DiscussionModel> publishDiscussion({
    required String title,
    required String openingMessage,
    required String category,
    String? communityId,
    SongAttachmentModel? attachedSong,
  }) async {
    final currentUser = _requireCurrentUser();
    final userInfo = await _fetchUserData(currentUser.uid);
    final docRef = _firestore.collection(discussionsCollection).doc();
    final now = DateTime.now();

    final discussion = DiscussionModel(
      discussionId: docRef.id,
      communityId: communityId,
      userId: currentUser.uid,
      username: userInfo['username'] ?? 'User',
      userProfileImage: userInfo['userProfileImage'] ?? '',
      title: title.trim(),
      openingMessage: openingMessage.trim(),
      category: category,
      attachedSong: attachedSong,
      createdAt: now,
      likesCount: 0,
      repliesCount: 0,
      participantsCount: 1, // Author is initial participant
      isPublic: true,
      isDraft: false,
    );

    return _runOperation(() async {
      await docRef.set(discussion.toFirestore());
      // Record author participation
      await docRef.collection(participantsSubcollection).doc(currentUser.uid).set({
        'userId': currentUser.uid,
        'participatedAt': FieldValue.serverTimestamp(),
      });
      return discussion;
    });
  }

  @override
  Future<DiscussionModel> saveDraft({
    required String title,
    required String openingMessage,
    required String category,
    String? communityId,
    SongAttachmentModel? attachedSong,
  }) async {
    final currentUser = _requireCurrentUser();
    final userInfo = await _fetchUserData(currentUser.uid);
    final docRef = _firestore.collection(discussionsCollection).doc();
    final now = DateTime.now();

    final discussion = DiscussionModel(
      discussionId: docRef.id,
      communityId: communityId,
      userId: currentUser.uid,
      username: userInfo['username'] ?? 'User',
      userProfileImage: userInfo['userProfileImage'] ?? '',
      title: title.trim(),
      openingMessage: openingMessage.trim(),
      category: category,
      attachedSong: attachedSong,
      createdAt: now,
      likesCount: 0,
      repliesCount: 0,
      participantsCount: 0,
      isPublic: false,
      isDraft: true,
    );

    return _runOperation(() async {
      await docRef.set(discussion.toFirestore());
      return discussion;
    });
  }

  @override
  Future<DiscussionModel> updateDiscussion(DiscussionModel discussion) async {
    final currentUser = _requireCurrentUser();
    if (discussion.userId != currentUser.uid) {
      throw const AuthFailure('You can only edit your own discussions.');
    }

    final docRef = _firestore.collection(discussionsCollection).doc(discussion.discussionId);
    return _runOperation(() async {
      await docRef.update(discussion.toFirestore());
      return discussion;
    });
  }

  @override
  Future<void> deleteDiscussion(String discussionId) async {
    _requireCurrentUser();
    return _runOperation(() async {
      await _functions.httpsCallable('deleteDiscussion').call({'discussionId': discussionId});
    });
  }

  @override
  Future<bool> toggleLikeDiscussion(String discussionId) async {
    _requireCurrentUser();
    return _runOperation(() async {
      final currentlyLiked = await hasUserLikedDiscussion(discussionId);
      final newLike = !currentlyLiked;
      final result = await _functions.httpsCallable('toggleDiscussionLike').call({
        'discussionId': discussionId,
        'like': newLike,
      });
      final data = result.data;
      if (data is Map && data['isLiked'] != null) {
        return data['isLiked'] as bool;
      }
      return newLike;
    });
  }

  @override
  Future<bool> hasUserLikedDiscussion(String discussionId) async {
    final currentUser = _firebaseAuth.currentUser;
    if (currentUser == null) return false;
    return _runOperation(() async {
      final doc = await _firestore
          .collection(discussionsCollection)
          .doc(discussionId)
          .collection(likesSubcollection)
          .doc(currentUser.uid)
          .get();
      return doc.exists;
    });
  }

  @override
  Future<bool> toggleBookmarkDiscussion(String discussionId) async {
    final currentUser = _requireCurrentUser();
    final bookmarkRef = _firestore
        .collection(discussionsCollection)
        .doc(discussionId)
        .collection(bookmarksSubcollection)
        .doc(currentUser.uid);

    return _runOperation(() async {
      final doc = await bookmarkRef.get();
      if (doc.exists) {
        await bookmarkRef.delete();
        return false;
      } else {
        await bookmarkRef.set({
          'userId': currentUser.uid,
          'bookmarkedAt': FieldValue.serverTimestamp(),
        });
        return true;
      }
    });
  }

  @override
  Future<bool> hasUserBookmarkedDiscussion(String discussionId) async {
    final currentUser = _firebaseAuth.currentUser;
    if (currentUser == null) return false;
    return _runOperation(() async {
      final doc = await _firestore
          .collection(discussionsCollection)
          .doc(discussionId)
          .collection(bookmarksSubcollection)
          .doc(currentUser.uid)
          .get();
      return doc.exists;
    });
  }

  @override
  Future<List<ReplyModel>> getRepliesForDiscussion(String discussionId) async {
    return _runOperation(() async {
      final snapshot = await _firestore
          .collection(discussionsCollection)
          .doc(discussionId)
          .collection(repliesSubcollection)
          .orderBy('createdAt', descending: false)
          .get();

      final replies = <ReplyModel>[];
      for (final doc in snapshot.docs) {
        final reply = ReplyModel.fromFirestore(doc);
        reply.isLiked = await hasUserLikedReply(discussionId, reply.replyId);
        replies.add(reply);
      }
      return replies;
    });
  }

  @override
  Future<ReplyModel> addReply({
    required String discussionId,
    required String content,
    String? parentReplyId,
    String? replyId,
  }) async {
    final currentUser = _requireCurrentUser();
    final finalReplyId = (replyId != null && replyId.trim().isNotEmpty)
        ? replyId
        : 'reply_${DateTime.now().millisecondsSinceEpoch}_${currentUser.uid}';

    return _runOperation(() async {
      final result = await _functions.httpsCallable('addReply').call({
        'discussionId': discussionId,
        'replyId': finalReplyId,
        'content': content,
        'parentReplyId': parentReplyId,
      });

      final data = result.data;
      if (data is Map && data['reply'] != null) {
        final replyMap = Map<String, dynamic>.from(data['reply'] as Map);
        return ReplyModel.fromJson(replyMap);
      }
      throw const ServerFailure('Invalid response structure from addReply Cloud Function.');
    });
  }

  @override
  Future<void> deleteReply(String discussionId, String replyId) async {
    _requireCurrentUser();
    return _runOperation(() async {
      await _functions.httpsCallable('deleteReply').call({
        'discussionId': discussionId,
        'replyId': replyId,
      });
    });
  }

  @override
  Future<bool> toggleLikeReply(String discussionId, String replyId) async {
    _requireCurrentUser();
    return _runOperation(() async {
      final currentlyLiked = await hasUserLikedReply(discussionId, replyId);
      final newLike = !currentlyLiked;
      final result = await _functions.httpsCallable('toggleReplyLike').call({
        'discussionId': discussionId,
        'replyId': replyId,
        'like': newLike,
      });
      final data = result.data;
      if (data is Map && data['isLiked'] != null) {
        return data['isLiked'] as bool;
      }
      return newLike;
    });
  }

  @override
  Future<bool> hasUserLikedReply(String discussionId, String replyId) async {
    final currentUser = _firebaseAuth.currentUser;
    if (currentUser == null) return false;
    return _runOperation(() async {
      final doc = await _firestore
          .collection(discussionsCollection)
          .doc(discussionId)
          .collection(repliesSubcollection)
          .doc(replyId)
          .collection(likesSubcollection)
          .doc(currentUser.uid)
          .get();
      return doc.exists;
    });
  }
}
