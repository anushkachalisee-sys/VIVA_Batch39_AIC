/// Data model representing an editable artist profile for US30,
/// combining data from `users/{uid}` and `artistProfiles/{uid}`.
class ArtistProfileModel {
  static const Object _unset = Object();

  final String uid;
  final String displayName;
  final String? username;
  final String? bio;
  final String? location;
  final String? photoUrl;
  final String? stageName;
  final String? genre;
  final List<String> additionalGenres;
  final Map<String, dynamic> socialLinks;
  final String? coverUrl;

  const ArtistProfileModel({
    required this.uid,
    required this.displayName,
    this.username,
    this.bio,
    this.location,
    this.photoUrl,
    this.stageName,
    this.genre,
    List<String>? additionalGenres,
    Map<String, dynamic>? socialLinks,
    this.coverUrl,
  })  : additionalGenres = additionalGenres ?? const [],
        socialLinks = socialLinks ?? const {};

  /// Creates an [ArtistProfileModel] by combining Firestore documents
  /// `users/{uid}` ([userData]) and `artistProfiles/{uid}` ([profileData]).
  factory ArtistProfileModel.fromFirestore({
    required String uid,
    Map<String, dynamic>? userData,
    Map<String, dynamic>? profileData,
  }) {
    final user = userData ?? const <String, dynamic>{};
    final profile = profileData ?? const <String, dynamic>{};

    final displayName = _parseString([
          user['displayName'],
          user['name'],
          profile['stageName'],
          profile['artistName'],
        ]) ??
        'Artist';

    final username = _parseOptionalString([
      user['username'],
      profile['username'],
    ]);

    final bio = _parseOptionalString([
      profile['bio'],
      user['bio'],
    ]);

    final location = _parseOptionalString([
      user['location'],
      profile['location'],
    ]);

    final photoUrl = _parseOptionalString([
      profile['avatarUrl'],
      profile['photoUrl'],
      profile['avatarAssetPath'],
      user['photoUrl'],
      user['avatarUrl'],
    ]);

    final stageName = _parseOptionalString([
      profile['stageName'],
      profile['artistName'],
      displayName,
    ]);

    final genre = _parseOptionalString([
      profile['genre'],
      profile['primaryGenre'],
      user['genre'],
    ]) ?? 'Pop';

    final additionalGenres = _parseStringList([
      profile['additionalGenres'],
      profile['genres'],
      user['additionalGenres'],
    ]);

    final socialLinks = _parseMap([
      profile['socialLinks'],
      user['socialLinks'],
    ]);

    final coverUrl = _parseOptionalString([
      profile['coverUrl'],
      profile['coverImageUrl'],
      profile['coverAssetPath'],
      photoUrl,
    ]);

    return ArtistProfileModel(
      uid: uid,
      displayName: displayName,
      username: username,
      bio: bio,
      location: location,
      photoUrl: photoUrl,
      stageName: stageName,
      genre: genre,
      additionalGenres: additionalGenres,
      socialLinks: socialLinks,
      coverUrl: coverUrl,
    );
  }

  /// Serializes this model into a Firestore map payload.
  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'displayName': displayName,
      'username': username,
      'bio': bio,
      'location': location,
      'photoUrl': photoUrl,
      'stageName': stageName,
      'genre': genre,
      'additionalGenres': additionalGenres,
      'socialLinks': socialLinks,
      'coverUrl': coverUrl,
    };
  }

  Map<String, dynamic> toFirestore() => toMap();

  /// Creates a copy of this [ArtistProfileModel] with optional updated fields.
  ArtistProfileModel copyWith({
    String? uid,
    String? displayName,
    Object? username = _unset,
    Object? bio = _unset,
    Object? location = _unset,
    Object? photoUrl = _unset,
    Object? stageName = _unset,
    Object? genre = _unset,
    List<String>? additionalGenres,
    Map<String, dynamic>? socialLinks,
    Object? coverUrl = _unset,
  }) {
    return ArtistProfileModel(
      uid: uid ?? this.uid,
      displayName: displayName ?? this.displayName,
      username: identical(username, _unset) ? this.username : username as String?,
      bio: identical(bio, _unset) ? this.bio : bio as String?,
      location: identical(location, _unset) ? this.location : location as String?,
      photoUrl: identical(photoUrl, _unset) ? this.photoUrl : photoUrl as String?,
      stageName: identical(stageName, _unset) ? this.stageName : stageName as String?,
      genre: identical(genre, _unset) ? this.genre : genre as String?,
      additionalGenres: additionalGenres ?? this.additionalGenres,
      socialLinks: socialLinks ?? this.socialLinks,
      coverUrl: identical(coverUrl, _unset) ? this.coverUrl : coverUrl as String?,
    );
  }

  static String? _parseString(List<dynamic> candidates) {
    for (final candidate in candidates) {
      if (candidate is String && candidate.trim().isNotEmpty) {
        return candidate.trim();
      }
    }
    return null;
  }

  static String? _parseOptionalString(List<dynamic> candidates) {
    for (final candidate in candidates) {
      if (candidate is String && candidate.trim().isNotEmpty) {
        return candidate.trim();
      }
    }
    return null;
  }

  static List<String> _parseStringList(List<dynamic> candidates) {
    for (final candidate in candidates) {
      if (candidate is List) {
        return candidate.map((e) => e.toString().trim()).where((e) => e.isNotEmpty).toList();
      }
    }
    return const [];
  }

  static Map<String, dynamic> _parseMap(List<dynamic> candidates) {
    for (final candidate in candidates) {
      if (candidate is Map) {
        return candidate.map((key, value) => MapEntry(key.toString(), value));
      }
    }
    return const {};
  }
}
