import '../../../../core/constants/app_assets.dart';

/// Presentation-only dashboard summary data for non-identity sections of the
/// listener profile page (stats, music taste preview, top artists,
/// achievements, communities, and upcoming events).
///
/// Core listener identity and US04 profile fields (`displayName`, `username`,
/// `bio`, `location`, `photoUrl`) live in the shared `UserEntity`.
class ListenerProfileSummary {
  final String followersCount;
  final String followingCount;
  final String matchesPercentage;
  final List<String> genreTaste;
  final List<String> artistTaste;
  final List<String> languageTaste;
  final List<TopArtistSummary> topArtists;
  final List<String> selectedMoods;
  final String defaultActiveMood;
  final List<AchievementSummary> achievements;
  final List<CommunitySummary> communities;
  final List<ProfileEventSummary> upcomingEvents;

  const ListenerProfileSummary({
    required this.followersCount,
    required this.followingCount,
    required this.matchesPercentage,
    required this.genreTaste,
    required this.artistTaste,
    required this.languageTaste,
    required this.topArtists,
    required this.selectedMoods,
    required this.defaultActiveMood,
    required this.achievements,
    required this.communities,
    required this.upcomingEvents,
  });

  static const ListenerProfileSummary defaultSummary = ListenerProfileSummary(
    followersCount: '12.8K',
    followingCount: '640',
    matchesPercentage: '86%',
    genreTaste: ['Alt Pop', 'Indie', 'R&B'],
    artistTaste: ['Luna Rae', 'Aarya K'],
    languageTaste: ['English', 'Hindi'],
    topArtists: [
      TopArtistSummary(
        name: 'Mira Vale',
        genre: 'Alt pop',
        imageUrl: AppAssets.miraVale,
      ),
      TopArtistSummary(
        name: 'Nox',
        genre: 'Indie',
        imageUrl: AppAssets.nox,
      ),
      TopArtistSummary(
        name: 'Luna Rae',
        genre: 'Dream pop',
        imageUrl: AppAssets.lunaRae,
      ),
    ],
    selectedMoods: ['Chill', 'Happy', 'Late Night'],
    defaultActiveMood: 'Chill',
    achievements: [
      AchievementSummary(title: 'Music Explorer', type: 'explorer'),
      AchievementSummary(title: 'Music Twin', type: 'twin'),
    ],
    communities: [
      CommunitySummary(
        name: 'Luna Lounge',
        membersCount: '24.8K fans',
        type: 'lounge',
      ),
      CommunitySummary(
        name: 'Indie India',
        membersCount: '8.2K members',
        type: 'indie',
      ),
    ],
    upcomingEvents: [
      ProfileEventSummary(
        title: 'Electric Hearts Tour',
        month: 'OCT',
        day: '18',
        location: 'Oct 18 · Phoenix Marketcity',
        status: 'INTERESTED',
        imageUrl: AppAssets.electricHeartsBg,
      ),
    ],
  );
}

class TopArtistSummary {
  final String name;
  final String genre;
  final String imageUrl;

  const TopArtistSummary({
    required this.name,
    required this.genre,
    required this.imageUrl,
  });
}

class AchievementSummary {
  final String title;
  final String type;

  const AchievementSummary({
    required this.title,
    required this.type,
  });
}

class CommunitySummary {
  final String name;
  final String membersCount;
  final String type;

  const CommunitySummary({
    required this.name,
    required this.membersCount,
    required this.type,
  });
}

class ProfileEventSummary {
  final String title;
  final String month;
  final String day;
  final String location;
  final String status;
  final String imageUrl;

  const ProfileEventSummary({
    required this.title,
    required this.month,
    required this.day,
    required this.location,
    required this.status,
    required this.imageUrl,
  });
}
