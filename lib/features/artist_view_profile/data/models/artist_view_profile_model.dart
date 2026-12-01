import 'package:viva/core/constants/app_assets.dart';
import 'package:viva/features/artist_view_profile/domain/entities/artist_view_profile_entity.dart';

/// Data model and static mock data provider for the Artist View Profile feature.
/// Kept separate from presentation widgets so backend/API integration can
/// replace this data source later without altering the UI layer.
class ArtistViewProfileModel extends ArtistViewProfileEntity {
  const ArtistViewProfileModel({
    required super.id,
    required super.name,
    required super.genre,
    required super.genreBadge,
    required super.followersLabel,
    required super.isVerified,
    required super.bio,
    required super.avatarAssetPath,
    required super.coverAssetPath,
    required super.popularSongs,
    required super.latestUpdates,
    required super.community,
    required super.upcomingEvents,
  });

  /// Static mock profile for Lana Del Rey used in US12 frontend demonstration.
  static const ArtistViewProfileModel lanaDelRey = ArtistViewProfileModel(
    id: 'artist_lana_del_rey',
    name: 'Lana Del Rey',
    genre: 'Alternative Pop / Indie Pop',
    genreBadge: 'ALT POP',
    followersLabel: '128K followers',
    isVerified: true,
    bio:
        'A singer-songwriter known for cinematic soundscapes, dreamy melodies and nostalgic storytelling.',
    avatarAssetPath: AppAssets.lanaDelRey,
    coverAssetPath: AppAssets.lanaDelRey,
    popularSongs: [
      ArtistSongEntity(
        id: 'song_summertime_sadness',
        title: 'Summertime Sadness',
        artistName: 'Lana Del Rey',
        albumTitle: 'Born to Die',
        popularityScore: 98,
        thumbnailAssetPath: AppAssets.lanaDelRey,
      ),
      ArtistSongEntity(
        id: 'song_young_and_beautiful',
        title: 'Young and Beautiful',
        artistName: 'Lana Del Rey',
        albumTitle: 'The Great Gatsby',
        popularityScore: 95,
        thumbnailAssetPath: AppAssets.lanaDelRey,
      ),
      ArtistSongEntity(
        id: 'song_video_games',
        title: 'Video Games',
        artistName: 'Lana Del Rey',
        albumTitle: 'Born to Die',
        popularityScore: 92,
        thumbnailAssetPath: AppAssets.lanaDelRey,
      ),
      ArtistSongEntity(
        id: 'song_born_to_die',
        title: 'Born to Die',
        artistName: 'Lana Del Rey',
        albumTitle: 'Born to Die',
        popularityScore: 89,
        thumbnailAssetPath: AppAssets.lanaDelRey,
      ),
    ],
    latestUpdates: [
      ArtistUpdateEntity(
        id: 'update_1',
        authorName: 'Lana Del Rey',
        authorAvatarPath: AppAssets.lanaDelRey,
        postedAt: '2 days ago',
        content:
            'Midnight studio sessions wrapping up — new acoustic arrangements coming soon. 💜',
        likesCount: 8412,
        commentsCount: 612,
      ),
      ArtistUpdateEntity(
        id: 'update_2',
        authorName: 'Lana Del Rey',
        authorAvatarPath: AppAssets.lanaDelRey,
        postedAt: '1 week ago',
        content:
            'Thank you for singing every word under the stars on the autumn tour. See you at the next stop.',
        likesCount: 6240,
        commentsCount: 438,
      ),
    ],
    community: ArtistCommunityEntity(
      id: 'community_lana_del_rey',
      name: 'Lana Del Rey Community',
      fansCountLabel: '24.8K fans',
    ),
    upcomingEvents: [
      ArtistEventEntity(
        id: 'event_1',
        month: 'OCT',
        day: '18',
        title: 'Lana Del Rey — Live Under the Neon Moon',
        dateTimeLabel: 'Oct 18 • 8:00 PM',
        venue: 'Madison Square Garden, New York',
        description:
            'An intimate cinematic evening featuring orchestral rearrangements of Born to Die, Young and Beautiful, and new unreleased songs.',
        ticketStatus: 'Tickets Available',
      ),
      ArtistEventEntity(
        id: 'event_2',
        month: 'NOV',
        day: '04',
        title: 'Lana Del Rey — Velvet Twilight Tour',
        dateTimeLabel: 'Nov 04 • 7:30 PM',
        venue: 'The O2 Arena, London',
        description:
            'Special live performance with string ensemble and visual stage production.',
        ticketStatus: 'Limited Seats',
      ),
    ],
  );
}
