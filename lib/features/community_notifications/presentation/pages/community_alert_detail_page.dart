import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:viva/core/constants/colors.dart';
import 'package:viva/features/community_notifications/data/models/community_notification_model.dart';
import 'package:viva/features/community_notifications/presentation/providers/community_notification_provider.dart';
import 'package:viva/features/community/data/models/discussion_model.dart';
import 'package:viva/features/community/presentation/pages/discussion_thread_screen.dart';

class CommunityAlertDetailPage extends StatefulWidget {
  final CommunityNotificationModel notification;

  const CommunityAlertDetailPage({
    super.key,
    required this.notification,
  });

  @override
  State<CommunityAlertDetailPage> createState() => _CommunityAlertDetailPageState();
}

class _CommunityAlertDetailPageState extends State<CommunityAlertDetailPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<CommunityNotificationProvider>(context, listen: false)
          .markAsRead(widget.notification.id);
    });
  }

  String _getTypeLabel() {
    switch (widget.notification.type) {
      case CommunityNotificationType.mention:
        return 'MENTION';
      case CommunityNotificationType.reply:
        return 'REPLY';
      case CommunityNotificationType.commentReply:
        return 'COMMENT REPLY';
      case CommunityNotificationType.like:
        return 'LIKE';
      case CommunityNotificationType.follower:
        return 'FOLLOWER';
      case CommunityNotificationType.discussion:
        return 'DISCUSSION';
    }
  }

  Widget _getIconWidget() {
    if (widget.notification.type == CommunityNotificationType.mention) {
      return const Text(
        '@',
        style: TextStyle(
          color: Colors.white,
          fontSize: 24,
          fontWeight: FontWeight.bold,
        ),
      );
    }
    IconData iconData;
    switch (widget.notification.type) {
      case CommunityNotificationType.mention:
        iconData = Icons.alternate_email;
        break;
      case CommunityNotificationType.reply:
      case CommunityNotificationType.commentReply:
        iconData = Icons.chat_bubble_outline;
        break;
      case CommunityNotificationType.like:
        iconData = Icons.favorite_border;
        break;
      case CommunityNotificationType.follower:
        iconData = Icons.people_outline;
        break;
      case CommunityNotificationType.discussion:
        iconData = Icons.music_note;
        break;
    }
    return Icon(iconData, color: Colors.white, size: 24);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Top Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.searchBackground,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.searchBorder),
                      ),
                      child: const Icon(Icons.arrow_back, color: Colors.white, size: 20),
                    ),
                  ),
                  const SizedBox(width: 16),
                  const Text(
                    'Community alert',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Main Notification Card
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF221E3E), Color(0xFF17152B)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: AppColors.primaryPurple.withValues(alpha: 0.4),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 44,
                                    height: 44,
                                    decoration: const BoxDecoration(
                                      gradient: AppColors.primaryGradient,
                                      shape: BoxShape.circle,
                                    ),
                                    alignment: Alignment.center,
                                    child: _getIconWidget(),
                                  ),
                                  const SizedBox(width: 14),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Text(
                                            _getTypeLabel(),
                                            style: const TextStyle(
                                              color: AppColors.accentCyan,
                                              fontSize: 11,
                                              fontWeight: FontWeight.bold,
                                              letterSpacing: 1.1,
                                            ),
                                          ),
                                          const Text(
                                            '  •  ',
                                            style: TextStyle(color: AppColors.secondaryText, fontSize: 11),
                                          ),
                                          Text(
                                            widget.notification.timestamp,
                                            style: const TextStyle(
                                              color: AppColors.secondaryText,
                                              fontSize: 11,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            widget.notification.title,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            widget.notification.description,
                            style: const TextStyle(
                              color: AppColors.secondaryText,
                              fontSize: 14,
                            ),
                          ),
                          if (widget.notification.discussionTitle != null) ...[
                            const SizedBox(height: 6),
                            Text(
                              'In "${widget.notification.discussionTitle}"',
                              style: const TextStyle(
                                color: AppColors.accentCyan,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),

                    // Actor Profile Information Section
                    const SizedBox(height: 24),
                    const Text(
                      'Actor profile',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.searchBackground,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.searchBorder),
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 24,
                            backgroundImage: AssetImage(widget.notification.actorAvatar),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  widget.notification.actorName,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  widget.notification.actorHandle,
                                  style: const TextStyle(
                                    color: AppColors.secondaryText,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Reply Preview Card (if previewMessage exists)
                    if (widget.notification.previewMessage != null) ...[
                      const SizedBox(height: 24),
                      const Text(
                        'Message preview',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.searchBackground,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.searchBorder),
                        ),
                        child: Text(
                          widget.notification.previewMessage!,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],

                    // Discussion Preview Card (if discussionTitle exists)
                    if (widget.notification.discussionTitle != null) ...[
                      const SizedBox(height: 24),
                      const Text(
                        'Related discussion',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.searchBackground,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.searchBorder),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: AppColors.primaryPurple.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(Icons.music_note, color: AppColors.primaryPurple, size: 20),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    widget.notification.discussionTitle!,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${widget.notification.category ?? 'General'}  •  ${widget.notification.community ?? 'VIVA Community'}',
                                    style: const TextStyle(
                                      color: AppColors.secondaryText,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ),

            // Bottom Action Button
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.background,
                border: Border(
                  top: BorderSide(color: AppColors.cardBorder.withValues(alpha: 0.5)),
                ),
              ),
              child: GestureDetector(
                onTap: () {
                  if (widget.notification.discussionId != null) {
                    final discussion = DiscussionModel(
                      discussionId: widget.notification.discussionId ?? 'disc_1',
                      userId: 'user_maya',
                      username: widget.notification.actorName,
                      userProfileImage: widget.notification.actorAvatar,
                      timeAgo: widget.notification.timestamp,
                      title: widget.notification.discussionTitle ?? widget.notification.description,
                      openingMessage: widget.notification.previewMessage ?? widget.notification.description,
                      category: widget.notification.category ?? 'Song recs',
                      createdAt: DateTime.now(),
                      likesCount: 248,
                      repliesCount: 4,
                      participantsCount: 1200,
                    );
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => DiscussionThreadScreen(discussion: discussion),
                      ),
                    );
                  } else {
                    Navigator.pop(context);
                  }
                },
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primaryPurple.withValues(alpha: 0.4),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    widget.notification.discussionId != null ? 'View discussion →' : 'Back to notifications',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
