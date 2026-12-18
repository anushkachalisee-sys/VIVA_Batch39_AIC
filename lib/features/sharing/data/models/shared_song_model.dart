import 'package:viva/core/constants/app_assets.dart';

/// Data model representing a shared song within VIVA.
class SharedSongModel {
  final String id;
  final String title;
  final String artist;
  final String releaseInfo;
  final String albumArt;
  final String duration;
  final String shareUrl;
  final String sharedBy;
  final String sharedByAvatar;
  final String categoryBadge;
  final String description;
  final String previewDuration;
  bool isSaved;

  SharedSongModel({
    required this.id,
    required this.title,
    required this.artist,
    required this.releaseInfo,
    required this.albumArt,
    required this.duration,
    required this.shareUrl,
    required this.sharedBy,
    required this.sharedByAvatar,
    this.categoryBadge = 'SONG',
    required this.description,
    this.previewDuration = '0:30 preview',
    this.isSaved = false,
  });

  /// Default sample song matching the Figma design reference.
  static SharedSongModel defaultSample() {
    return SharedSongModel(
      id: 'midnight_dreams',
      title: 'Midnight Dreams',
      artist: 'Luna Rae',
      releaseInfo: 'Single · 3:42',
      albumArt: AppAssets.lanaDelRey,
      duration: '3:42',
      shareUrl: 'viva.fm/s/midnight-dreams',
      sharedBy: 'Anushka',
      sharedByAvatar: AppAssets.lanaDelRey,
      categoryBadge: 'SONG',
      description: 'Dreamy alt-pop from Luna Rae, made for the quiet hours after midnight.',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'artist': artist,
        'releaseInfo': releaseInfo,
        'albumArt': albumArt,
        'duration': duration,
        'shareUrl': shareUrl,
        'sharedBy': sharedBy,
        'sharedByAvatar': sharedByAvatar,
        'categoryBadge': categoryBadge,
        'description': description,
        'previewDuration': previewDuration,
        'isSaved': isSaved,
      };

  factory SharedSongModel.fromJson(Map<String, dynamic> json) => SharedSongModel(
        id: json['id'] ?? '',
        title: json['title'] ?? '',
        artist: json['artist'] ?? '',
        releaseInfo: json['releaseInfo'] ?? '',
        albumArt: json['albumArt'] ?? '',
        duration: json['duration'] ?? '',
        shareUrl: json['shareUrl'] ?? '',
        sharedBy: json['sharedBy'] ?? '',
        sharedByAvatar: json['sharedByAvatar'] ?? '',
        categoryBadge: json['categoryBadge'] ?? 'SONG',
        description: json['description'] ?? '',
        previewDuration: json['previewDuration'] ?? '0:30 preview',
        isSaved: json['isSaved'] ?? false,
      );
}
