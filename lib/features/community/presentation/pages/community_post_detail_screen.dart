import 'package:flutter/material.dart';
import 'package:viva/core/constants/colors.dart';
import '../widgets/fan_post_card.dart';

class ReactionItem {
  final String emoji;
  final String label;
  int count;
  bool isSelected;

  ReactionItem({
    required this.emoji,
    required this.label,
    required this.count,
    this.isSelected = false,
  });
}

class ReplyModel {
  final String id;
  final String username;
  final String avatarUrl;
  final String timeAgo;
  final String text;
  int likesCount;
  bool isLiked;

  ReplyModel({
    required this.id,
    required this.username,
    required this.avatarUrl,
    required this.timeAgo,
    required this.text,
    required this.likesCount,
    this.isLiked = false,
  });
}

class CommentModel {
  final String id;
  final String username;
  final String avatarUrl;
  final String timeAgo;
  final String text;
  int likesCount;
  bool isLiked;
  List<ReplyModel> replies;
  bool showReplies;

  CommentModel({
    required this.id,
    required this.username,
    required this.avatarUrl,
    required this.timeAgo,
    required this.text,
    required this.likesCount,
    this.isLiked = false,
    required this.replies,
    this.showReplies = true,
  });
}

/// Screen implementing US15: Comments & Reactions for community posts.
/// Features interactive reactions (Love, Like, Fire, Music), threaded comments,
/// replies, liking/unliking, expanding replies, and comment composition.
class CommunityPostDetailScreen extends StatefulWidget {
  final FanPostModel? post;

  const CommunityPostDetailScreen({
    super.key,
    this.post,
  });

  @override
  State<CommunityPostDetailScreen> createState() => _CommunityPostDetailScreenState();
}

class _CommunityPostDetailScreenState extends State<CommunityPostDetailScreen> {
  late FanPostModel _post;
  final TextEditingController _commentController = TextEditingController();
  CommentModel? _replyingToComment;

  final List<ReactionItem> _reactions = [
    ReactionItem(emoji: '❤️', label: 'Love', count: 124, isSelected: true),
    ReactionItem(emoji: '👍', label: 'Like', count: 89, isSelected: false),
    ReactionItem(emoji: '🔥', label: 'Fire', count: 56, isSelected: false),
    ReactionItem(emoji: '🎵', label: 'Music', count: 34, isSelected: false),
  ];

  final List<CommentModel> _comments = [
    CommentModel(
      id: 'c1',
      username: 'Chloe Bennett',
      avatarUrl: 'assets/images/artists/ariana_grande.jpg',
      timeAgo: '2h ago',
      text: 'Totally agree! That beat drop at 1:45 gives me chills every single time.',
      likesCount: 14,
      isLiked: false,
      replies: [
        ReplyModel(
          id: 'r1',
          username: 'Marcus Vance',
          avatarUrl: 'assets/images/artists/the_weekend.jpg',
          timeAgo: '1h ago',
          text: 'Right?! The production quality is next level.',
          likesCount: 5,
          isLiked: true,
        ),
      ],
    ),
    CommentModel(
      id: 'c2',
      username: 'Liam Hemsworth',
      avatarUrl: 'assets/images/artists/sza.jpg',
      timeAgo: '4h ago',
      text: 'Added this to my midnight drive playlist immediately. Masterpiece.',
      likesCount: 22,
      isLiked: true,
      replies: [],
    ),
    CommentModel(
      id: 'c3',
      username: 'Sophia Chen',
      avatarUrl: 'assets/images/artists/lana_del_rey.jpg',
      timeAgo: '5h ago',
      text: "Luna Rae never misses. Can't wait for the full album drop!",
      likesCount: 9,
      isLiked: false,
      replies: [
        ReplyModel(
          id: 'r2',
          username: 'Luna Rae Fanclub',
          avatarUrl: 'assets/images/artists/daniel_caesar.jpg',
          timeAgo: '3h ago',
          text: 'Same here! Pre-saved it the second it was announced.',
          likesCount: 3,
          isLiked: false,
        ),
      ],
    ),
  ];

  @override
  void initState() {
    super.initState();
    _post = widget.post ??
        FanPostModel(
          id: 'p1',
          username: 'Luna Rae',
          handle: '@lunarae',
          avatarUrl: 'assets/images/artists/lana_del_rey.jpg',
          timeAgo: '3h ago',
          genreBadge: 'POP / INDIE',
          content: "Currently obsessed with this song! The beat and lyrics are just perfect. What's everyone listening to?",
          songTitle: 'Midnight Dreams',
          songArtist: 'Luna Rae',
          songAlbumArt: 'assets/images/artists/lana_del_rey.jpg',
          likesCount: 248,
          commentsCount: 24,
          isLiked: true,
        );
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  int get _totalCommentsCount {
    int total = _comments.length;
    for (var c in _comments) {
      total += c.replies.length;
    }
    return total;
  }

  void _toggleReaction(int index) {
    setState(() {
      final reaction = _reactions[index];
      if (reaction.isSelected) {
        reaction.isSelected = false;
        reaction.count--;
      } else {
        // Deselect any other selected reaction first (single active reaction rule)
        for (var r in _reactions) {
          if (r.isSelected) {
            r.isSelected = false;
            r.count--;
          }
        }
        reaction.isSelected = true;
        reaction.count++;
      }
    });
  }

  void _toggleCommentLike(CommentModel comment) {
    setState(() {
      comment.isLiked = !comment.isLiked;
      comment.likesCount += comment.isLiked ? 1 : -1;
    });
  }

  void _toggleReplyLike(ReplyModel reply) {
    setState(() {
      reply.isLiked = !reply.isLiked;
      reply.likesCount += reply.isLiked ? 1 : -1;
    });
  }

  void _sendCommentOrReply() {
    final text = _commentController.text.trim();
    if (text.isEmpty) return;

    setState(() {
      if (_replyingToComment != null) {
        // Add reply
        _replyingToComment!.replies.add(
          ReplyModel(
            id: 'r_${DateTime.now().millisecondsSinceEpoch}',
            username: 'You',
            avatarUrl: 'assets/images/artists/lana_del_rey.jpg',
            timeAgo: 'Just now',
            text: text,
            likesCount: 0,
          ),
        );
        _replyingToComment!.showReplies = true;
        _replyingToComment = null;
      } else {
        // Add comment
        _comments.insert(
          0,
          CommentModel(
            id: 'c_${DateTime.now().millisecondsSinceEpoch}',
            username: 'You',
            avatarUrl: 'assets/images/artists/lana_del_rey.jpg',
            timeAgo: 'Just now',
            text: text,
            likesCount: 0,
            replies: [],
          ),
        );
      }
      _commentController.clear();
      _post.commentsCount = _totalCommentsCount;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Top App Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back, color: AppColors.primaryText, size: 24),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                  const Text(
                    'Community',
                    style: TextStyle(
                      color: AppColors.primaryText,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Post options')),
                      );
                    },
                    icon: const Icon(Icons.more_horiz, color: AppColors.secondaryText, size: 24),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
            ),

            // Scrollable Body
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Community Post Card
                    FanPostCard(
                      post: _post,
                      onCommentTap: () {},
                    ),

                    const SizedBox(height: 16),

                    // C. Interactive Reactions Section
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.cardBackground,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.cardBorder),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Reactions',
                            style: TextStyle(
                              color: AppColors.primaryText,
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: _reactions.asMap().entries.map((entry) {
                              final index = entry.key;
                              final reaction = entry.value;
                              return GestureDetector(
                                onTap: () => _toggleReaction(index),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                  decoration: BoxDecoration(
                                    color: reaction.isSelected
                                        ? AppColors.primaryPurple.withValues(alpha: 0.35)
                                        : AppColors.searchBackground,
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: reaction.isSelected
                                          ? AppColors.primaryPink
                                          : AppColors.searchBorder,
                                      width: reaction.isSelected ? 1.5 : 1.0,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Text(reaction.emoji, style: const TextStyle(fontSize: 16)),
                                      const SizedBox(width: 6),
                                      Text(
                                        '${reaction.count}',
                                        style: TextStyle(
                                          color: reaction.isSelected
                                              ? AppColors.primaryText
                                              : AppColors.secondaryText,
                                          fontSize: 13,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // D. Comments Section Header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Comments ($_totalCommentsCount)',
                          style: const TextStyle(
                            color: AppColors.primaryText,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Text(
                          'Most Relevant',
                          style: TextStyle(
                            color: AppColors.accentCyan,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // Comments List
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _comments.length,
                      separatorBuilder: (context, index) => const SizedBox(height: 16),
                      itemBuilder: (context, index) {
                        final comment = _comments[index];
                        return _buildCommentItem(comment);
                      },
                    ),
                  ],
                ),
              ),
            ),

            // F. Add Comment Section (Bottom Bar)
            if (_replyingToComment != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                color: AppColors.cardBackground,
                child: Row(
                  children: [
                    Text(
                      'Replying to @${_replyingToComment!.username}',
                      style: const TextStyle(color: AppColors.accentCyan, fontSize: 12),
                    ),
                    const Spacer(),
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          _replyingToComment = null;
                        });
                      },
                      child: const Icon(Icons.close, color: AppColors.secondaryText, size: 16),
                    ),
                  ],
                ),
              ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.background,
                border: const Border(
                  top: BorderSide(color: AppColors.cardBorder, width: 1.0),
                ),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: AppColors.avatarPlaceholder,
                    backgroundImage: const AssetImage('assets/images/artists/lana_del_rey.jpg'),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: AppColors.searchBackground,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: AppColors.searchBorder),
                      ),
                      child: TextField(
                        controller: _commentController,
                        style: const TextStyle(color: AppColors.primaryText, fontSize: 14),
                        decoration: InputDecoration(
                          hintText: _replyingToComment != null
                              ? 'Replying to ${_replyingToComment!.username}...'
                              : 'Write a comment...',
                          hintStyle: const TextStyle(color: AppColors.hintText, fontSize: 14),
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    decoration: BoxDecoration(
                      gradient: AppColors.primaryGradient,
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      onPressed: _sendCommentOrReply,
                      icon: const Icon(Icons.send_rounded, color: Colors.white, size: 18),
                      constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
                      padding: EdgeInsets.zero,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCommentItem(CommentModel comment) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Comment Header
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: AppColors.avatarPlaceholder,
                backgroundImage: comment.avatarUrl.startsWith('assets')
                    ? AssetImage(comment.avatarUrl) as ImageProvider
                    : null,
                child: !comment.avatarUrl.startsWith('assets')
                    ? Text(comment.username[0], style: const TextStyle(color: Colors.white))
                    : null,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          comment.username,
                          style: const TextStyle(
                            color: AppColors.primaryText,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          comment.timeAgo,
                          style: const TextStyle(
                            color: AppColors.secondaryText,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      comment.text,
                      style: const TextStyle(
                        color: AppColors.primaryText,
                        fontSize: 13,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        InkWell(
                          onTap: () => _toggleCommentLike(comment),
                          child: Row(
                            children: [
                              Icon(
                                comment.isLiked ? Icons.favorite : Icons.favorite_border,
                                color: comment.isLiked ? AppColors.primaryPink : AppColors.secondaryText,
                                size: 14,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${comment.likesCount}',
                                style: TextStyle(
                                  color: comment.isLiked ? AppColors.primaryPink : AppColors.secondaryText,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        InkWell(
                          onTap: () {
                            setState(() {
                              _replyingToComment = comment;
                            });
                          },
                          child: const Text(
                            'Reply',
                            style: TextStyle(
                              color: AppColors.accentCyan,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),

          // Replies Section
          if (comment.replies.isNotEmpty) ...[
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.only(left: 36.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (comment.replies.length > 1 && !comment.showReplies)
                    TextButton(
                      onPressed: () {
                        setState(() {
                          comment.showReplies = true;
                        });
                      },
                      style: TextButton.styleFrom(padding: EdgeInsets.zero),
                      child: Text(
                        'View all ${comment.replies.length} replies',
                        style: const TextStyle(color: AppColors.accentCyan, fontSize: 11),
                      ),
                    ),
                  ...((comment.showReplies ? comment.replies : [comment.replies.first]).map((reply) {
                    return Container(
                      margin: const EdgeInsets.only(top: 8),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.searchBackground,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.searchBorder),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CircleAvatar(
                            radius: 14,
                            backgroundColor: AppColors.avatarPlaceholder,
                            backgroundImage: reply.avatarUrl.startsWith('assets')
                                ? AssetImage(reply.avatarUrl) as ImageProvider
                                : null,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      reply.username,
                                      style: const TextStyle(
                                        color: AppColors.primaryText,
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      reply.timeAgo,
                                      style: const TextStyle(
                                        color: AppColors.secondaryText,
                                        fontSize: 10,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  reply.text,
                                  style: const TextStyle(
                                    color: AppColors.primaryText,
                                    fontSize: 12,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                InkWell(
                                  onTap: () => _toggleReplyLike(reply),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        reply.isLiked ? Icons.favorite : Icons.favorite_border,
                                        color: reply.isLiked ? AppColors.primaryPink : AppColors.secondaryText,
                                        size: 12,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        '${reply.likesCount}',
                                        style: TextStyle(
                                          color: reply.isLiked ? AppColors.primaryPink : AppColors.secondaryText,
                                          fontSize: 11,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  })),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
