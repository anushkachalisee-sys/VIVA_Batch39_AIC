import '../../domain/entities/discovered_artist_entity.dart';

/// Data model mapping `users/{uid}` and optional `artistProfiles/{uid}`
/// Firestore documents into [DiscoveredArtistEntity].
class DiscoveredArtistModel extends DiscoveredArtistEntity {
  const DiscoveredArtistModel({
    required super.uid,
    required super.displayName,
    super.photoUrl,
    super.bio,
    required super.genre,
    super.artistType,
    super.followersLabel = '0 followers',
    super.isFeatured = false,
  });

  /// Creates a [DiscoveredArtistModel] from Firestore document maps.
  ///
  /// Uses [uid] (the Firebase Auth UID / Firestore document ID) as the
  /// canonical artist identifier and handles missing optional fields safely.
  factory DiscoveredArtistModel.fromFirestore({
    required String uid,
    required Map<String, dynamic> userData,
    Map<String, dynamic>? artistProfileData,
  }) {
    final profile = artistProfileData ?? const <String, dynamic>{};

    final displayName = _firstNonEmptyString([
          profile['stageName'],
          profile['artistName'],
          userData['displayName'],
          userData['name'],
        ]) ??
        'Artist';

    final photoUrl = _firstNonEmptyString([
      profile['avatarUrl'],
      profile['photoUrl'],
      userData['photoUrl'],
      userData['avatarUrl'],
    ]);

    final bio = _firstNonEmptyString([
      profile['bio'],
      userData['bio'],
    ]);

    final artistType = _firstNonEmptyString([
      profile['artistType'],
      userData['artistType'],
    ]);

    final genre = _firstNonEmptyString([
          profile['genre'],
          profile['primaryGenre'],
          userData['genre'],
          artistType,
        ]) ??
        'Music Artist';

    final followersLabel = _formatFollowersLabel(
      profile['followersLabel'] ?? userData['followersLabel'],
      profile['followersCount'] ?? userData['followersCount'],
    );

    final isFeatured = _parseBool(
      profile['isFeatured'] ?? userData['isFeatured'],
    );

    return DiscoveredArtistModel(
      uid: uid,
      displayName: displayName,
      photoUrl: photoUrl,
      bio: bio,
      genre: genre,
      artistType: artistType,
      followersLabel: followersLabel,
      isFeatured: isFeatured,
    );
  }

  /// Converts this data model to a pure domain [DiscoveredArtistEntity].
  DiscoveredArtistEntity toEntity() {
    return DiscoveredArtistEntity(
      uid: uid,
      displayName: displayName,
      photoUrl: photoUrl,
      bio: bio,
      genre: genre,
      artistType: artistType,
      followersLabel: followersLabel,
      isFeatured: isFeatured,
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

  static String _formatFollowersLabel(dynamic label, dynamic count) {
    if (label is String && label.trim().isNotEmpty) {
      return label.trim();
    }
    final parsedCount = _parseInt(count);
    if (parsedCount >= 1000000) {
      final millions = parsedCount / 1000000;
      final decimals = (millions - millions.truncateToDouble()).abs() < 0.05 ? 0 : 1;
      return '${millions.toStringAsFixed(decimals)}M followers';
    }
    if (parsedCount >= 1000) {
      final thousands = parsedCount / 1000;
      final decimals = (thousands - thousands.truncateToDouble()).abs() < 0.05 ? 0 : 1;
      return '${thousands.toStringAsFixed(decimals)}K followers';
    }
    return '$parsedCount followers';
  }
}
