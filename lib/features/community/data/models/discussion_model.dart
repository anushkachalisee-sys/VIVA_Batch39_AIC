import 'song_attachment_model.dart';
import 'reply_model.dart';

class DiscussionModel {
  final String discussionId;
  final String userId;
  final String username;
  final String userProfileImage;
  final String timeAgo;
  final String title;
  final String openingMessage;
  final String category; // 'Song recs', 'Artists', 'Live music', etc.
  final SongAttachmentModel? attachedSong;
  final DateTime createdAt;
  int likesCount;
  int repliesCount;
  int participantsCount;
  bool isPublic;
  bool isDraft;
  bool isBookmarked;
  bool isLiked;
  bool isTrending;
  final List<ReplyModel> replies;

  DiscussionModel({
    required this.discussionId,
    required this.userId,
    required this.username,
    required this.userProfileImage,
    required this.timeAgo,
    required this.title,
    required this.openingMessage,
    required this.category,
    this.attachedSong,
    required this.createdAt,
    this.likesCount = 0,
    this.repliesCount = 0,
    this.participantsCount = 1,
    this.isPublic = true,
    this.isDraft = false,
    this.isBookmarked = false,
    this.isLiked = false,
    this.isTrending = false,
    List<ReplyModel>? replies,
  }) : replies = replies ?? [];

  Map<String, dynamic> toJson() => {
        'discussionId': discussionId,
        'userId': userId,
        'username': username,
        'userProfileImage': userProfileImage,
        'timeAgo': timeAgo,
        'title': title,
        'openingMessage': openingMessage,
        'category': category,
        'attachedSong': attachedSong?.toJson(),
        'createdAt': createdAt.toIso8601String(),
        'likesCount': likesCount,
        'repliesCount': repliesCount,
        'participantsCount': participantsCount,
        'isPublic': isPublic,
        'isDraft': isDraft,
        'isBookmarked': isBookmarked,
        'isLiked': isLiked,
        'isTrending': isTrending,
        'replies': replies.map((e) => e.toJson()).toList(),
      };

  factory DiscussionModel.fromJson(Map<String, dynamic> json) => DiscussionModel(
        discussionId: json['discussionId'] ?? '',
        userId: json['userId'] ?? '',
        username: json['username'] ?? '',
        userProfileImage: json['userProfileImage'] ?? '',
        timeAgo: json['timeAgo'] ?? 'Just now',
        title: json['title'] ?? '',
        openingMessage: json['openingMessage'] ?? '',
        category: json['category'] ?? 'Song recs',
        attachedSong: json['attachedSong'] != null
            ? SongAttachmentModel.fromJson(json['attachedSong'])
            : null,
        createdAt: json['createdAt'] != null
            ? DateTime.parse(json['createdAt'])
            : DateTime.now(),
        likesCount: json['likesCount'] ?? 0,
        repliesCount: json['repliesCount'] ?? 0,
        participantsCount: json['participantsCount'] ?? 1,
        isPublic: json['isPublic'] ?? true,
        isDraft: json['isDraft'] ?? false,
        isBookmarked: json['isBookmarked'] ?? false,
        isLiked: json['isLiked'] ?? false,
        isTrending: json['isTrending'] ?? false,
        replies: (json['replies'] as List<dynamic>?)
                ?.map((e) => ReplyModel.fromJson(e))
                .toList() ??
            [],
      );
}
