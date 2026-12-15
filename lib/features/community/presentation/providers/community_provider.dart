import 'package:flutter/foundation.dart';
import 'package:viva/features/community/data/models/discussion_model.dart';
import 'package:viva/features/community/data/models/reply_model.dart';
import 'package:viva/features/community/data/models/song_attachment_model.dart';
import 'package:viva/core/constants/app_assets.dart';

class CommunityProvider extends ChangeNotifier {
  int _selectedTab = 0; // 0: For You, 1: Discussions, 2: Music Matches
  String _searchQuery = '';
  String _selectedCategory = 'All'; // 'All', 'Song recs', 'Artists', 'Live music'
  String _sortBy = 'Latest'; // 'Latest', 'Top'

  final List<DiscussionModel> _discussions = [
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
  }

  void setSortBy(String sortBy) {
    _sortBy = sortBy;
    notifyListeners();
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
    final disc = _discussions.firstWhere((d) => d.discussionId == discussionId);
    disc.isLiked = !disc.isLiked;
    disc.likesCount += disc.isLiked ? 1 : -1;
    notifyListeners();
  }

  void toggleBookmarkDiscussion(String discussionId) {
    final disc = _discussions.firstWhere((d) => d.discussionId == discussionId);
    disc.isBookmarked = !disc.isBookmarked;
    notifyListeners();
  }

  void addReply(String discussionId, String content, {String? parentReplyId}) {
    final disc = _discussions.firstWhere((d) => d.discussionId == discussionId);
    final newReply = ReplyModel(
      replyId: 'reply_${DateTime.now().millisecondsSinceEpoch}',
      discussionId: discussionId,
      userId: 'user_anushka',
      username: 'Anushka',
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
  }

  void toggleLikeReply(String discussionId, String replyId, {String? parentReplyId}) {
    final disc = _discussions.firstWhere((d) => d.discussionId == discussionId);
    if (parentReplyId != null) {
      final parent = disc.replies.firstWhere((r) => r.replyId == parentReplyId);
      final child = parent.nestedReplies.firstWhere((r) => r.replyId == replyId);
      child.isLiked = !child.isLiked;
      child.likesCount += child.isLiked ? 1 : -1;
    } else {
      final reply = disc.replies.firstWhere((r) => r.replyId == replyId);
      reply.isLiked = !reply.isLiked;
      reply.likesCount += reply.isLiked ? 1 : -1;
    }
    notifyListeners();
  }

  void publishDiscussion({
    required String title,
    required String openingMessage,
    required String category,
    SongAttachmentModel? attachedSong,
  }) {
    final newDisc = DiscussionModel(
      discussionId: 'disc_${DateTime.now().millisecondsSinceEpoch}',
      userId: 'user_anushka',
      username: 'Anushka',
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
  }

  void saveDraft({
    required String title,
    required String openingMessage,
    required String category,
    SongAttachmentModel? attachedSong,
  }) {
    final draftDisc = DiscussionModel(
      discussionId: 'draft_${DateTime.now().millisecondsSinceEpoch}',
      userId: 'user_anushka',
      username: 'Anushka',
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
  }
}
