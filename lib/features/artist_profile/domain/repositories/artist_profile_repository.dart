import 'dart:typed_data';

import '../../data/models/artist_profile_model.dart';

/// Abstract domain repository interface for US30 (Artist Profile Editing & Management).
abstract class ArtistProfileRepository {
  /// Fetches the authenticated artist profile.
  Future<ArtistProfileModel> getArtistProfile();

  /// Updates the authenticated artist profile with optional fields.
  Future<ArtistProfileModel> updateArtistProfile({
    String? displayName,
    String? username,
    bool clearUsername = false,
    String? bio,
    bool clearBio = false,
    String? location,
    bool clearLocation = false,
    String? photoUrl,
    String? stageName,
    String? genre,
    List<String>? additionalGenres,
    Map<String, dynamic>? socialLinks,
    String? coverUrl,
  });

  /// Uploads an artist avatar image to Firebase Storage and returns its download URL.
  Future<String> uploadAvatar({
    required Uint8List bytes,
    required String fileName,
  });

  /// Uploads an artist cover image to Firebase Storage and returns its download URL.
  Future<String> uploadCoverImage({
    required Uint8List bytes,
    required String fileName,
  });
}
