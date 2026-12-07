/// Domain entity representing an artist's public profile and updates.
class ArtistViewProfileEntity {
  final String id;
  final String name;
  final String genre;
  final String genreBadge;
  final String followersLabel;
  final bool isVerified;
  final String bio;
  final String avatarAssetPath;
  final String coverAssetPath;
  final List<ArtistSongEntity> popularSongs;
  final List<ArtistUpdateEntity> latestUpdates;
  final ArtistCommunityEntity community;
  final List<ArtistEventEntity> upcomingEvents;

  const ArtistViewProfileEntity({
    required this.id,
    required this.name,
    required this.genre,
    required this.genreBadge,
    required this.followersLabel,
    required this.isVerified,
    required this.bio,
    required this.avatarAssetPath,
    required this.coverAssetPath,
    required this.popularSongs,
    required this.latestUpdates,
    required this.community,
    required this.upcomingEvents,
  });
}

/// Domain entity representing a popular track by an artist.
class ArtistSongEntity {
  final String id;
  final String title;
  final String artistName;
  final String albumTitle;
  final int popularityScore;
  final String thumbnailAssetPath;

  const ArtistSongEntity({
    required this.id,
    required this.title,
    required this.artistName,
    required this.albumTitle,
    required this.popularityScore,
    required this.thumbnailAssetPath,
  });
}

/// Domain entity representing a status update posted by an artist.
class ArtistUpdateEntity {
  final String id;
  final String authorName;
  final String authorAvatarPath;
  final String postedAt;
  final String content;
  final int likesCount;
  final int commentsCount;

  const ArtistUpdateEntity({
    required this.id,
    required this.authorName,
    required this.authorAvatarPath,
    required this.postedAt,
    required this.content,
    required this.likesCount,
    required this.commentsCount,
  });
}

/// Domain entity representing an artist's fan community.
class ArtistCommunityEntity {
  final String id;
  final String name;
  final String fansCountLabel;

  const ArtistCommunityEntity({
    required this.id,
    required this.name,
    required this.fansCountLabel,
  });
}

/// Domain entity representing an upcoming live event for an artist.
class ArtistEventEntity {
  final String id;
  final String month;
  final String day;
  final String title;
  final String dateTimeLabel;
  final String venue;
  final String description;
  final String ticketStatus;

  const ArtistEventEntity({
    required this.id,
    required this.month,
    required this.day,
    required this.title,
    required this.dateTimeLabel,
    required this.venue,
    required this.description,
    required this.ticketStatus,
  });
}
