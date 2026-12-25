import 'package:flutter/foundation.dart';

/// Domain entity representing the authenticated listener's followed and
/// favourite artist Firebase UIDs.
class ArtistRelationsEntity {
  final Set<String> followedArtistIds;
  final Set<String> favouriteArtistIds;

  const ArtistRelationsEntity({
    this.followedArtistIds = const <String>{},
    this.favouriteArtistIds = const <String>{},
  });

  bool isFollowing(String artistId) =>
      followedArtistIds.contains(artistId.trim());

  bool isFavourite(String artistId) =>
      favouriteArtistIds.contains(artistId.trim());

  ArtistRelationsEntity copyWith({
    Set<String>? followedArtistIds,
    Set<String>? favouriteArtistIds,
  }) {
    return ArtistRelationsEntity(
      followedArtistIds: followedArtistIds ?? this.followedArtistIds,
      favouriteArtistIds: favouriteArtistIds ?? this.favouriteArtistIds,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ArtistRelationsEntity &&
        setEquals(other.followedArtistIds, followedArtistIds) &&
        setEquals(other.favouriteArtistIds, favouriteArtistIds);
  }

  @override
  int get hashCode => Object.hash(
        Object.hashAllUnordered(followedArtistIds),
        Object.hashAllUnordered(favouriteArtistIds),
      );
}
