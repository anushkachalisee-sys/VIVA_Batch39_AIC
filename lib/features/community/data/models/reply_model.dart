class ReplyModel {
  final String replyId;
  final String discussionId;
  final String userId;
  final String username;
  final String userProfileImage;
  final String timeAgo;
  final String content;
  final String? parentReplyId;
  int likesCount;
  bool isLiked;
  final List<ReplyModel> nestedReplies;

  ReplyModel({
    required this.replyId,
    required this.discussionId,
    required this.userId,
    required this.username,
    required this.userProfileImage,
    required this.timeAgo,
    required this.content,
    this.parentReplyId,
    this.likesCount = 0,
    this.isLiked = false,
    List<ReplyModel>? nestedReplies,
  }) : nestedReplies = nestedReplies ?? [];

  Map<String, dynamic> toJson() => {
        'replyId': replyId,
        'discussionId': discussionId,
        'userId': userId,
        'username': username,
        'userProfileImage': userProfileImage,
        'timeAgo': timeAgo,
        'content': content,
        'parentReplyId': parentReplyId,
        'likesCount': likesCount,
        'isLiked': isLiked,
        'nestedReplies': nestedReplies.map((e) => e.toJson()).toList(),
      };

  factory ReplyModel.fromJson(Map<String, dynamic> json) => ReplyModel(
        replyId: json['replyId'] ?? '',
        discussionId: json['discussionId'] ?? '',
        userId: json['userId'] ?? '',
        username: json['username'] ?? '',
        userProfileImage: json['userProfileImage'] ?? '',
        timeAgo: json['timeAgo'] ?? 'Just now',
        content: json['content'] ?? '',
        parentReplyId: json['parentReplyId'],
        likesCount: json['likesCount'] ?? 0,
        isLiked: json['isLiked'] ?? false,
        nestedReplies: (json['nestedReplies'] as List<dynamic>?)
                ?.map((e) => ReplyModel.fromJson(e))
                .toList() ??
            [],
      );
}
