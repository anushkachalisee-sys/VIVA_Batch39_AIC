import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:viva/core/constants/app_assets.dart';
import 'package:viva/features/artist_dashboard/data/artist_post_model.dart';
import 'package:viva/features/artist_view_profile/domain/entities/artist_view_profile_entity.dart';

/// Data model for the Artist View Profile feature supporting Cloud Firestore
/// document mapping while preserving the static mock profile for tests.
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

  /// Maps Firestore documents (`users/{uid}`, `artistProfiles/{uid}`, and
  /// optional related collections) into an [ArtistViewProfileModel].
  factory ArtistViewProfileModel.fromFirestore({
    required String artistId,
    Map<String, dynamic>? userData,
    Map<String, dynamic>? artistProfileData,
    List<ArtistSongEntity> popularSongs = const [],
    List<ArtistUpdateEntity> latestUpdates = const [],
    ArtistCommunityEntity? community,
    List<ArtistEventEntity> upcomingEvents = const [],
  }) {
    final user = userData ?? const <String, dynamic>{};
    final profile = artistProfileData ?? const <String, dynamic>{};

    final name = _firstNonEmptyString([
          profile['stageName'],
          profile['artistName'],
          profile['name'],
          user['displayName'],
          user['name'],
        ]) ??
        'Artist';

    final genre = _firstNonEmptyString([
          profile['genre'],
          profile['primaryGenre'],
          user['genre'],
        ]) ??
        'Music Artist';

    final genreBadge = _firstNonEmptyString([
          profile['genreBadge'],
        ]) ??
        _deriveGenreBadge(genre);

    final followersLabel = _formatFollowersLabel(
      profile['followersLabel'] ?? user['followersLabel'],
      profile['followersCount'] ?? user['followersCount'],
    );

    final isVerified = _parseBool(
      profile['isVerified'] ?? user['isVerified'],
    );

    final bio = _firstNonEmptyString([
          profile['bio'],
          user['bio'],
        ]) ??
        'No artist biography available yet.';

    final avatarPath = _firstNonEmptyString([
          profile['avatarUrl'],
          profile['photoUrl'],
          profile['avatarAssetPath'],
          user['photoUrl'],
          user['avatarUrl'],
        ]) ??
        '';

    final coverPath = _firstNonEmptyString([
          profile['coverUrl'],
          profile['coverImageUrl'],
          profile['coverAssetPath'],
          avatarPath,
        ]) ??
        '';

    final resolvedCommunity = community ??
        ArtistCommunityEntity(
          id: '',
          name: '$name Community',
          fansCountLabel: '0 fans',
        );

    return ArtistViewProfileModel(
      id: artistId,
      name: name,
      genre: genre,
      genreBadge: genreBadge,
      followersLabel: followersLabel,
      isVerified: isVerified,
      bio: bio,
      avatarAssetPath: avatarPath,
      coverAssetPath: coverPath,
      popularSongs: popularSongs,
      latestUpdates: latestUpdates,
      community: resolvedCommunity,
      upcomingEvents: upcomingEvents,
    );
  }

  /// Maps a Firestore `songs` document into an [ArtistSongEntity].
  static ArtistSongEntity songFromMap(
    Map<String, dynamic> map, {
    required String documentId,
    required String fallbackArtistName,
    String fallbackThumbnailPath = '',
  }) {
    return ArtistSongEntity(
      id: documentId,
      title: _firstNonEmptyString([map['title'], map['name']]) ?? 'Untitled',
      artistName: _firstNonEmptyString([
            map['artistName'],
            map['artist'],
          ]) ??
          fallbackArtistName,
      albumTitle: _firstNonEmptyString([
            map['albumTitle'],
            map['album'],
          ]) ??
          'Single',
      popularityScore: _parseInt(
        map['popularityScore'] ?? map['popularity'] ?? map['playsCount'],
      ),
      thumbnailAssetPath: _firstNonEmptyString([
            map['thumbnailUrl'],
            map['artworkUrl'],
            map['coverUrl'],
            map['thumbnailAssetPath'],
          ]) ??
          fallbackThumbnailPath,
    );
  }

  /// Maps an [ArtistPostModel] from `artist_posts/{postId}` into an [ArtistUpdateEntity].
  static ArtistUpdateEntity fromArtistPostModel(
    ArtistPostModel post, {
    required String fallbackAuthorName,
    String fallbackAvatarPath = '',
    Map<String, dynamic>? rawData,
  }) {
    final displayTime = post.publishedAt ?? post.createdAt;
    final authorName =
        (post.artistName != null && post.artistName!.trim().isNotEmpty)
            ? post.artistName!.trim()
            : fallbackAuthorName;
    final avatarPath = (post.artistAvatarUrl != null &&
            post.artistAvatarUrl!.trim().isNotEmpty)
        ? post.artistAvatarUrl!.trim()
        : fallbackAvatarPath;

    return ArtistUpdateEntity(
      id: post.postId,
      authorName: authorName,
      authorAvatarPath: avatarPath,
      postedAt: _formatRelativeTime(displayTime),
      content: post.content,
      likesCount: _parseInt(rawData?['likesCount'] ?? rawData?['likes']),
      commentsCount: _parseInt(rawData?['commentsCount'] ?? rawData?['comments']),
    );
  }

  /// Filters out draft [ArtistPostModel]s, sorts published posts by
  /// `publishedAt` descending (falling back to `createdAt`), and maps them
  /// to [ArtistUpdateEntity] items.
  static List<ArtistUpdateEntity> mapPublishedArtistPosts(
    Iterable<({ArtistPostModel post, Map<String, dynamic> rawData})> items, {
    required String fallbackAuthorName,
    String fallbackAvatarPath = '',
  }) {
    final published = items.where((item) => !item.post.isDraft).toList()
      ..sort((a, b) {
        final aDate = a.post.publishedAt ?? a.post.createdAt;
        final bDate = b.post.publishedAt ?? b.post.createdAt;
        return bDate.compareTo(aDate);
      });

    return published
        .map(
          (item) => fromArtistPostModel(
            item.post,
            fallbackAuthorName: fallbackAuthorName,
            fallbackAvatarPath: fallbackAvatarPath,
            rawData: item.rawData,
          ),
        )
        .toList();
  }

  /// Maps a Firestore `artist_posts` document into an [ArtistUpdateEntity].
  static ArtistUpdateEntity updateFromMap(
    Map<String, dynamic> map, {
    required String documentId,
    required String fallbackAuthorName,
    String fallbackAvatarPath = '',
  }) {
    final displayDate = _parseDateTime(
      map['publishedAt'] ?? map['createdAt'] ?? map['postedAt'],
    );
    final postedAtLabel = _firstNonEmptyString([
          map['postedAtLabel'],
          if (map['postedAt'] is String) map['postedAt'] as String?,
        ]) ??
        (displayDate != null ? _formatRelativeTime(displayDate) : 'Recently');

    final resolvedId = _firstNonEmptyString([
          documentId,
          map['postId'],
        ]) ??
        '';

    return ArtistUpdateEntity(
      id: resolvedId,
      authorName: _firstNonEmptyString([
            map['artistName'],
            map['authorName'],
          ]) ??
          fallbackAuthorName,
      authorAvatarPath: _firstNonEmptyString([
            map['artistAvatarUrl'],
            map['authorAvatarUrl'],
            map['authorAvatarPath'],
            map['avatarUrl'],
          ]) ??
          fallbackAvatarPath,
      postedAt: postedAtLabel,
      content: _firstNonEmptyString([
            map['content'],
            map['caption'],
            map['text'],
            map['body'],
          ]) ??
          '',
      likesCount: _parseInt(map['likesCount'] ?? map['likes']),
      commentsCount: _parseInt(map['commentsCount'] ?? map['comments']),
    );
  }

  /// Maps a Firestore `communities` document into an [ArtistCommunityEntity].
  static ArtistCommunityEntity communityFromMap(
    Map<String, dynamic> map, {
    required String documentId,
    required String fallbackArtistName,
  }) {
    final name = _firstNonEmptyString([
          map['name'],
          map['title'],
        ]) ??
        '$fallbackArtistName Community';
    final fansCountLabel = _firstNonEmptyString([
          map['fansCountLabel'],
          map['membersLabel'],
        ]) ??
        _formatFansLabel(_parseInt(map['fansCount'] ?? map['membersCount']));

    return ArtistCommunityEntity(
      id: documentId,
      name: name,
      fansCountLabel: fansCountLabel,
    );
  }

  /// Maps a Firestore `events` document into an [ArtistEventEntity].
  static ArtistEventEntity eventFromMap(
    Map<String, dynamic> map, {
    required String documentId,
  }) {
    final eventDate = _parseDateTime(map['date'] ?? map['eventDate'] ?? map['startTime']);

    final month = _firstNonEmptyString([map['month']]) ??
        (eventDate != null ? _monthAbbreviation(eventDate.month) : 'TBA');
    final day = _firstNonEmptyString([map['day']]) ??
        (eventDate != null ? eventDate.day.toString().padLeft(2, '0') : '--');

    final dateTimeLabel = _firstNonEmptyString([
          map['dateTimeLabel'],
          map['timeLabel'],
        ]) ??
        (eventDate != null
            ? '${_monthTitleCase(eventDate.month)} ${eventDate.day.toString().padLeft(2, '0')}'
            : 'Date TBA');

    return ArtistEventEntity(
      id: documentId,
      month: month,
      day: day,
      title: _firstNonEmptyString([map['title'], map['name']]) ?? 'Live Event',
      dateTimeLabel: dateTimeLabel,
      venue: _firstNonEmptyString([
            map['venue'],
            map['location'],
          ]) ??
          'Venue TBA',
      description: _firstNonEmptyString([map['description']]) ?? '',
      ticketStatus: _firstNonEmptyString([
            map['ticketStatus'],
            map['status'],
          ]) ??
          'Tickets Available',
    );
  }

  /// Converts this data model to a pure domain [ArtistViewProfileEntity].
  ArtistViewProfileEntity toEntity() {
    return ArtistViewProfileEntity(
      id: id,
      name: name,
      genre: genre,
      genreBadge: genreBadge,
      followersLabel: followersLabel,
      isVerified: isVerified,
      bio: bio,
      avatarAssetPath: avatarAssetPath,
      coverAssetPath: coverAssetPath,
      popularSongs: popularSongs,
      latestUpdates: latestUpdates,
      community: community,
      upcomingEvents: upcomingEvents,
    );
  }

  static String? _firstNonEmptyString(List<dynamic> candidates) {
    for (final candidate in candidates) {
      if (candidate is String && candidate.trim().isNotEmpty) {
        return candidate.trim();
      }
    }
    return null;
  }

  static bool _parseBool(dynamic value) {
    if (value is bool) return value;
    if (value is String) return value.toLowerCase() == 'true';
    return false;
  }

  static int _parseInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value.trim()) ?? 0;
    return 0;
  }

  static DateTime? _parseDateTime(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value);
    return null;
  }

  static String _deriveGenreBadge(String genre) {
    final firstSegment = genre.split('/').first.trim();
    if (firstSegment.isEmpty) return 'ARTIST';
    return firstSegment.toUpperCase();
  }

  static String _formatFollowersLabel(dynamic label, dynamic count) {
    if (label is String && label.trim().isNotEmpty) {
      return label.trim();
    }
    final parsedCount = _parseInt(count);
    return '${_formatCompactNumber(parsedCount)} followers';
  }

  static String _formatFansLabel(int count) {
    return '${_formatCompactNumber(count)} fans';
  }

  static String _formatCompactNumber(int count) {
    if (count >= 1000000) {
      final millions = count / 1000000;
      final decimals = (millions * 10).round() % 10 == 0 ? 0 : 1;
      return '${millions.toStringAsFixed(decimals)}M';
    }
    if (count >= 1000) {
      final thousands = count / 1000;
      final decimals = (thousands * 10).round() % 10 == 0 ? 0 : 1;
      return '${thousands.toStringAsFixed(decimals)}K';
    }
    return '$count';
  }

  static String _formatRelativeTime(DateTime date) {
    final diff = DateTime.now().difference(date);
    if (diff.inDays >= 7) {
      final weeks = diff.inDays ~/ 7;
      return '$weeks ${weeks == 1 ? 'week' : 'weeks'} ago';
    }
    if (diff.inDays >= 1) {
      return '${diff.inDays} ${diff.inDays == 1 ? 'day' : 'days'} ago';
    }
    if (diff.inHours >= 1) {
      return '${diff.inHours}h ago';
    }
    if (diff.inMinutes >= 1) {
      return '${diff.inMinutes}m ago';
    }
    return 'Just now';
  }

  static String _monthAbbreviation(int month) {
    const months = [
      'JAN',
      'FEB',
      'MAR',
      'APR',
      'MAY',
      'JUN',
      'JUL',
      'AUG',
      'SEP',
      'OCT',
      'NOV',
      'DEC',
    ];
    if (month < 1 || month > 12) return 'TBA';
    return months[month - 1];
  }

  static String _monthTitleCase(int month) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    if (month < 1 || month > 12) return '';
    return months[month - 1];
  }

  /// Static mock profile for Lana Del Rey used in US12 widget tests.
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
