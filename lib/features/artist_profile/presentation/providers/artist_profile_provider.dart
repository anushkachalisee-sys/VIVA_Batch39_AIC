import 'package:flutter/foundation.dart';

import '../../../../core/errors/failures.dart';
import '../../data/models/artist_profile_model.dart';
import '../../domain/repositories/artist_profile_repository.dart';

/// Presentation state management for US30 (Artist Profile Editing & Management).
/// Extends [ChangeNotifier] to update UI screens when profile loading, saving,
/// or image uploading state/data changes.
class ArtistProfileProvider extends ChangeNotifier {
  final ArtistProfileRepository repository;

  ArtistProfileProvider({required this.repository});

  bool _isLoading = false;
  bool _isSaving = false;
  bool _isUploadingAvatar = false;
  bool _isUploadingCover = false;
  String? _errorMessage;
  String? _successMessage;
  ArtistProfileModel? _artistProfile;
  bool _isDisposed = false;

  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  bool get isUploadingAvatar => _isUploadingAvatar;
  bool get isUploadingCover => _isUploadingCover;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;
  ArtistProfileModel? get artistProfile => _artistProfile;

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }

  @override
  void notifyListeners() {
    if (!_isDisposed) {
      super.notifyListeners();
    }
  }

  /// Clears any active error or success message.
  void clearMessages() {
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }

  /// Fetches the authenticated artist profile from the repository.
  Future<void> fetchArtistProfile() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _artistProfile = await repository.getArtistProfile();
    } on Failure catch (f) {
      _errorMessage = f.message;
    } catch (e) {
      _errorMessage = 'An unexpected error occurred: ${e.toString()}';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Updates the artist's profile across `users/{uid}` and `artistProfiles/{uid}`.
  Future<bool> updateArtistProfile({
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
  }) async {
    _isSaving = true;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();

    try {
      final updatedProfile = await repository.updateArtistProfile(
        displayName: displayName,
        username: username,
        clearUsername: clearUsername,
        bio: bio,
        clearBio: clearBio,
        location: location,
        clearLocation: clearLocation,
        photoUrl: photoUrl,
        stageName: stageName,
        genre: genre,
        additionalGenres: additionalGenres,
        socialLinks: socialLinks,
        coverUrl: coverUrl,
      );
      _artistProfile = updatedProfile;
      _successMessage = 'Artist profile updated successfully!';
      notifyListeners();
      return true;
    } on Failure catch (f) {
      _errorMessage = f.message;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = 'Failed to update artist profile: ${e.toString()}';
      notifyListeners();
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  /// Uploads a profile avatar image bytes to Firebase Storage and returns its download URL.
  Future<String?> uploadAvatar({
    required Uint8List bytes,
    required String fileName,
  }) async {
    _isUploadingAvatar = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final downloadUrl = await repository.uploadAvatar(
        bytes: bytes,
        fileName: fileName,
      );
      return downloadUrl;
    } on Failure catch (f) {
      _errorMessage = f.message;
      notifyListeners();
      return null;
    } catch (e) {
      _errorMessage = 'Failed to upload avatar: ${e.toString()}';
      notifyListeners();
      return null;
    } finally {
      _isUploadingAvatar = false;
      notifyListeners();
    }
  }

  /// Uploads a cover image bytes to Firebase Storage and returns its download URL.
  Future<String?> uploadCoverImage({
    required Uint8List bytes,
    required String fileName,
  }) async {
    _isUploadingCover = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final downloadUrl = await repository.uploadCoverImage(
        bytes: bytes,
        fileName: fileName,
      );
      return downloadUrl;
    } on Failure catch (f) {
      _errorMessage = f.message;
      notifyListeners();
      return null;
    } catch (e) {
      _errorMessage = 'Failed to upload cover image: ${e.toString()}';
      notifyListeners();
      return null;
    } finally {
      _isUploadingCover = false;
      notifyListeners();
    }
  }
}
