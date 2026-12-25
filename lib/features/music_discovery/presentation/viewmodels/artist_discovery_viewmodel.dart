import 'package:flutter/foundation.dart';

import '../../../../core/errors/error_message_mapper.dart';
import '../../data/models/artist_item.dart';
import '../../domain/repositories/artist_discovery_repository.dart';

/// Asynchronous state for [ArtistDiscoveryViewModel].
enum ArtistDiscoveryStatus {
  initial,
  loading,
  success,
  empty,
  error,
}

/// ViewModel managing Firestore-backed artist discovery state via [ChangeNotifier].
class ArtistDiscoveryViewModel extends ChangeNotifier {
  final ArtistDiscoveryRepository repository;

  ArtistDiscoveryViewModel({required this.repository});

  ArtistDiscoveryStatus _status = ArtistDiscoveryStatus.initial;
  List<ArtistItem> _artists = const [];
  String? _errorMessage;
  int _requestEpoch = 0;
  bool _isDisposed = false;

  ArtistDiscoveryStatus get status => _status;
  List<ArtistItem> get artists => List.unmodifiable(_artists);
  String? get errorMessage => _errorMessage;

  bool get isLoading => _status == ArtistDiscoveryStatus.loading;
  bool get isSuccess => _status == ArtistDiscoveryStatus.success;
  bool get isEmpty => _status == ArtistDiscoveryStatus.empty;
  bool get hasError => _status == ArtistDiscoveryStatus.error;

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

  /// Loads registered artists from Firestore via [repository].
  Future<List<ArtistItem>> loadArtists() async {
    if (_isDisposed) return const [];

    final capturedEpoch = ++_requestEpoch;
    _status = ArtistDiscoveryStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final entities = await repository.getArtists();
      if (_isDisposed || capturedEpoch != _requestEpoch) {
        return const [];
      }

      _artists = entities.map(ArtistItem.fromDiscoveredArtist).toList();
      _status = _artists.isEmpty
          ? ArtistDiscoveryStatus.empty
          : ArtistDiscoveryStatus.success;
      notifyListeners();
      return _artists;
    } catch (e) {
      if (_isDisposed || capturedEpoch != _requestEpoch) {
        return const [];
      }

      _status = ArtistDiscoveryStatus.error;
      _errorMessage = ErrorMessageMapper.map(
        e,
        fallbackMessage: 'Unable to load artists right now.',
      );
      notifyListeners();
      return const [];
    }
  }

  /// Refreshes the discovered artists list from Firestore.
  Future<List<ArtistItem>> refreshArtists() => loadArtists();
}
