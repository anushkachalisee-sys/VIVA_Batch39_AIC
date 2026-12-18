import 'package:viva/core/constants/app_assets.dart';

class MusicMatchUser {
  final String id;
  final String name;
  final String handle;
  final String avatarUrl;
  final int compatibilityPercentage;
  final String subtitle;
  final String summary;
  final List<MatchArtist> sharedArtists;
  final List<String> sharedGenres;
  final List<String> sharedLanguages;
  final List<MatchMood> sharedMoods;
  final Map<String, int> compatibilityBreakdown;
  final List<String> whyYouMatch;
  final List<String> differentTastes;

  const MusicMatchUser({
    required this.id,
    required this.name,
    required this.handle,
    required this.avatarUrl,
    required this.compatibilityPercentage,
    required this.subtitle,
    required this.summary,
    required this.sharedArtists,
    required this.sharedGenres,
    required this.sharedLanguages,
    required this.sharedMoods,
    required this.compatibilityBreakdown,
    required this.whyYouMatch,
    required this.differentTastes,
  });

  static final List<MusicMatchUser> sampleUsers = [
    MusicMatchUser(
      id: '1',
      name: 'Luna Rae',
      handle: '@lunarae',
      avatarUrl: AppAssets.lanaDelRey,
      compatibilityPercentage: 87,
      subtitle: 'You and Luna Rae share similar music vibes!',
      summary: 'Your music tastes have a lot in common. You both enjoy similar artists, genres and moods.',
      sharedArtists: [
        MatchArtist(name: 'Luna Rae', genre: 'Indie Pop', imageUrl: AppAssets.lanaDelRey),
        MatchArtist(name: 'Nox', genre: 'Alternative', imageUrl: AppAssets.theWeekend),
        MatchArtist(name: 'Mira Vale', genre: 'R&B', imageUrl: AppAssets.arianaGrande),
      ],
      sharedGenres: ['Indie Pop', 'R&B', 'Alternative', 'Synth-pop'],
      sharedLanguages: ['English', 'Hindi'],
      sharedMoods: [
        MatchMood(name: 'Chill', icon: '🌙'),
        MatchMood(name: 'Happy', icon: '✨'),
        MatchMood(name: 'Late Night', icon: '🌌'),
        MatchMood(name: 'Romantic', icon: '💖'),
      ],
      compatibilityBreakdown: {
        'Favorite Artists': 90,
        'Music Genres': 85,
        'Music Mood': 92,
        'Languages': 80,
      },
      whyYouMatch: [
        'You both listen to Indie Pop and Alternative frequently.',
        'You share similar favorite artists including Lana Del Rey and The Weeknd.',
        'You both enjoy late-night listening sessions and chill music moods.',
        'You both listen to English and Hindi songs in your daily rotations.',
      ],
      differentTastes: [
        'You prefer R&B and Soul; Luna Rae prefers Indie Rock.',
        'You enjoy energetic workout playlists; Luna Rae focuses on acoustic ballads.',
      ],
    ),
    MusicMatchUser(
      id: '2',
      name: 'Nox Vance',
      handle: '@noxmusic',
      avatarUrl: AppAssets.theWeekend,
      compatibilityPercentage: 82,
      subtitle: 'Great rhythm alignment on electronic and synth tracks!',
      summary: 'You and Nox share strong affinity for nocturnal beats and modern pop production.',
      sharedArtists: [
        MatchArtist(name: 'The Weeknd', genre: 'Synth-pop', imageUrl: AppAssets.theWeekend),
        MatchArtist(name: 'Daniel Caesar', genre: 'R&B', imageUrl: AppAssets.danielCaesar),
      ],
      sharedGenres: ['Synth-pop', 'R&B', 'Electronic'],
      sharedLanguages: ['English'],
      sharedMoods: [
        MatchMood(name: 'Chill', icon: '🌙'),
        MatchMood(name: 'Late Night', icon: '🌌'),
      ],
      compatibilityBreakdown: {
        'Favorite Artists': 84,
        'Music Genres': 88,
        'Music Mood': 80,
        'Languages': 75,
      },
      whyYouMatch: [
        'High overlap in electronic and synth-pop genre preferences.',
        'Both enjoy atmospheric late-night tracks.',
      ],
      differentTastes: [
        'Nox listens more to underground electronic; you prefer mainstream pop.',
      ],
    ),
    MusicMatchUser(
      id: '3',
      name: 'Mira Vale',
      handle: '@miravale',
      avatarUrl: AppAssets.arianaGrande,
      compatibilityPercentage: 78,
      subtitle: 'Vocal harmony and acoustic matching!',
      summary: 'You both appreciate powerful vocal performances and melodic songwriting.',
      sharedArtists: [
        MatchArtist(name: 'Ariana Grande', genre: 'Pop', imageUrl: AppAssets.arianaGrande),
        MatchArtist(name: 'SZA', genre: 'R&B', imageUrl: AppAssets.sza),
      ],
      sharedGenres: ['Pop', 'R&B', 'Acoustic'],
      sharedLanguages: ['English', 'Spanish'],
      sharedMoods: [
        MatchMood(name: 'Happy', icon: '✨'),
        MatchMood(name: 'Romantic', icon: '💖'),
      ],
      compatibilityBreakdown: {
        'Favorite Artists': 75,
        'Music Genres': 80,
        'Music Mood': 78,
        'Languages': 70,
      },
      whyYouMatch: [
        'Shared passion for pop vocalists and emotional R&B tracks.',
      ],
      differentTastes: [
        'Mira listens to more Spanish pop than you do.',
      ],
    ),
  ];
}

class MatchArtist {
  final String name;
  final String genre;
  final String imageUrl;

  const MatchArtist({
    required this.name,
    required this.genre,
    required this.imageUrl,
  });
}

class MatchMood {
  final String name;
  final String icon;

  const MatchMood({
    required this.name,
    required this.icon,
  });
}
