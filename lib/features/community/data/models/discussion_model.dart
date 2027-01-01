import 'package:cloud_firestore/cloud_firestore.dart';
import 'song_attachment_model.dart';
import 'reply_model.dart';

class DiscussionModel {
  final String discussionId;
  final String? communityId;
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
    this.communityId,
    required this.userId,
    required this.username,
    required this.userProfileImage,
    this.timeAgo = 'Just now',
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

  Map<String, dynamic> toMap() => {
        'discussionId': discussionId,
        'communityId': communityId,
        'userId': userId,
        'username': username,
        'userProfileImage': userProfileImage,
        'title': title,
        'openingMessage': openingMessage,
        'category': category,
        'attachedSong': attachedSong?.toJson(),
        'createdAt': Timestamp.fromDate(createdAt),
        'likesCount': likesCount,
        'repliesCount': repliesCount,
        'participantsCount': participantsCount,
        'isPublic': isPublic,
        'isDraft': isDraft,
        'replies': replies.map((e) => e.toMap()).toList(),
      };

  Map<String, dynamic> toJson() => {
        'discussionId': discussionId,
        'communityId': communityId,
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

  Map<String, dynamic> toFirestore() => toMap();

  factory DiscussionModel.fromJson(Map<String, dynamic> json) => DiscussionModel(
        discussionId: json['discussionId'] ?? '',
        communityId: json['communityId'],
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
        createdAt: _parseDateTime(json['createdAt']) ?? DateTime.now(),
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

  factory DiscussionModel.fromMap(Map<String, dynamic> map, {String? documentId}) =>
      DiscussionModel(
        discussionId: documentId ?? map['discussionId'] ?? '',
        communityId: map['communityId'],
        userId: map['userId'] ?? '',
        username: map['username'] ?? '',
        userProfileImage: map['userProfileImage'] ?? '',
        timeAgo: map['timeAgo'] ?? 'Just now',
        title: map['title'] ?? '',
        openingMessage: map['openingMessage'] ?? '',
        category: map['category'] ?? 'Song recs',
        attachedSong: map['attachedSong'] != null
            ? SongAttachmentModel.fromJson(map['attachedSong'])
            : null,
        createdAt: _parseDateTime(map['createdAt']) ?? DateTime.now(),
        likesCount: map['likesCount'] ?? 0,
        repliesCount: map['repliesCount'] ?? 0,
        participantsCount: map['participantsCount'] ?? 1,
        isPublic: map['isPublic'] ?? true,
        isDraft: map['isDraft'] ?? false,
        isBookmarked: map['isBookmarked'] ?? false,
        isLiked: map['isLiked'] ?? false,
        isTrending: map['isTrending'] ?? false,
        replies: (map['replies'] as List<dynamic>?)
                ?.map((e) => ReplyModel.fromMap(e))
                .toList() ??
            [],
      );

  factory DiscussionModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();
    if (!doc.exists || data == null) {
      throw FormatException('Discussion document "${doc.id}" does not exist or has no data.');
    }
    return DiscussionModel.fromMap(data, documentId: doc.id);
  }

  static DateTime? _parseDateTime(dynamic value) {
    if (value == null) return null;
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value);
    return null;
  }
}
