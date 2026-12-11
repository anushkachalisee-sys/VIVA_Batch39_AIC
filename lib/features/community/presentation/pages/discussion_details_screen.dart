import 'package:flutter/material.dart';
import 'package:viva/core/constants/colors.dart';
import 'package:viva/core/constants/app_assets.dart';
import '../widgets/fan_post_card.dart';

class DiscussionReplyModel {
  final String id;
  final String username;
  final String handle;
  final String avatarUrl;
  final String timeAgo;
  final String replyText;
  final bool isArtist;
  final String? badge;
  int likesCount;
  bool isLiked;

  DiscussionReplyModel({
    required this.id,
    required this.username,
    required this.handle,
    required this.avatarUrl,
    required this.timeAgo,
    required this.replyText,
    this.isArtist = false,
    this.badge,
    required this.likesCount,
    this.isLiked = false,
  });
}

class DiscussionDetailsScreen extends StatefulWidget {
  final FanPostModel post;

  const DiscussionDetailsScreen({
    super.key,
    required this.post,
  });

  @override
  State<DiscussionDetailsScreen> createState() => _DiscussionDetailsScreenState();
}

class _DiscussionDetailsScreenState extends State<DiscussionDetailsScreen> {
  final TextEditingController _replyController = TextEditingController();
  final bool _isLoading = false;

  // Sample initial replies for this discussion
  final List<DiscussionReplyModel> _replies = [
    DiscussionReplyModel(
      id: 'r1',
      username: 'Liam Vance',
      handle: '@liam_beats',
      avatarUrl: AppAssets.danielCaesar,
      timeAgo: '5h ago',
      replyText: 'Play "Eclipse" acoustic first! That bridge chord progression is magical 🎸.',
      isArtist: false,
      badge: 'Top Fan',
      likesCount: 42,
      isLiked: false,
    ),
    DiscussionReplyModel(
      id: 'r2',
      username: 'Sophie Martin',
      handle: '@soph_music',
      avatarUrl: AppAssets.sza,
      timeAgo: '3h ago',
      replyText: 'Can you also include a snippet of the unreleased demo from Instagram live?',
      isArtist: false,
      badge: 'Super Fan',
      likesCount: 18,
      isLiked: false,
    ),
    DiscussionReplyModel(
      id: 'r3',
      username: 'Luna Rae',
      handle: '@lunarae',
      avatarUrl: AppAssets.lanaDelRey,
      timeAgo: '1h ago',
      replyText: 'Noted Liam! The bridge chords are actually in D minor. Expecting a special surprise on that track! ✨',
      isArtist: true,
      badge: 'Artist • Verified',
      likesCount: 128,
      isLiked: true,
    ),
  ];

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppColors.cardBackground,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: AppColors.cardBorder),
        ),
        content: Text(message, style: const TextStyle(color: Colors.white)),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  void _submitReply() {
    final text = _replyController.text.trim();
    if (text.isEmpty) {
      _showSnackBar('Please write a reply before sending.');
      return;
    }

    setState(() {
      _replies.add(
        DiscussionReplyModel(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          username: 'Luna Rae',
          handle: '@lunarae',
          avatarUrl: AppAssets.lanaDelRey,
          timeAgo: 'Just now',
          replyText: text,
          isArtist: true,
          badge: 'Artist • Verified',
          likesCount: 1,
          isLiked: true,
        ),
      );
      widget.post.commentsCount++;
      _replyController.clear();
    });

    _showSnackBar('Artist reply posted successfully!');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // A. Discussion Header
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: AppColors.cardBackground,
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.cardBorder),
                        ),
                        child: IconButton(
                          padding: EdgeInsets.zero,
                          icon: const Icon(Icons.arrow_back_ios_new, size: 16, color: Colors.white),
                          onPressed: () => Navigator.pop(context, widget.post),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Discussion Details',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Category: ${widget.post.category}',
                            style: const TextStyle(
                              color: AppColors.accentCyan,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      gradient: AppColors.primaryGradient,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Icon(Icons.verified, color: Colors.white, size: 14),
                        SizedBox(width: 4),
                        Text(
                          'ARTIST VIEW',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const Divider(color: AppColors.cardBorder, height: 1),

            // Scrollable Content (Original Discussion + Replies List)
            Expanded(
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(color: AppColors.primaryPurple),
                    )
                  : ListView(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.all(20.0),
                      children: [
                        // B. Original Discussion Card (using FanPostCard widget)
                        FanPostCard(
                          post: widget.post,
                          onCommentTap: () => _showSnackBar('Viewing original discussion'),
                          onShareTap: () => _showSnackBar('Discussion link copied'),
                          onMoreTap: () => _showSnackBar('Discussion options'),
                        ),
                        const SizedBox(height: 16),

                        // Replies Section Header
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                const Text(
                                  'Community Replies',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: AppColors.primaryPurple.withValues(alpha: 0.2),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    '${widget.post.commentsCount}',
                                    style: const TextStyle(
                                      color: AppColors.primaryPurple,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const Text(
                              'Public Thread',
                              style: TextStyle(color: AppColors.secondaryText, fontSize: 12),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        // C. Replies List
                        if (_replies.isEmpty)
                          Container(
                            padding: const EdgeInsets.all(32),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: AppColors.cardBackground,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: AppColors.cardBorder),
                            ),
                            child: const Column(
                              children: [
                                Icon(Icons.chat_bubble_outline, size: 36, color: AppColors.secondaryText),
                                SizedBox(height: 12),
                                Text(
                                  'No replies yet',
                                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  'Be the first follower to reply to this discussion!',
                                  style: TextStyle(color: AppColors.secondaryText, fontSize: 12),
                                ),
                              ],
                            ),
                          )
                        else
                          ..._replies.map((reply) => _buildReplyCard(reply)),
                      ],
                    ),
            ),

            // D. Artist Reply Composer (Bottom Bar)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.cardBackground,
                border: const Border(top: BorderSide(color: AppColors.cardBorder)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.3),
                    blurRadius: 10,
                    offset: const Offset(0, -3),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.searchBackground,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: AppColors.searchBorder),
                      ),
                      child: TextField(
                        controller: _replyController,
                        style: const TextStyle(color: Colors.white, fontSize: 14),
                        maxLines: null,
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) => _submitReply(),
                        decoration: const InputDecoration(
                          hintText: 'Share your thoughts as artist...',
                          hintStyle: TextStyle(color: AppColors.searchHint, fontSize: 13),
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Send Button
                  GestureDetector(
                    onTap: _submitReply,
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        gradient: AppColors.primaryGradient,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primaryPurple.withValues(alpha: 0.4),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.send_rounded,
                        color: Colors.white,
                        size: 18,
                      ),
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

  Widget _buildReplyCard(DiscussionReplyModel reply) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: reply.isArtist ? AppColors.cardBackground : AppColors.searchBackground,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: reply.isArtist ? AppColors.primaryPurple.withValues(alpha: 0.5) : AppColors.cardBorder,
          width: reply.isArtist ? 1.5 : 1.0,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: AppColors.avatarPlaceholder,
                backgroundImage: reply.avatarUrl.startsWith('http') || reply.avatarUrl.startsWith('assets')
                    ? (reply.avatarUrl.startsWith('assets')
                        ? AssetImage(reply.avatarUrl) as ImageProvider
                        : NetworkImage(reply.avatarUrl))
                    : null,
                child: !(reply.avatarUrl.startsWith('http') || reply.avatarUrl.startsWith('assets'))
                    ? Text(
                        reply.username.isNotEmpty ? reply.username[0].toUpperCase() : 'U',
                        style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                      )
                    : null,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          reply.username,
                          style: TextStyle(
                            color: reply.isArtist ? AppColors.accentCyan : Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (reply.badge != null) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: reply.isArtist
                                  ? AppColors.primaryPurple.withValues(alpha: 0.25)
                                  : AppColors.primaryPink.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              reply.badge!,
                              style: TextStyle(
                                color: reply.isArtist ? AppColors.primaryPurple : AppColors.primaryPink,
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${reply.handle} · ${reply.timeAgo}',
                      style: const TextStyle(
                        color: AppColors.secondaryText,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              // Reply Like Button
              InkWell(
                onTap: () {
                  setState(() {
                    reply.isLiked = !reply.isLiked;
                    if (reply.isLiked) {
                      reply.likesCount++;
                    } else {
                      reply.likesCount--;
                    }
                  });
                },
                borderRadius: BorderRadius.circular(16),
                child: Padding(
                  padding: const EdgeInsets.all(4.0),
                  child: Row(
                    children: [
                      Icon(
                        reply.isLiked ? Icons.favorite : Icons.favorite_border,
                        color: reply.isLiked ? AppColors.primaryPink : AppColors.secondaryText,
                        size: 16,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${reply.likesCount}',
                        style: TextStyle(
                          color: reply.isLiked ? AppColors.primaryPink : AppColors.secondaryText,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            reply.replyText,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}
