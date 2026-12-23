import 'package:viva/core/constants/app_assets.dart';

enum CommunityNotificationType {
  mention,
  reply,
  like,
  follower,
  discussion,
  commentReply,
}

class CommunityNotificationModel {
  final String id;
  final CommunityNotificationType type;
  final String actorName;
  final String actorHandle;
  final String actorAvatar;
  final String title;
  final String description;
  final String timestamp;
  bool isRead;
  final bool isToday;
  final String? discussionId;
  final String? discussionTitle;
  final String? category;
  final String? community;
  final String? previewMessage;

  CommunityNotificationModel({
    required this.id,
    required this.type,
    required this.actorName,
    required this.actorHandle,
    required this.actorAvatar,
    required this.title,
    required this.description,
    required this.timestamp,
    required this.isRead,
    required this.isToday,
    this.discussionId,
    this.discussionTitle,
    this.category,
    this.community,
    this.previewMessage,
  });

  static List<CommunityNotificationModel> get dummyNotifications => [
        CommunityNotificationModel(
          id: 'notif_1',
          type: CommunityNotificationType.mention,
          actorName: 'Maya S.',
          actorHandle: '@maya.afterhours',
          actorAvatar: AppAssets.lanaDelRey,
          title: 'Maya S. mentioned you',
          description: 'Songs that feel like midnight',
          timestamp: 'Just now',
          isRead: false,
          isToday: true,
          discussionId: 'disc_1',
          discussionTitle: 'Songs that feel like midnight',
          category: 'Song recs',
          community: 'VIVA Community',
          previewMessage: '@anushka I think you\'d love Midnight Dreams by Luna Rae for your late-night playlist 🌙',
        ),
        CommunityNotificationModel(
          id: 'notif_2',
          type: CommunityNotificationType.reply,
          actorName: 'Kabir N.',
          actorHandle: '@kabir.n',
          actorAvatar: AppAssets.theWeekend,
          title: 'Kabir N. replied to you',
          description: 'Underrated songs everyone should know',
          timestamp: '24 min ago',
          isRead: false,
          isToday: true,
          discussionId: 'disc_3',
          discussionTitle: 'Underrated songs everyone should know',
          category: 'Song recs',
          community: 'VIVA Community',
          previewMessage: 'Space Song by Beach House. It makes the last bus home feel like a movie.',
        ),
        CommunityNotificationModel(
          id: 'notif_3',
          type: CommunityNotificationType.like,
          actorName: 'Rhea D.',
          actorHandle: '@rhea.d',
          actorAvatar: AppAssets.sza,
          title: 'Rhea D. and 3 others liked your post',
          description: 'Your rainy-day playlist',
          timestamp: '1 hr ago',
          isRead: true,
          isToday: true,
          discussionId: 'disc_2',
          discussionTitle: 'Your rainy-day playlist',
          category: 'Playlists',
          community: 'VIVA Community',
          previewMessage: 'Your rainy-day playlist is on repeat today!',
        ),
        CommunityNotificationModel(
          id: 'notif_4',
          type: CommunityNotificationType.follower,
          actorName: 'Ari Kim',
          actorHandle: '@arikim',
          actorAvatar: AppAssets.arianaGrande,
          title: 'Ari Kim followed you',
          description: 'You have a new follower',
          timestamp: 'Yesterday',
          isRead: true,
          isToday: false,
          community: 'VIVA Community',
        ),
        CommunityNotificationModel(
          id: 'notif_5',
          type: CommunityNotificationType.discussion,
          actorName: 'Luna Rae',
          actorHandle: '@lunarae',
          actorAvatar: AppAssets.lanaDelRey,
          title: 'Luna Rae started a discussion',
          description: "What's on your rainy day playlist?",
          timestamp: 'Yesterday',
          isRead: true,
          isToday: false,
          discussionId: 'disc_1',
          discussionTitle: "What's on your rainy day playlist?",
          category: 'Song recs',
          community: 'VIVA Community',
          previewMessage: 'Drop your favorite cozy tracks below!',
        ),
        CommunityNotificationModel(
          id: 'notif_6',
          type: CommunityNotificationType.commentReply,
          actorName: 'Maya S.',
          actorHandle: '@maya.afterhours',
          actorAvatar: AppAssets.lanaDelRey,
          title: 'Maya S. replied to your comment',
          description: "Who's going to Live in Kathmandu?",
          timestamp: '2 days ago',
          isRead: true,
          isToday: false,
          discussionId: 'disc_4',
          discussionTitle: "Who's going to Live in Kathmandu?",
          category: 'Live music',
          community: 'VIVA Community',
          previewMessage: 'Let\'s meet up before the show at Purple Haze.',
        ),
      ];
}
