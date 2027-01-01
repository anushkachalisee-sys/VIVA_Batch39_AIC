import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:viva/core/constants/colors.dart';
import 'package:viva/core/constants/app_assets.dart';
import 'package:viva/features/community/data/models/discussion_model.dart';
import 'package:viva/features/community/presentation/providers/community_provider.dart';
import 'package:viva/features/community/presentation/widgets/reply_item_widget.dart';

class DiscussionThreadScreen extends StatefulWidget {
  final DiscussionModel discussion;

  const DiscussionThreadScreen({super.key, required this.discussion});

  @override
  State<DiscussionThreadScreen> createState() => _DiscussionThreadScreenState();
}

class _DiscussionThreadScreenState extends State<DiscussionThreadScreen> {
  final TextEditingController _replyController = TextEditingController();
  String? _replyingToParentId;
  String? _replyingToUsername;
  bool _showAllReplies = false;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadReplies();
    });
  }

  Future<void> _loadReplies() async {
    if (!mounted) return;
    try {
      final provider = Provider.of<CommunityProvider>(context, listen: false);
      await provider.loadRepliesForDiscussion(widget.discussion.discussionId);
    } catch (_) {}
  }

  Future<void> _submitReply(String discussionId) async {
    if (_isSubmitting) return;
    final text = _replyController.text.trim();
    if (text.isEmpty) return;

    setState(() => _isSubmitting = true);
    try {
      final provider = Provider.of<CommunityProvider>(context, listen: false);
      final success = await provider.addReply(
        discussionId,
        text,
        parentReplyId: _replyingToParentId,
      );

      if (!mounted) return;

      if (success) {
        _replyController.clear();
        setState(() {
          _replyingToParentId = null;
          _replyingToUsername = null;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Reply posted successfully!'),
            backgroundColor: AppColors.cardBackground,
            duration: Duration(seconds: 1),
          ),
        );
      } else {
        final errorMsg = provider.errorMessage ?? 'Failed to post reply.';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMsg),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
          backgroundColor: AppColors.error,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  void dispose() {
    _replyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<CommunityProvider>(context);
    final discussion = provider.discussions.firstWhere(
      (d) => d.discussionId == widget.discussion.discussionId,
      orElse: () => widget.discussion,
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Discussion thread',
          style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: Icon(
              discussion.isBookmarked ? Icons.bookmark : Icons.bookmark_border,
              color: discussion.isBookmarked ? AppColors.primaryPurple : Colors.white,
            ),
            onPressed: () {
              provider.toggleBookmarkDiscussion(discussion.discussionId);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(discussion.isBookmarked ? 'Removed bookmark' : 'Discussion bookmarked!'),
                  backgroundColor: AppColors.cardBackground,
                  duration: const Duration(seconds: 1),
                ),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // A. Main Discussion Card
                  Container(
                    padding: const EdgeInsets.all(18.0),
                    decoration: BoxDecoration(
                      color: AppColors.cardBackground,
                      borderRadius: BorderRadius.circular(18.0),
                      border: Border.all(color: AppColors.cardBorder),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppColors.unselectedChip,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: AppColors.unselectedChipBorder),
                              ),
                              child: Text(
                                discussion.category,
                                style: const TextStyle(
                                  color: AppColors.secondaryText,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            if (discussion.isTrending)
                              Row(
                                children: const [
                                  Icon(Icons.local_fire_department, color: AppColors.primaryPink, size: 14),
                                  SizedBox(width: 4),
                                  Text(
                                    'TRENDING',
                                    style: TextStyle(
                                      color: AppColors.primaryPink,
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 1.0,
                                    ),
                                  ),
                                ],
                              ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Text(
                          discussion.title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 18,
                              backgroundImage: AssetImage(discussion.userProfileImage),
                              backgroundColor: AppColors.avatarPlaceholder,
                            ),
                            const SizedBox(width: 10),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  discussion.username,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '@${discussion.username.toLowerCase().replaceAll(' ', '_')} · ${discussion.timeAgo}',
                                  style: const TextStyle(
                                    color: AppColors.secondaryText,
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Text(
                          discussion.openingMessage,
                          style: const TextStyle(
                            color: AppColors.primaryText,
                            fontSize: 14,
                            height: 1.4,
                          ),
                        ),
                        if (discussion.attachedSong != null) ...[
                          const SizedBox(height: 16),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppColors.searchBackground,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: AppColors.searchBorder),
                            ),
                            child: Row(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: Image.asset(
                                    discussion.attachedSong!.albumArt,
                                    width: 48,
                                    height: 48,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        discussion.attachedSong!.title,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        discussion.attachedSong!.artist,
                                        style: const TextStyle(
                                          color: AppColors.secondaryText,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  width: 36,
                                  height: 36,
                                  decoration: const BoxDecoration(
                                    color: AppColors.accentCyan,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.play_arrow, color: Colors.black, size: 20),
                                ),
                              ],
                            ),
                          ),
                        ],
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            GestureDetector(
                              onTap: () => provider.toggleLikeDiscussion(discussion.discussionId),
                              child: Row(
                                children: [
                                  Icon(
                                    discussion.isLiked ? Icons.favorite : Icons.favorite_border,
                                    size: 18,
                                    color: discussion.isLiked ? AppColors.primaryPink : AppColors.secondaryText,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    '${discussion.likesCount} likes',
                                    style: TextStyle(
                                      color: discussion.isLiked ? AppColors.primaryPink : AppColors.secondaryText,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 24),
                            Row(
                              children: [
                                const Icon(Icons.people_outline, size: 18, color: AppColors.accentCyan),
                                const SizedBox(width: 6),
                                Text(
                                  '${discussion.participantsCount} participants',
                                  style: const TextStyle(
                                    color: AppColors.accentCyan,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // B. Replies Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Replies',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Row(
                        children: const [
                          Text(
                            'Top replies',
                            style: TextStyle(
                              color: AppColors.secondaryText,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          SizedBox(width: 4),
                          Icon(Icons.keyboard_arrow_down, color: AppColors.secondaryText, size: 16),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // C. Replies List
                  if (discussion.replies.isEmpty)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 24),
                        child: Text(
                          'No replies yet. Be the first to join the conversation!',
                          style: TextStyle(color: AppColors.secondaryText),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    )
                  else ...[
                    ...discussion.replies.map((reply) => ReplyItemWidget(
                          reply: reply,
                          onLikeTap: () => provider.toggleLikeReply(discussion.discussionId, reply.replyId),
                          onReplyTap: () {
                            setState(() {
                              _replyingToParentId = reply.replyId;
                              _replyingToUsername = reply.username;
                            });
                          },
                        )),
                    const SizedBox(height: 12),
                    Center(
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            _showAllReplies = !_showAllReplies;
                          });
                        },
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _showAllReplies ? 'Show less replies' : 'View more replies',
                              style: const TextStyle(
                                color: AppColors.primaryPurple,
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Icon(
                              _showAllReplies ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                              color: AppColors.primaryPurple,
                              size: 16,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),

          // D. Bottom Reply Input Field
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.cardBackground,
              border: Border(top: BorderSide(color: AppColors.cardBorder)),
            ),
            child: SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_replyingToParentId != null)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      margin: const EdgeInsets.only(bottom: 8),
                      decoration: BoxDecoration(
                        color: AppColors.searchBackground,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Replying to $_replyingToUsername',
                            style: const TextStyle(color: AppColors.accentCyan, fontSize: 12),
                          ),
                          GestureDetector(
                            onTap: () {
                              setState(() {
                                _replyingToParentId = null;
                                _replyingToUsername = null;
                              });
                            },
                            child: const Icon(Icons.close, color: AppColors.secondaryText, size: 14),
                          ),
                        ],
                      ),
                    ),
                  Row(
                    children: [
                      const CircleAvatar(
                        radius: 16,
                        backgroundImage: AssetImage(AppAssets.lanaDelRey),
                        backgroundColor: AppColors.avatarPlaceholder,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          decoration: BoxDecoration(
                            color: AppColors.searchBackground,
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(color: AppColors.searchBorder),
                          ),
                          child: TextField(
                            controller: _replyController,
                            style: const TextStyle(color: Colors.white, fontSize: 14),
                            decoration: const InputDecoration(
                              hintText: 'Add a reply...',
                              hintStyle: TextStyle(color: AppColors.searchHint),
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      GestureDetector(
                        onTap: _isSubmitting ? null : () => _submitReply(discussion.discussionId),
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            gradient: _isSubmitting ? null : AppColors.primaryGradient,
                            color: _isSubmitting ? AppColors.secondaryText : null,
                            shape: BoxShape.circle,
                          ),
                          child: _isSubmitting
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                )
                              : const Icon(Icons.send, color: Colors.white, size: 18),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
