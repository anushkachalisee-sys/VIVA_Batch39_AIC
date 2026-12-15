import 'package:flutter/material.dart';
import 'package:viva/core/constants/colors.dart';

class FanPostModel {
  final String id;
  final String username;
  final String handle;
  final String avatarUrl;
  final String timeAgo;
  final String genreBadge;
  final String content;
  final String? songTitle;
  final String? songArtist;
  final String? songAlbumArt;
  final String category;
  int likesCount;
  int commentsCount;
  bool isLiked;

  FanPostModel({
    required this.id,
    required this.username,
    required this.handle,
    required this.avatarUrl,
    required this.timeAgo,
    required this.genreBadge,
    required this.content,
    this.songTitle,
    this.songArtist,
    this.songAlbumArt,
    this.category = 'General',
    required this.likesCount,
    required this.commentsCount,
    this.isLiked = false,
  });
}

class FanPostCard extends StatefulWidget {
  final FanPostModel post;
  final VoidCallback? onCommentTap;
  final VoidCallback? onShareTap;
  final VoidCallback? onMoreTap;

  const FanPostCard({
    super.key,
    required this.post,
    this.onCommentTap,
    this.onShareTap,
    this.onMoreTap,
  });

  @override
  State<FanPostCard> createState() => _FanPostCardState();
}

class _FanPostCardState extends State<FanPostCard> {
  void _toggleLike() {
    setState(() {
      widget.post.isLiked = !widget.post.isLiked;
      if (widget.post.isLiked) {
        widget.post.likesCount++;
      } else {
        widget.post.likesCount--;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16.0),
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(color: AppColors.cardBorder, width: 1.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Avatar, Name, Handle, Time, Genre Badge, More Options
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Avatar
              CircleAvatar(
                radius: 22,
                backgroundColor: AppColors.avatarPlaceholder,
                backgroundImage: widget.post.avatarUrl.startsWith('http') || widget.post.avatarUrl.startsWith('assets')
                    ? (widget.post.avatarUrl.startsWith('assets')
                        ? AssetImage(widget.post.avatarUrl) as ImageProvider
                        : NetworkImage(widget.post.avatarUrl))
                    : null,
                child: !(widget.post.avatarUrl.startsWith('http') || widget.post.avatarUrl.startsWith('assets'))
                    ? Text(
                        widget.post.username.isNotEmpty ? widget.post.username[0].toUpperCase() : 'U',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                      )
                    : null,
              ),
              const SizedBox(width: 12),
              // User Details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          widget.post.username,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.primaryPink.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppColors.primaryPink.withValues(alpha: 0.3)),
                          ),
                          child: Text(
                            widget.post.genreBadge,
                            style: const TextStyle(
                              color: AppColors.primaryPink,
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${widget.post.handle} · ${widget.post.timeAgo}',
                      style: const TextStyle(
                        color: AppColors.secondaryText,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              // More options
              IconButton(
                icon: const Icon(Icons.more_vert, color: AppColors.secondaryText, size: 20),
                onPressed: widget.onMoreTap ?? () {},
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Post Content
          Text(
            widget.post.content,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              height: 1.4,
            ),
          ),

          // Optional Shared Song Card
          if (widget.post.songTitle != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.searchBackground,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.searchBorder),
              ),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.avatarPlaceholder,
                      borderRadius: BorderRadius.circular(8),
                      image: widget.post.songAlbumArt != null
                          ? DecorationImage(
                              image: AssetImage(widget.post.songAlbumArt!),
                              fit: BoxFit.cover,
                            )
                          : null,
                    ),
                    child: widget.post.songAlbumArt == null
                        ? const Icon(Icons.music_note, color: AppColors.accentCyan, size: 22)
                        : null,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.post.songTitle!,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          widget.post.songArtist ?? 'Unknown Artist',
                          style: const TextStyle(
                            color: AppColors.secondaryText,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.accentCyan.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.play_arrow, color: AppColors.accentCyan, size: 18),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 16),

          // Action Buttons: Like, Comment, Share
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Like Button (Pink when active)
              InkWell(
                onTap: _toggleLike,
                borderRadius: BorderRadius.circular(20),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  child: Row(
                    children: [
                      Icon(
                        widget.post.isLiked ? Icons.favorite : Icons.favorite_border,
                        color: widget.post.isLiked ? AppColors.primaryPink : AppColors.secondaryText,
                        size: 18,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '${widget.post.likesCount}',
                        style: TextStyle(
                          color: widget.post.isLiked ? AppColors.primaryPink : AppColors.secondaryText,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Comment Button (Cyan)
              InkWell(
                onTap: widget.onCommentTap,
                borderRadius: BorderRadius.circular(20),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.chat_bubble_outline,
                        color: AppColors.accentCyan,
                        size: 18,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '${widget.post.commentsCount}',
                        style: const TextStyle(
                          color: AppColors.accentCyan,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Share Button
              InkWell(
                onTap: widget.onShareTap,
                borderRadius: BorderRadius.circular(20),
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  child: Row(
                    children: [
                      Icon(
                        Icons.share_outlined,
                        color: AppColors.secondaryText,
                        size: 18,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
