import 'package:viva/core/constants/app_assets.dart';
import 'shared_song_model.dart';

/// Data model representing a shared playlist within VIVA.
class SharedPlaylistModel {
  final String id;
  final String title;
  final String curator;
  final int songCount;
  final String totalDuration;
  final String coverArt;
  final String shareUrl;
  final String sharedBy;
  final String sharedByAvatar;
  final String categoryBadge;
  final List<SharedSongModel> tracks;
  bool isSaved;

  SharedPlaylistModel({
    required this.id,
    required this.title,
    required this.curator,
    required this.songCount,
    required this.totalDuration,
    required this.coverArt,
    required this.shareUrl,
    required this.sharedBy,
    required this.sharedByAvatar,
    this.categoryBadge = 'PLAYLIST',
    required this.tracks,
    this.isSaved = false,
  });

  /// Default sample playlist matching the Figma design reference.
  static SharedPlaylistModel defaultSample() {
    return SharedPlaylistModel(
      id: 'after_hours',
      title: 'After Hours',
      curator: 'Anushka',
      songCount: 8,
      totalDuration: '29 min',
      coverArt: AppAssets.electricHeartsBg,
      shareUrl: 'viva.fm/p/after-hours',
      sharedBy: 'Anushka',
      sharedByAvatar: AppAssets.lanaDelRey,
      categoryBadge: 'PLAYLIST',
      tracks: [
        SharedSongModel(
          id: 's1',
          title: 'Midnight Dreams',
          artist: 'Luna Rae',
          releaseInfo: 'Single · 3:42',
          albumArt: AppAssets.lanaDelRey,
          duration: '3:42',
          shareUrl: 'viva.fm/s/midnight-dreams',
          sharedBy: 'Anushka',
          sharedByAvatar: AppAssets.lanaDelRey,
          description: 'Dreamy alt-pop from Luna Rae.',
        ),
        SharedSongModel(
          id: 's2',
          title: 'Neon Bloom',
          artist: 'Luna Rae',
          releaseInfo: 'Single · 3:18',
          albumArt: AppAssets.sza,
          duration: '3:18',
          shareUrl: 'viva.fm/s/neon-bloom',
          sharedBy: 'Anushka',
          sharedByAvatar: AppAssets.lanaDelRey,
          description: 'Vibrant electronic synth soundscape.',
        ),
        SharedSongModel(
          id: 's3',
          title: 'Violet Weather',
          artist: 'Luna Rae',
          releaseInfo: 'Single · 4:06',
          albumArt: AppAssets.arianaGrande,
          duration: '4:06',
          shareUrl: 'viva.fm/s/violet-weather',
          sharedBy: 'Anushka',
          sharedByAvatar: AppAssets.lanaDelRey,
          description: 'Ethereal ambient pop melody.',
        ),
        SharedSongModel(
          id: 's4',
          title: 'Electric Heart',
          artist: 'The Weeknd',
          releaseInfo: 'Album · 3:45',
          albumArt: AppAssets.theWeekend,
          duration: '3:45',
          shareUrl: 'viva.fm/s/electric-heart',
          sharedBy: 'Anushka',
          sharedByAvatar: AppAssets.lanaDelRey,
          description: 'High energy synthwave anthem.',
        ),
        SharedSongModel(
          id: 's5',
          title: 'Soft Horizon',
          artist: 'Daniel Caesar',
          releaseInfo: 'Single · 3:50',
          albumArt: AppAssets.danielCaesar,
          duration: '3:50',
          shareUrl: 'viva.fm/s/soft-horizon',
          sharedBy: 'Anushka',
          sharedByAvatar: AppAssets.lanaDelRey,
          description: 'Smooth neo-soul ballad.',
        ),
        SharedSongModel(
          id: 's6',
          title: 'Golden Hour',
          artist: 'Justin Bieber',
          releaseInfo: 'Album · 2:58',
          albumArt: AppAssets.justinBieber,
          duration: '2:58',
          shareUrl: 'viva.fm/s/golden-hour',
          sharedBy: 'Anushka',
          sharedByAvatar: AppAssets.lanaDelRey,
          description: 'Upbeat pop acoustic groove.',
        ),
        SharedSongModel(
          id: 's7',
          title: 'Ethereal Echoes',
          artist: 'Luna Rae',
          releaseInfo: 'Single · 4:12',
          albumArt: AppAssets.miraVale,
          duration: '4:12',
          shareUrl: 'viva.fm/s/ethereal-echoes',
          sharedBy: 'Anushka',
          sharedByAvatar: AppAssets.lanaDelRey,
          description: 'Atmospheric dream pop.',
        ),
        SharedSongModel(
          id: 's8',
          title: 'Midnight Rain',
          artist: 'Luna Rae',
          releaseInfo: 'Single · 3:20',
          albumArt: AppAssets.lanaDelRey,
          duration: '3:20',
          shareUrl: 'viva.fm/s/midnight-rain',
          sharedBy: 'Anushka',
          sharedByAvatar: AppAssets.lanaDelRey,
          description: 'Rainy night ambient track.',
        ),
      ],
    );
  }
}
