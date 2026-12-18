import 'package:flutter/foundation.dart';

import '../../../../core/errors/error_message_mapper.dart';
import '../../domain/entities/artist_view_profile_entity.dart';
import '../../domain/usecases/get_artist_view_profile.dart';

/// Asynchronous state for [ArtistViewProfileViewModel].
enum ArtistViewProfileStatus {
  initial,
  loading,
  success,
  empty,
  error,
}

/// ViewModel managing US12 Artist View Profile state via [ChangeNotifier].
class ArtistViewProfileViewModel extends ChangeNotifier {
  final GetArtistViewProfileUseCase getArtistViewProfileUseCase;

  ArtistViewProfileViewModel({
    required this.getArtistViewProfileUseCase,
  });

  ArtistViewProfileStatus _status = ArtistViewProfileStatus.initial;
  ArtistViewProfileEntity? _profile;
  String? _activeArtistId;
  String? _errorMessage;
  int _requestEpoch = 0;
  bool _isDisposed = false;

  ArtistViewProfileStatus get status => _status;
  ArtistViewProfileEntity? get profile => _profile;
  String? get activeArtistId => _activeArtistId;
  String? get errorMessage => _errorMessage;

  bool get isLoading => _status == ArtistViewProfileStatus.loading;
  bool get isSuccess => _status == ArtistViewProfileStatus.success;
  bool get isEmpty => _status == ArtistViewProfileStatus.empty;
  bool get hasError => _status == ArtistViewProfileStatus.error;
  bool get hasProfile => _profile != null;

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

  /// Loads an artist profile from the repository for [artistId].
  ///
  /// When [artistId] is `null`, the repository resolves the currently
  /// authenticated artist or an available artist profile in Firestore.
  Future<ArtistViewProfileEntity?> loadProfile({String? artistId}) async {
    if (_isDisposed) return null;

    final normalizedId =
        (artistId != null && artistId.trim().isNotEmpty) ? artistId.trim() : null;
    final capturedEpoch = ++_requestEpoch;

    _activeArtistId = normalizedId;
    _status = ArtistViewProfileStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final fetched = await getArtistViewProfileUseCase.execute(
        artistId: normalizedId,
      );
      if (_isDisposed || capturedEpoch != _requestEpoch) {
        return null;
      }

      _profile = fetched;
      if (fetched == null) {
        _status = ArtistViewProfileStatus.empty;
      } else {
        _activeArtistId = fetched.id;
        _status = ArtistViewProfileStatus.success;
      }
      notifyListeners();
      return fetched;
    } catch (e) {
      if (_isDisposed || capturedEpoch != _requestEpoch) {
        return null;
      }

      _status = ArtistViewProfileStatus.error;
      _errorMessage = ErrorMessageMapper.map(
        e,
        fallbackMessage: 'Unable to load artist profile right now.',
      );
      notifyListeners();
      return null;
    }
  }

  /// Re-fetches the currently active artist profile.
  Future<ArtistViewProfileEntity?> refreshProfile() {
    return loadProfile(artistId: _activeArtistId);
  }
}
