import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/search_result_entity.dart';

/// Data-layer model extending [SearchResultEntity] with Cloud Firestore
/// mapping for artists (`users` + `artistProfiles`), `communities`, and `events`.
class SearchResultModel extends SearchResultEntity {
  const SearchResultModel({
    required super.id,
    required super.title,
    super.subtitle,
    required super.category,
    super.imageUrl,
    super.tags,
    super.popularity,
    super.createdAt,
    super.eventDate,
    super.isVerified,
    super.genre,
    super.location,
  });

  /// Maps `users/{uid}` and optional `artistProfiles/{uid}` into a
  /// [SearchResultModel], reusing the field conventions of
  /// `DiscoveredArtistModel` and `ArtistViewProfileModel`.
  factory SearchResultModel.fromArtistFirestore({
    required String uid,
    required Map<String, dynamic> userData,
    Map<String, dynamic>? artistProfileData,
  }) {
    final profile = artistProfileData ?? const <String, dynamic>{};

    final displayName = _firstNonEmptyString([
          profile['stageName'],
          profile['artistName'],
          profile['name'],
          userData['displayName'],
          userData['name'],
        ]) ??
        'Artist';

    final genre = _firstNonEmptyString([
      profile['genre'],
      profile['primaryGenre'],
      userData['genre'],
      profile['artistType'],
      userData['artistType'],
    ]);

    final followersLabel = _formatCountLabel(
      label: profile['followersLabel'] ?? userData['followersLabel'],
      count: profile['followersCount'] ?? userData['followersCount'],
      singular: 'follower',
      plural: 'followers',
    );

    final subtitleParts = <String>[
      ?followersLabel,
      ?genre,
    ];

    final imageUrl = _firstNonEmptyString([
      profile['avatarUrl'],
      profile['photoUrl'],
      profile['avatarAssetPath'],
      userData['photoUrl'],
      userData['avatarUrl'],
    ]);

    final isVerified = _parseBool(
      profile['isVerified'] ?? userData['isVerified'],
    );
    final isFeatured = _parseBool(
      profile['isFeatured'] ?? userData['isFeatured'],
    );
    final isTrending = _parseBool(
      profile['isTrending'] ?? userData['isTrending'],
    );

    final popularity = _parseInt(
      profile['popularity'] ??
          profile['followersCount'] ??
          userData['followersCount'],
    );

    final createdAt = _parseDateTime(
      profile['createdAt'] ?? userData['createdAt'],
    );

    final location = _firstNonEmptyString([
      profile['location'],
      userData['location'],
    ]);

    final tags = <String>{
      ..._parseTags(profile['tags'] ?? userData['tags']),
      ..._parseTags(profile['genres'] ?? userData['genres']),
      ?genre,
      if (isVerified) 'Verified Only',
      if (isFeatured || isTrending) 'Trending',
    }.toList();

    return SearchResultModel(
      id: uid,
      title: displayName,
      subtitle: subtitleParts.isEmpty ? null : subtitleParts.join(' • '),
      category: SearchResultCategory.artist,
      imageUrl: imageUrl,
      tags: tags,
      popularity: popularity,
      createdAt: createdAt,
      isVerified: isVerified,
      genre: genre,
      location: location,
    );
  }

  /// Maps a Firestore `communities/{docId}` document into a
  /// [SearchResultModel], reusing `ArtistViewProfileModel.communityFromMap`
  /// field conventions.
  factory SearchResultModel.fromCommunityFirestore({
    required String documentId,
    required Map<String, dynamic> data,
  }) {
    final name = _firstNonEmptyString([
          data['name'],
          data['title'],
        ]) ??
        'Community';

    final fansCountLabel = _formatCountLabel(
      label: data['fansCountLabel'] ?? data['membersLabel'],
      count: data['fansCount'] ?? data['membersCount'],
      singular: 'member',
      plural: 'members',
    );

    final description = _firstNonEmptyString([
      data['description'],
      data['subtitle'],
    ]);

    final subtitleParts = <String>[
      ?fansCountLabel,
      ?description,
    ];

    final imageUrl = _firstNonEmptyString([
      data['imageUrl'],
      data['avatarUrl'],
      data['coverUrl'],
    ]);

    final genre = _firstNonEmptyString([
      data['genre'],
      data['category'],
    ]);

    final isVerified = _parseBool(data['isVerified']);
    final isTrending = _parseBool(data['isTrending'] ?? data['isFeatured']);

    final popularity = _parseInt(
      data['popularity'] ?? data['membersCount'] ?? data['fansCount'],
    );

    final createdAt = _parseDateTime(data['createdAt'] ?? data['updatedAt']);

    final tags = <String>{
      ..._parseTags(data['tags']),
      ?genre,
      if (isVerified) 'Verified Only',
      if (isTrending) 'Trending',
    }.toList();

    return SearchResultModel(
      id: documentId,
      title: name,
      subtitle: subtitleParts.isEmpty ? null : subtitleParts.join(' • '),
      category: SearchResultCategory.community,
      imageUrl: imageUrl,
      tags: tags,
      popularity: popularity,
      createdAt: createdAt,
      isVerified: isVerified,
      genre: genre,
    );
  }

  /// Maps a Firestore `events/{docId}` document into a [SearchResultModel],
  /// reusing `ArtistViewProfileModel.eventFromMap` field conventions.
  factory SearchResultModel.fromEventFirestore({
    required String documentId,
    required Map<String, dynamic> data,
  }) {
    final title = _firstNonEmptyString([
          data['title'],
          data['name'],
          data['eventName'],
        ]) ??
        'Live Event';

    final eventDate = _parseDateTime(
      data['date'] ?? data['eventDate'] ?? data['startTime'],
    );

    final dateLabel = _firstNonEmptyString([
      data['dateTimeLabel'],
      data['timeLabel'],
    ]);

    final venue = _firstNonEmptyString([
      data['venue'],
      data['location'],
    ]);

    final subtitleParts = <String>[
      ?dateLabel,
      ?venue,
    ];

    final imageUrl = _firstNonEmptyString([
      data['imageUrl'],
      data['eventImage'],
      data['coverUrl'],
    ]);

    final genre = _firstNonEmptyString([
      data['genre'],
      data['category'],
    ]);

    final isVerified = _parseBool(data['isVerified']);
    final isTrending = _parseBool(data['isTrending'] ?? data['isFeatured']);

    final popularity = _parseInt(
      data['popularity'] ?? data['attendeesCount'] ?? data['interestedCount'],
    );

    final createdAt = _parseDateTime(data['createdAt']);

    final tags = <String>{
      ..._parseTags(data['tags']),
      ?genre,
      if (isVerified) 'Verified Only',
      if (isTrending) 'Trending',
    }.toList();

    return SearchResultModel(
      id: documentId,
      title: title,
      subtitle: subtitleParts.isEmpty ? null : subtitleParts.join(' • '),
      category: SearchResultCategory.event,
      imageUrl: imageUrl,
      tags: tags,
      popularity: popularity,
      createdAt: createdAt,
      eventDate: eventDate,
      isVerified: isVerified,
      genre: genre,
      location: venue,
    );
  }

  /// Converts this data model to a pure domain [SearchResultEntity].
  SearchResultEntity toEntity() {
    return SearchResultEntity(
      id: id,
      title: title,
      subtitle: subtitle,
      category: category,
      imageUrl: imageUrl,
      tags: tags,
      popularity: popularity,
      createdAt: createdAt,
      eventDate: eventDate,
      isVerified: isVerified,
      genre: genre,
      location: location,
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

  static List<String> _parseTags(dynamic value) {
    if (value is Iterable) {
      return value
          .whereType<String>()
          .map((tag) => tag.trim())
          .where((tag) => tag.isNotEmpty)
          .toList();
    }
    return const <String>[];
  }

  static String? _formatCountLabel({
    required dynamic label,
    required dynamic count,
    required String singular,
    required String plural,
  }) {
    if (label is String && label.trim().isNotEmpty) {
      return label.trim();
    }
    if (count == null) {
      return null;
    }
    final parsed = _parseInt(count);
    final unit = parsed == 1 ? singular : plural;
    if (parsed >= 1000000) {
      final m = parsed / 1000000;
      final d = (m * 10).round() % 10 == 0 ? 0 : 1;
      return '${m.toStringAsFixed(d)}M $unit';
    }
    if (parsed >= 1000) {
      final k = parsed / 1000;
      final d = (k * 10).round() % 10 == 0 ? 0 : 1;
      return '${k.toStringAsFixed(d)}K $unit';
    }
    return '$parsed $unit';
  }
}
