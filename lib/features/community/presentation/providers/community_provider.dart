// ignore_for_file: prefer_initializing_formals

import 'package:flutter/foundation.dart';
import '../../../../core/constants/app_assets.dart';
import '../../data/models/community_model.dart';
import '../../data/models/discussion_model.dart';
import '../../data/models/reply_model.dart';
import '../../data/models/song_attachment_model.dart';
import '../../domain/repositories/community_repository.dart';

/// Presentation state management for US13 (Public Fan Communities).
/// Extends [ChangeNotifier] and integrates with [CommunityRepository] while
/// preserving synchronous UI method expectations through optimistic updates
/// and handling security-restricted backend counter operations.
class CommunityProvider extends ChangeNotifier {
  final CommunityRepository? _repository;

  CommunityProvider({CommunityRepository? repository}) : _repository = repository {
    if (_repository != null) {
      fetchDiscussions();
      fetchCommunities();
    }
  }

  CommunityRepository? get _effectiveRepository => _repository;

  int _selectedTab = 0; // 0: For You, 1: Discussions, 2: Music Matches
  String _searchQuery = '';
  String _selectedCategory = 'All'; // 'All', 'Song recs', 'Artists', 'Live music'
  String _sortBy = 'Latest'; // 'Latest', 'Top'

  bool _isLoading = false;
  bool _isSaving = false;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  String? get errorMessage => _errorMessage;

  List<CommunityModel> _communities = [];
  List<CommunityModel> get communities => _communities;

  List<DiscussionModel> _discussions = [
    DiscussionModel(
      discussionId: 'disc_1',
      userId: 'user_maya',
      username: 'Maya S.',
      userProfileImage: AppAssets.lanaDelRey,
      timeAgo: '2 hr ago',
      title: 'Songs that feel like midnight',
      openingMessage: "What's the one song you only reach for after dark? I'll start with Midnight Dreams by Luna Rae.",
      category: 'Song recs',
      attachedSong: const SongAttachmentModel(
        title: 'Midnight Dreams',
        artist: 'Luna Rae',
        albumArt: AppAssets.lanaDelRey,
        duration: '3:45',
      ),
      createdAt: DateTime.now().subtract(const Duration(hours: 2)),
      likesCount: 248,
      repliesCount: 4,
      participantsCount: 1200,
      isPublic: true,
      isTrending: true,
      isLiked: false,
      isBookmarked: false,
      replies: [
        ReplyModel(
          replyId: 'reply_1',
          discussionId: 'disc_1',
          userId: 'user_kabir',
          username: 'Kabir N.',
          userProfileImage: AppAssets.theWeekend,
          timeAgo: '48 min ago',
          content: 'Space Song by Beach House. It makes the last bus home feel like a movie.',
          likesCount: 38,
          isLiked: false,
          nestedReplies: [
            ReplyModel(
              replyId: 'reply_1_1',
              discussionId: 'disc_1',
              userId: 'user_rhea',
              username: 'Rhea D.',
              userProfileImage: AppAssets.sza,
              timeAgo: '31 min ago',
              content: 'That outro at 2 a.m. hits different.',
              parentReplyId: 'reply_1',
              likesCount: 12,
              isLiked: false,
            ),
          ],
        ),
        ReplyModel(
          replyId: 'reply_2',
          discussionId: 'disc_1',
          userId: 'user_rhea',
          username: 'Rhea D.',
          userProfileImage: AppAssets.sza,
          timeAgo: '1 hr ago',
          content: 'Night Shift by Lucy Dacus. That slow build is unreal.',
          likesCount: 26,
          isLiked: false,
        ),
        ReplyModel(
          replyId: 'reply_3',
          discussionId: 'disc_1',
          userId: 'user_luna',
          username: 'Luna Rae',
          userProfileImage: AppAssets.arianaGrande,
          timeAgo: '26 min ago',
          content: "I wrote Midnight Dreams after a quiet drive home. I'm glad it found its way here.",
          likesCount: 19,
          isLiked: false,
        ),
      ],
    ),
    DiscussionModel(
      discussionId: 'disc_2',
      userId: 'user_rhea',
      username: 'Rhea D.',
      userProfileImage: AppAssets.sza,
      timeAgo: '24 min ago',
      title: 'Your forever favourite artist?',
      openingMessage: "Who's the artist you always come back to no matter what mood you're in?",
      category: 'Artists',
      createdAt: DateTime.now().subtract(const Duration(minutes: 24)),
      likesCount: 93,
      repliesCount: 38,
      participantsCount: 450,
      isPublic: true,
      isTrending: false,
      isLiked: false,
      isBookmarked: false,
    ),
    DiscussionModel(
      discussionId: 'disc_3',
      userId: 'user_kabir',
      username: 'Kabir N.',
      userProfileImage: AppAssets.theWeekend,
      timeAgo: '1 hr ago',
      title: 'Underrated songs everyone should know',
      openingMessage: "Drop a hidden gem that deserves more ears. Let's build the ultimate underground playlist.",
      category: 'Song recs',
      createdAt: DateTime.now().subtract(const Duration(hours: 1)),
      likesCount: 76,
      repliesCount: 24,
      participantsCount: 320,
      isPublic: true,
      isTrending: false,
      isLiked: false,
      isBookmarked: false,
    ),
    DiscussionModel(
      discussionId: 'disc_4',
      userId: 'user_maya',
      username: 'Maya S.',
      userProfileImage: AppAssets.lanaDelRey,
      timeAgo: '2 hr ago',
      title: "Who's going to Live in Kathmandu?",
      openingMessage: "Let's meet up before the show at Purple Haze. Who else is grabbing tickets?",
      category: 'Live music',
      createdAt: DateTime.now().subtract(const Duration(hours: 2)),
      likesCount: 42,
      repliesCount: 16,
      participantsCount: 180,
      isPublic: true,
      isTrending: false,
      isLiked: false,
      isBookmarked: false,
    ),
  ];

  final List<DiscussionModel> _drafts = [];

  int get selectedTab => _selectedTab;
  String get searchQuery => _searchQuery;
  String get selectedCategory => _selectedCategory;
  String get sortBy => _sortBy;
  List<DiscussionModel> get discussions => _discussions;
  List<DiscussionModel> get drafts => _drafts;

  void setSelectedTab(int tab) {
    _selectedTab = tab;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setSelectedCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
    fetchDiscussions(category: category);
  }

  void setSortBy(String sortBy) {
    _sortBy = sortBy;
    notifyListeners();
  }

  /// Fetches published discussions from the repository if available.
  Future<void> fetchDiscussions({String? communityId, String? category}) async {
    final repo = _effectiveRepository;
    if (repo == null) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final fetched = await repo.getPublishedDiscussions(
        communityId: communityId,
        category: category ?? (_selectedCategory != 'All' ? _selectedCategory : null),
      );
      if (fetched.isNotEmpty) {
        _discussions = fetched;
      }
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Fetches public communities from the repository if available.
  Future<void> fetchCommunities() async {
    final repo = _effectiveRepository;
    if (repo == null) return;

    try {
      _communities = await repo.getPublicCommunities();
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  /// Fetches an individual discussion by ID.
  Future<DiscussionModel?> getDiscussionById(String discussionId) async {
    final repo = _effectiveRepository;
    if (repo == null) {
      try {
        return _discussions.firstWhere((d) => d.discussionId == discussionId);
      } catch (_) {
        return null;
      }
    }
    try {
      return await repo.getDiscussionById(discussionId);
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return null;
    }
  }

  /// Updates an existing discussion.
  Future<bool> updateDiscussion(DiscussionModel discussion) async {
    final repo = _effectiveRepository;
    if (repo == null) return false;

    _isSaving = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final updated = await repo.updateDiscussion(discussion);
      final index = _discussions.indexWhere((d) => d.discussionId == discussion.discussionId);
      if (index != -1) {
        _discussions[index] = updated;
      }
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  /// Deletes an existing discussion.
  Future<bool> deleteDiscussion(String discussionId) async {
    final repo = _effectiveRepository;
    if (repo == null) {
      _discussions.removeWhere((d) => d.discussionId == discussionId);
      notifyListeners();
      return true;
    }

    _isSaving = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await repo.deleteDiscussion(discussionId);
      _discussions.removeWhere((d) => d.discussionId == discussionId);
      _drafts.removeWhere((d) => d.discussionId == discussionId);
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  /// Fetches replies for a discussion.
  Future<List<ReplyModel>> getRepliesForDiscussion(String discussionId) async {
    final repo = _effectiveRepository;
    if (repo == null) {
      try {
        final disc = _discussions.firstWhere((d) => d.discussionId == discussionId);
        return disc.replies;
      } catch (_) {
        return [];
      }
    }
    try {
      return await repo.getRepliesForDiscussion(discussionId);
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return [];
    }
  }

  /// Deletes a reply from a discussion.
  Future<bool> deleteReply(String discussionId, String replyId) async {
    final repo = _effectiveRepository;
    if (repo == null) return false;

    _errorMessage = null;
    try {
      await repo.deleteReply(discussionId, replyId);
      final disc = _discussions.firstWhere((d) => d.discussionId == discussionId, orElse: () => _discussions.first);
      disc.replies.removeWhere((r) => r.replyId == replyId);
      disc.repliesCount = disc.repliesCount > 0 ? disc.repliesCount - 1 : 0;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Community membership methods.
  Future<bool> hasUserJoinedCommunity(String communityId) async {
    final repo = _effectiveRepository;
    if (repo == null) return false;
    try {
      return await repo.hasUserJoinedCommunity(communityId);
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<void> joinCommunity(String communityId) async {
    final repo = _effectiveRepository;
    if (repo == null) return;
    _errorMessage = null;
    try {
      await repo.joinCommunity(communityId);
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Community updates require backend service: ${e.toString()}';
      notifyListeners();
    }
  }

  Future<void> leaveCommunity(String communityId) async {
    final repo = _effectiveRepository;
    if (repo == null) return;
    _errorMessage = null;
    try {
      await repo.leaveCommunity(communityId);
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Community updates require backend service: ${e.toString()}';
      notifyListeners();
    }
  }

  Future<List<Map<String, dynamic>>> getCommunityMembers(String communityId) async {
    final repo = _effectiveRepository;
    if (repo == null) return [];
    try {
      return await repo.getCommunityMembers(communityId);
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return [];
    }
  }

  Future<CommunityModel?> getCommunityById(String communityId) async {
    final repo = _effectiveRepository;
    if (repo == null) return null;
    try {
      return await repo.getCommunityById(communityId);
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return null;
    }
  }

  List<DiscussionModel> get filteredDiscussions {
    var list = _discussions.where((d) => !d.isDraft).toList();

    if (_selectedCategory != 'All') {
      list = list.where((d) => d.category.toLowerCase() == _selectedCategory.toLowerCase()).toList();
    }

    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      list = list.where((d) =>
          d.title.toLowerCase().contains(q) ||
          d.openingMessage.toLowerCase().contains(q) ||
          d.username.toLowerCase().contains(q) ||
          d.category.toLowerCase().contains(q)).toList();
    }

    if (_sortBy == 'Top') {
      list.sort((a, b) => b.likesCount.compareTo(a.likesCount));
    } else {
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    }

    return list;
  }

  void toggleLikeDiscussion(String discussionId) {
    DiscussionModel? disc;
    try {
      disc = _discussions.firstWhere((d) => d.discussionId == discussionId);
    } catch (_) {
      try {
        disc = _drafts.firstWhere((d) => d.discussionId == discussionId);
      } catch (_) {}
    }

    if (disc == null) return;

    disc.isLiked = !disc.isLiked;
    disc.likesCount += disc.isLiked ? 1 : -1;
    notifyListeners();

    final repo = _effectiveRepository;
    if (repo != null) {
      repo.toggleLikeDiscussion(discussionId).catchError((e) {
        // Rollback optimistic update on security/permission error
        disc!.isLiked = !disc.isLiked;
        disc.likesCount += disc.isLiked ? 1 : -1;
        _errorMessage = 'Like operation restricted by security rules (backend required): ${e.toString()}';
        notifyListeners();
        return false;
      });
    }
  }

  void toggleBookmarkDiscussion(String discussionId) {
    DiscussionModel? disc;
    try {
      disc = _discussions.firstWhere((d) => d.discussionId == discussionId);
    } catch (_) {
      try {
        disc = _drafts.firstWhere((d) => d.discussionId == discussionId);
      } catch (_) {}
    }

    if (disc == null) return;

    disc.isBookmarked = !disc.isBookmarked;
    notifyListeners();

    final repo = _effectiveRepository;
    if (repo != null) {
      repo.toggleBookmarkDiscussion(discussionId).catchError((e) {
        disc!.isBookmarked = !disc.isBookmarked;
        _errorMessage = 'Bookmark operation failed: ${e.toString()}';
        notifyListeners();
        return false;
      });
    }
  }

  void addReply(String discussionId, String content, {String? parentReplyId, String? replyId}) {
    DiscussionModel? disc;
    try {
      disc = _discussions.firstWhere((d) => d.discussionId == discussionId);
    } catch (_) {}

    if (disc == null) return;

    final finalReplyId = replyId ?? 'reply_${DateTime.now().millisecondsSinceEpoch}';
    final newReply = ReplyModel(
      replyId: finalReplyId,
      discussionId: discussionId,
      userId: 'user_current',
      username: 'You',
      userProfileImage: AppAssets.lanaDelRey,
      timeAgo: 'Just now',
      content: content,
      parentReplyId: parentReplyId,
      likesCount: 0,
      isLiked: false,
    );

    if (parentReplyId != null) {
      for (var reply in disc.replies) {
        if (reply.replyId == parentReplyId) {
          reply.nestedReplies.add(newReply);
          break;
        }
      }
    } else {
      disc.replies.add(newReply);
    }
    disc.repliesCount += 1;
    notifyListeners();

    final repo = _effectiveRepository;
    if (repo != null) {
      repo.addReply(
        discussionId: discussionId,
        content: content,
        parentReplyId: parentReplyId,
        replyId: finalReplyId,
      ).then((savedReply) {
        // successfully added
      }).catchError((e) {
        // Rollback optimistic reply add on error
        if (parentReplyId != null) {
          for (var reply in disc!.replies) {
            if (reply.replyId == parentReplyId) {
              reply.nestedReplies.removeWhere((r) => r.replyId == finalReplyId);
              break;
            }
          }
        } else {
          disc!.replies.removeWhere((r) => r.replyId == finalReplyId);
        }
        disc.repliesCount = disc.repliesCount > 0 ? disc.repliesCount - 1 : 0;
        _errorMessage = 'Failed to add reply: ${e.toString()}';
        notifyListeners();
      });
    }
  }

  void toggleLikeReply(String discussionId, String replyId, {String? parentReplyId}) {
    DiscussionModel? disc;
    try {
      disc = _discussions.firstWhere((d) => d.discussionId == discussionId);
    } catch (_) {}

    if (disc == null) return;

    ReplyModel? targetReply;
    if (parentReplyId != null) {
      try {
        final parent = disc.replies.firstWhere((r) => r.replyId == parentReplyId);
        targetReply = parent.nestedReplies.firstWhere((r) => r.replyId == replyId);
      } catch (_) {}
    } else {
      try {
        targetReply = disc.replies.firstWhere((r) => r.replyId == replyId);
      } catch (_) {}
    }

    if (targetReply == null) return;

    targetReply.isLiked = !targetReply.isLiked;
    targetReply.likesCount += targetReply.isLiked ? 1 : -1;
    notifyListeners();

    final repo = _effectiveRepository;
    if (repo != null) {
      repo.toggleLikeReply(discussionId, replyId).catchError((e) {
        targetReply!.isLiked = !targetReply.isLiked;
        targetReply.likesCount += targetReply.isLiked ? 1 : -1;
        _errorMessage = 'Reply like restricted by security rules: ${e.toString()}';
        notifyListeners();
        return false;
      });
    }
  }

  void publishDiscussion({
    required String title,
    required String openingMessage,
    required String category,
    String? communityId,
    SongAttachmentModel? attachedSong,
  }) {
    final tempId = 'disc_${DateTime.now().millisecondsSinceEpoch}';
    final newDisc = DiscussionModel(
      discussionId: tempId,
      communityId: communityId,
      userId: 'user_current',
      username: 'You',
      userProfileImage: AppAssets.lanaDelRey,
      timeAgo: 'Just now',
      title: title,
      openingMessage: openingMessage,
      category: category,
      attachedSong: attachedSong,
      createdAt: DateTime.now(),
      likesCount: 1,
      repliesCount: 0,
      participantsCount: 1,
      isPublic: true,
      isDraft: false,
      isLiked: true,
    );
    _discussions.insert(0, newDisc);
    notifyListeners();

    final repo = _effectiveRepository;
    if (repo != null) {
      _isSaving = true;
      _errorMessage = null;
      notifyListeners();
      repo.publishDiscussion(
        title: title,
        openingMessage: openingMessage,
        category: category,
        communityId: communityId,
        attachedSong: attachedSong,
      ).then((saved) {
        // successfully published
      }).catchError((e) {
        _discussions.removeWhere((d) => d.discussionId == tempId);
        _errorMessage = 'Failed to publish discussion: ${e.toString()}';
        notifyListeners();
      }).whenComplete(() {
        _isSaving = false;
        notifyListeners();
      });
    }
  }

  void saveDraft({
    required String title,
    required String openingMessage,
    required String category,
    String? communityId,
    SongAttachmentModel? attachedSong,
  }) {
    final tempId = 'draft_${DateTime.now().millisecondsSinceEpoch}';
    final draftDisc = DiscussionModel(
      discussionId: tempId,
      communityId: communityId,
      userId: 'user_current',
      username: 'You',
      userProfileImage: AppAssets.lanaDelRey,
      timeAgo: 'Draft',
      title: title,
      openingMessage: openingMessage,
      category: category,
      attachedSong: attachedSong,
      createdAt: DateTime.now(),
      isDraft: true,
    );
    _drafts.add(draftDisc);
    notifyListeners();

    final repo = _effectiveRepository;
    if (repo != null) {
      _isSaving = true;
      _errorMessage = null;
      notifyListeners();
      repo.saveDraft(
        title: title,
        openingMessage: openingMessage,
        category: category,
        communityId: communityId,
        attachedSong: attachedSong,
      ).then((saved) {}).catchError((e) {
        _drafts.removeWhere((d) => d.discussionId == tempId);
        _errorMessage = 'Failed to save draft: ${e.toString()}';
        notifyListeners();
      }).whenComplete(() {
        _isSaving = false;
        notifyListeners();
      });
    }
  }
}
