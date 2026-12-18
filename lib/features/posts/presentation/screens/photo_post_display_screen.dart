import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:viva/core/constants/colors.dart';
import 'package:viva/core/constants/app_assets.dart';
import 'package:viva/features/posts/data/models/post_item_model.dart';
import 'package:viva/features/posts/presentation/providers/post_creation_provider.dart';

class PhotoPostDisplayScreen extends StatefulWidget {
  final PostItemModel? post;

  const PhotoPostDisplayScreen({super.key, this.post});

  @override
  State<PhotoPostDisplayScreen> createState() => _PhotoPostDisplayScreenState();
}

class _PhotoPostDisplayScreenState extends State<PhotoPostDisplayScreen> {
  late PostItemModel _post;
  final TextEditingController _commentController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final provider = context.read<PostCreationProvider>();
    _post = widget.post ?? provider.feedPosts.first;
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  void _showThreeDotMenu() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.cardBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.edit, color: AppColors.accentCyan),
                title: const Text('Edit Post', style: TextStyle(color: AppColors.primaryText)),
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Edit mode')));
                },
              ),
              ListTile(
                leading: const Icon(Icons.delete, color: AppColors.error),
                title: const Text('Delete Post', style: TextStyle(color: AppColors.error)),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Post deleted')));
                },
              ),
              ListTile(
                leading: const Icon(Icons.link, color: AppColors.primaryText),
                title: const Text('Copy Link', style: TextStyle(color: AppColors.primaryText)),
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Link copied to clipboard')));
                },
              ),
              ListTile(
                leading: const Icon(Icons.report, color: AppColors.secondaryText),
                title: const Text('Report Post', style: TextStyle(color: AppColors.secondaryText)),
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Post reported')));
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _handleSendComment() {
    final text = _commentController.text.trim();
    if (text.isEmpty) return;

    final provider = context.read<PostCreationProvider>();
    setState(() {
      provider.addComment(_post, text);
      _commentController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PostCreationProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // A. Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back, color: AppColors.primaryText, size: 24),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    'Post',
                    style: TextStyle(
                      color: AppColors.primaryText,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(18),
                        child: Image.asset(
                          _post.artistAvatar,
                          width: 36,
                          height: 36,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) => Image.asset(AppAssets.soundwaveLogo, width: 36, height: 36),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                _post.artistName,
                                style: const TextStyle(color: AppColors.primaryText, fontSize: 13, fontWeight: FontWeight.bold),
                              ),
                              if (_post.isVerified) ...[
                                const SizedBox(width: 4),
                                const Icon(Icons.verified, color: AppColors.accentCyan, size: 14),
                              ],
                            ],
                          ),
                          Text(
                            '${_post.artistUsername} · ${_post.timeAgo}',
                            style: const TextStyle(color: AppColors.secondaryText, fontSize: 11),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: _showThreeDotMenu,
                    icon: const Icon(Icons.more_horiz, color: AppColors.secondaryText, size: 22),
                  ),
                ],
              ),
            ),

            // Scrollable Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Caption
                    Text(
                      _post.caption,
                      style: const TextStyle(
                        color: AppColors.primaryText,
                        fontSize: 14,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 14),

                    // B. Post Photo Container with Aspect Ratio & Image Count
                    ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        width: double.infinity,
                        constraints: const BoxConstraints(maxHeight: 360),
                        color: AppColors.cardBackground,
                        child: Stack(
                          fit: StackFit.passthrough,
                          children: [
                            Image.asset(
                              _post.mediaPaths.isNotEmpty ? _post.mediaPaths.first : AppAssets.lanaDelRey,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) => Container(
                                height: 260,
                                color: AppColors.searchBackground,
                                child: const Center(
                                  child: Icon(Icons.image_not_supported, color: AppColors.secondaryText, size: 48),
                                ),
                              ),
                            ),
                            Positioned(
                              top: 12,
                              right: 12,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.black54,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Text(
                                  '1/1',
                                  style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // C. Post Actions (Like, Comment, Share, Bookmark)
                    Row(
                      children: [
                        InkWell(
                          onTap: () => provider.toggleLike(_post),
                          child: Row(
                            children: [
                              Icon(
                                _post.isLiked ? Icons.favorite : Icons.favorite_border,
                                color: _post.isLiked ? AppColors.primaryPink : AppColors.secondaryText,
                                size: 22,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                '${_post.likesCount}',
                                style: TextStyle(
                                  color: _post.isLiked ? AppColors.primaryPink : AppColors.secondaryText,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 20),
                        Row(
                          children: [
                            const Icon(Icons.chat_bubble_outline, color: AppColors.secondaryText, size: 22),
                            const SizedBox(width: 6),
                            Text(
                              '${_post.commentsCount}',
                              style: const TextStyle(color: AppColors.secondaryText, fontWeight: FontWeight.bold, fontSize: 13),
                            ),
                          ],
                        ),
                        const SizedBox(width: 20),
                        Row(
                          children: [
                            const Icon(Icons.share_outlined, color: AppColors.secondaryText, size: 22),
                            const SizedBox(width: 6),
                            Text(
                              '${_post.sharesCount}',
                              style: const TextStyle(color: AppColors.secondaryText, fontWeight: FontWeight.bold, fontSize: 13),
                            ),
                          ],
                        ),
                        const Spacer(),
                        IconButton(
                          onPressed: () => provider.toggleBookmark(_post),
                          icon: Icon(
                            _post.isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                            color: _post.isBookmarked ? AppColors.accentCyan : AppColors.secondaryText,
                            size: 22,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),
                    const Divider(color: AppColors.cardBorder),
                    const SizedBox(height: 12),

                    // D. Comments Section Header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Comments (${_post.comments.length})',
                          style: const TextStyle(
                            color: AppColors.primaryText,
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Viewing all comments')));
                          },
                          child: const Text('View all', style: TextStyle(color: AppColors.accentCyan, fontSize: 13)),
                        ),
                      ],
                    ),

                    const SizedBox(height: 10),

                    // Comments List
                    if (_post.comments.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 20),
                        child: Center(
                          child: Text('No comments yet. Be the first to comment!', style: TextStyle(color: AppColors.secondaryText, fontSize: 13)),
                        ),
                      )
                    else
                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _post.comments.length,
                        separatorBuilder: (context, index) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final comment = _post.comments[index];
                          return Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppColors.cardBackground,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.cardBorder),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                CircleAvatar(
                                  radius: 16,
                                  backgroundImage: AssetImage(comment.avatarUrl),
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
                                            style: const TextStyle(color: AppColors.primaryText, fontSize: 13, fontWeight: FontWeight.bold),
                                          ),
                                          Text(
                                            comment.timeAgo,
                                            style: const TextStyle(color: AppColors.secondaryText, fontSize: 11),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        comment.text,
                                        style: const TextStyle(color: AppColors.primaryText, fontSize: 13),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                  ],
                ),
              ),
            ),

            // Comment Input Bar
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.cardBackground,
                border: Border(top: BorderSide(color: AppColors.cardBorder)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _commentController,
                      style: const TextStyle(color: AppColors.primaryText, fontSize: 14),
                      decoration: InputDecoration(
                        hintText: 'Write a comment...',
                        hintStyle: const TextStyle(color: AppColors.hintText),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: _handleSendComment,
                    icon: const Icon(Icons.send_rounded, color: AppColors.accentCyan),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
