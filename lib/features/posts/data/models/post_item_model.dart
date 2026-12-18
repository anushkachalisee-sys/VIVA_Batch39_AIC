enum PostMediaType { photo, video }

class PostCommentModel {
  final String id;
  final String username;
  final String avatarUrl;
  final String timeAgo;
  final String text;
  int likesCount;
  bool isLiked;

  PostCommentModel({
    required this.id,
    required this.username,
    required this.avatarUrl,
    required this.timeAgo,
    required this.text,
    required this.likesCount,
    this.isLiked = false,
  });
}

class PostItemModel {
  final String id;
  final String artistName;
  final String artistUsername;
  final String artistAvatar;
  final bool isVerified;
  final String timeAgo;
  final PostMediaType mediaType;
  final List<String> mediaPaths; // image paths or video path
  final String caption;
  final String? altText;
  final String? coverFrame;
  final String visibility; // 'Public', 'Followers', 'Private'
  int likesCount;
  int commentsCount;
  int sharesCount;
  bool isLiked;
  bool isBookmarked;
  final List<PostCommentModel> comments;

  PostItemModel({
    required this.id,
    required this.artistName,
    required this.artistUsername,
    required this.artistAvatar,
    required this.isVerified,
    required this.timeAgo,
    required this.mediaType,
    required this.mediaPaths,
    required this.caption,
    this.altText,
    this.coverFrame,
    this.visibility = 'Public',
    required this.likesCount,
    required this.commentsCount,
    required this.sharesCount,
    this.isLiked = false,
    this.isBookmarked = false,
    required this.comments,
  });
}
