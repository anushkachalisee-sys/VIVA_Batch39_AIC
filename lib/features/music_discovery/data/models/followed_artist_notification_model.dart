import 'package:viva/core/constants/app_assets.dart';

enum ArtistNotificationType {
  newPost,
  musicRelease,
  event,
  announcement,
}

class FollowedArtistNotificationModel {
  final String id;
  final String artistId;
  final String artistName;
  final String artistAvatar;
  final ArtistNotificationType type;
  final String title;
  final String message;
  final String timestamp;
  final String date;
  bool isRead;
  final bool isToday;
  final String? relatedContentTitle;
  final String? relatedContentSubtitle;
  final String? relatedContentImage;
  final String? actionRoute;
  final dynamic actionArguments;
  final String actionButtonText;

  FollowedArtistNotificationModel({
    required this.id,
    required this.artistId,
    required this.artistName,
    required this.artistAvatar,
    required this.type,
    required this.title,
    required this.message,
    required this.timestamp,
    required this.date,
    this.isRead = false,
    required this.isToday,
    this.relatedContentTitle,
    this.relatedContentSubtitle,
    this.relatedContentImage,
    this.actionRoute,
    this.actionArguments,
    required this.actionButtonText,
  });

  String get categoryLabel {
    switch (type) {
      case ArtistNotificationType.newPost:
        return 'NEW POST';
      case ArtistNotificationType.musicRelease:
        return 'NEW MUSIC RELEASE';
      case ArtistNotificationType.event:
        return 'UPCOMING EVENT';
      case ArtistNotificationType.announcement:
        return 'ANNOUNCEMENT';
    }
  }

  static List<FollowedArtistNotificationModel> sampleNotifications = [
    FollowedArtistNotificationModel(
      id: 'artist_notif_1',
      artistId: '1',
      artistName: 'Luna Rae',
      artistAvatar: AppAssets.lanaDelRey,
      type: ArtistNotificationType.musicRelease,
      title: 'New Single Release',
      message:
          'Luna Rae just dropped a brand new single "Midnight Dreams (Acoustic)". Listen now on VIVA!',
      timestamp: '5 min ago',
      date: 'Today, 2:45 PM',
      isRead: false,
      isToday: true,
      relatedContentTitle: 'Midnight Dreams (Acoustic)',
      relatedContentSubtitle: 'Single • 3 min 42 sec • Acoustic Pop',
      relatedContentImage: AppAssets.lanaDelRey,
      actionButtonText: 'Listen Now',
      actionRoute: '/artist-profile',
    ),
    FollowedArtistNotificationModel(
      id: 'artist_notif_2',
      artistId: '2',
      artistName: 'The Weeknd',
      artistAvatar: AppAssets.theWeekend,
      type: ArtistNotificationType.event,
      title: 'Upcoming Concert Alert',
      message:
          'The Weeknd announced a live performance: "After Hours Live in Kathmandu". Reserve your tickets now!',
      timestamp: '1 hour ago',
      date: 'Today, 1:30 PM',
      isRead: false,
      isToday: true,
      relatedContentTitle: 'After Hours Live in Kathmandu',
      relatedContentSubtitle: 'Hyatt Regency Ground • Nov 15, 2025 • 7:00 PM',
      relatedContentImage: AppAssets.theWeekend,
      actionButtonText: 'View Event',
      actionRoute: '/upcoming-events',
    ),
    FollowedArtistNotificationModel(
      id: 'artist_notif_3',
      artistId: '3',
      artistName: 'Ariana Grande',
      artistAvatar: AppAssets.arianaGrande,
      type: ArtistNotificationType.newPost,
      title: 'New Studio Update',
      message:
          'Ariana Grande shared a new update: "Studio session vibes late night ✨ Exciting things coming soon!"',
      timestamp: '3 hours ago',
      date: 'Today, 11:15 AM',
      isRead: false,
      isToday: true,
      relatedContentTitle: 'Studio Session Vlog & Teaser',
      relatedContentSubtitle: 'Community Post • 1.2k Comments • 14.5k Likes',
      relatedContentImage: AppAssets.arianaGrande,
      actionButtonText: 'View Post',
      actionRoute: '/user-community',
    ),
    FollowedArtistNotificationModel(
      id: 'artist_notif_4',
      artistId: '4',
      artistName: 'SZA',
      artistAvatar: AppAssets.sza,
      type: ArtistNotificationType.announcement,
      title: 'Album Release Announcement',
      message:
          'SZA officially announced her upcoming studio album release date and tracklist drop on VIVA!',
      timestamp: 'Yesterday',
      date: 'Oct 23, 2025 at 6:00 PM',
      isRead: true,
      isToday: false,
      relatedContentTitle: 'S3 Studio Album & Tracklist',
      relatedContentSubtitle: 'Official Announcement • VIVA Studio',
      relatedContentImage: AppAssets.sza,
      actionButtonText: 'View Announcement',
      actionRoute: '/artist-profile',
    ),
    FollowedArtistNotificationModel(
      id: 'artist_notif_5',
      artistId: '5',
      artistName: 'Daniel Caesar',
      artistAvatar: AppAssets.danielCaesar,
      type: ArtistNotificationType.musicRelease,
      title: 'New EP Released',
      message:
          'Daniel Caesar released a brand new 5-track EP "Serenade & Solitude". Stream it now.',
      timestamp: '2 days ago',
      date: 'Oct 22, 2025 at 8:00 PM',
      isRead: true,
      isToday: false,
      relatedContentTitle: 'Serenade & Solitude EP',
      relatedContentSubtitle: '5 Tracks • R&B / Soul',
      relatedContentImage: AppAssets.danielCaesar,
      actionButtonText: 'Listen Now',
      actionRoute: '/artist-profile',
    ),
    FollowedArtistNotificationModel(
      id: 'artist_notif_6',
      artistId: '6',
      artistName: 'Justin Bieber',
      artistAvatar: AppAssets.justinBieber,
      type: ArtistNotificationType.event,
      title: 'World Tour Fan Pre-Sale',
      message:
          'Justin Bieber added new tour dates for the Asia Pacific leg. Pre-sale is now open for followers!',
      timestamp: '3 days ago',
      date: 'Oct 21, 2025 at 10:00 AM',
      isRead: true,
      isToday: false,
      relatedContentTitle: 'Justice Asia Tour 2025',
      relatedContentSubtitle: 'World Tour • Fan Pre-Sale Access Open',
      relatedContentImage: AppAssets.justinBieber,
      actionButtonText: 'View Event',
      actionRoute: '/upcoming-events',
    ),
  ];
}
