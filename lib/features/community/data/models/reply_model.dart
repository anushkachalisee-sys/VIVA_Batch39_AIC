import 'package:cloud_firestore/cloud_firestore.dart';

class ReplyModel {
  final String replyId;
  final String discussionId;
  final String userId;
  final String username;
  final String userProfileImage;
  final String timeAgo;
  final String content;
  final String? parentReplyId;
  final DateTime createdAt;
  int likesCount;
  bool isLiked;
  final List<ReplyModel> nestedReplies;

  ReplyModel({
    required this.replyId,
    required this.discussionId,
    required this.userId,
    required this.username,
    required this.userProfileImage,
    this.timeAgo = 'Just now',
    required this.content,
    this.parentReplyId,
    DateTime? createdAt,
    this.likesCount = 0,
    this.isLiked = false,
    List<ReplyModel>? nestedReplies,
  })  : createdAt = createdAt ?? DateTime.now(),
        nestedReplies = nestedReplies ?? [];

  Map<String, dynamic> toMap() => {
        'replyId': replyId,
        'discussionId': discussionId,
        'userId': userId,
        'username': username,
        'userProfileImage': userProfileImage,
        'content': content,
        'parentReplyId': parentReplyId,
        'createdAt': Timestamp.fromDate(createdAt),
        'likesCount': likesCount,
        'nestedReplies': nestedReplies.map((e) => e.toMap()).toList(),
      };

  Map<String, dynamic> toJson() => {
        'replyId': replyId,
        'discussionId': discussionId,
        'userId': userId,
        'username': username,
        'userProfileImage': userProfileImage,
        'timeAgo': timeAgo,
        'content': content,
        'parentReplyId': parentReplyId,
        'createdAt': createdAt.toIso8601String(),
        'likesCount': likesCount,
        'isLiked': isLiked,
        'nestedReplies': nestedReplies.map((e) => e.toJson()).toList(),
      };

  Map<String, dynamic> toFirestore() => toMap();

  factory ReplyModel.fromJson(Map<String, dynamic> json) => ReplyModel(
        replyId: json['replyId'] ?? '',
        discussionId: json['discussionId'] ?? '',
        userId: json['userId'] ?? '',
        username: json['username'] ?? '',
        userProfileImage: json['userProfileImage'] ?? '',
        timeAgo: json['timeAgo'] ?? 'Just now',
        content: json['content'] ?? '',
        parentReplyId: json['parentReplyId'],
        createdAt: _parseDateTime(json['createdAt']) ?? DateTime.now(),
        likesCount: json['likesCount'] ?? 0,
        isLiked: json['isLiked'] ?? false,
        nestedReplies: (json['nestedReplies'] as List<dynamic>?)
                ?.map((e) => ReplyModel.fromJson(e))
                .toList() ??
            [],
      );

  factory ReplyModel.fromMap(Map<String, dynamic> map, {String? documentId}) => ReplyModel(
        replyId: documentId ?? map['replyId'] ?? '',
        discussionId: map['discussionId'] ?? '',
        userId: map['userId'] ?? '',
        username: map['username'] ?? '',
        userProfileImage: map['userProfileImage'] ?? '',
        timeAgo: map['timeAgo'] ?? 'Just now',
        content: map['content'] ?? '',
        parentReplyId: map['parentReplyId'],
        createdAt: _parseDateTime(map['createdAt']) ?? DateTime.now(),
        likesCount: map['likesCount'] ?? 0,
        isLiked: map['isLiked'] ?? false,
        nestedReplies: (map['nestedReplies'] as List<dynamic>?)
                ?.map((e) => ReplyModel.fromMap(e))
                .toList() ??
            [],
      );

  factory ReplyModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();
    if (!doc.exists || data == null) {
      throw FormatException('Reply document "${doc.id}" does not exist or has no data.');
    }
    return ReplyModel.fromMap(data, documentId: doc.id);
  }

  static DateTime? _parseDateTime(dynamic value) {
    if (value == null) return null;
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value);
    return null;
  }
}
