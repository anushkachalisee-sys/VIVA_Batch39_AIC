import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../../core/errors/error_message_mapper.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/repositories/artist_relations_repository.dart';

/// Asynchronous state for [ArtistRelationsViewModel].
enum ArtistRelationsStatus {
  initial,
  loading,
  success,
  error,
}

/// ViewModel managing the authenticated listener's followed and favourite
/// artist relationships via [ChangeNotifier].
class ArtistRelationsViewModel extends ChangeNotifier {
  static final RegExp _numericMockIdPattern = RegExp(r'^\d+$');

  final ArtistRelationsRepository repository;

  ArtistRelationsViewModel({required this.repository});

  ArtistRelationsStatus _status = ArtistRelationsStatus.initial;
  Set<String> _followedArtistIds = <String>{};
  Set<String> _favouriteArtistIds = <String>{};
  final Set<String> _pendingFollowIds = <String>{};
  final Set<String> _pendingFavouriteIds = <String>{};
  String? _errorMessage;
  String? _activeUid;
  int _sessionEpoch = 0;
  int _loadEpoch = 0;
  bool _isLoading = false;
  bool _isDisposed = false;

  ArtistRelationsStatus get status => _status;
  Set<String> get followedArtistIds => Set.unmodifiable(_followedArtistIds);
  Set<String> get favouriteArtistIds => Set.unmodifiable(_favouriteArtistIds);
  String? get errorMessage => _errorMessage;
  String? get activeUid => _activeUid;

  bool get isLoading => _isLoading || _status == ArtistRelationsStatus.loading;
  bool get isSuccess => _status == ArtistRelationsStatus.success;
  bool get hasError => _status == ArtistRelationsStatus.error;

  bool isFollowing(String artistId) {
    final trimmed = artistId.trim();
    return trimmed.isNotEmpty && _followedArtistIds.contains(trimmed);
  }

  bool isFavourite(String artistId) {
    final trimmed = artistId.trim();
    return trimmed.isNotEmpty && _favouriteArtistIds.contains(trimmed);
  }

  bool isFollowPending(String artistId) {
    final trimmed = artistId.trim();
    return trimmed.isNotEmpty && _pendingFollowIds.contains(trimmed);
  }

  bool isFavouritePending(String artistId) {
    final trimmed = artistId.trim();
    return trimmed.isNotEmpty && _pendingFavouriteIds.contains(trimmed);
  }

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

  /// Synchronizes relationship state with the currently authenticated user's UID.
  ///
  /// Clears state on sign-out (`uid == null` or empty) and triggers a reload
  /// when switching to a different authenticated user.
  void syncWithAuthenticatedUser(String? uid) {
    final normalizedUid =
        (uid != null && uid.trim().isNotEmpty) ? uid.trim() : null;

    if (normalizedUid == _activeUid) {
      if (normalizedUid != null) {
        return;
      }
      final hasAnyStateOrInFlight = _followedArtistIds.isNotEmpty ||
          _favouriteArtistIds.isNotEmpty ||
          _pendingFollowIds.isNotEmpty ||
          _pendingFavouriteIds.isNotEmpty ||
          _status != ArtistRelationsStatus.initial ||
          _errorMessage != null ||
          _isLoading;
      if (!hasAnyStateOrInFlight) {
        return;
      }
    }

    final hadVisibleState = _followedArtistIds.isNotEmpty ||
        _favouriteArtistIds.isNotEmpty ||
        _pendingFollowIds.isNotEmpty ||
        _pendingFavouriteIds.isNotEmpty ||
        _activeUid != null ||
        _status != ArtistRelationsStatus.initial ||
        _errorMessage != null ||
        _isLoading;

    _resetState(notify: false);
    _activeUid = normalizedUid;

    if (normalizedUid == null) {
      if (hadVisibleState) {
        scheduleMicrotask(notifyListeners);
      }
      return;
    }

    final capturedEpoch = _sessionEpoch;
    scheduleMicrotask(() {
      if (_isDisposed ||
          capturedEpoch != _sessionEpoch ||
          _activeUid != normalizedUid) {
        return;
      }
      loadRelationships(forceRefresh: true);
    });
  }

  /// Loads followed and favourite artist UIDs from [repository].
  Future<void> loadRelationships({bool forceRefresh = false}) async {
    if (_isDisposed) return;
    if (_isLoading && !forceRefresh) return;

    final capturedSessionEpoch = _sessionEpoch;
    final capturedLoadEpoch = ++_loadEpoch;
    final capturedUid = _activeUid;

    _isLoading = true;
    _status = ArtistRelationsStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final relations = await repository.getUserArtistRelations();
      if (_isDisposed ||
          capturedSessionEpoch != _sessionEpoch ||
          capturedLoadEpoch != _loadEpoch ||
          capturedUid != _activeUid) {
        return;
      }

      _followedArtistIds = Set<String>.from(relations.followedArtistIds);
      _favouriteArtistIds = Set<String>.from(relations.favouriteArtistIds);
      _isLoading = false;
      _status = ArtistRelationsStatus.success;
      _errorMessage = null;
      notifyListeners();
    } catch (e) {
      if (_isDisposed ||
          capturedSessionEpoch != _sessionEpoch ||
          capturedLoadEpoch != _loadEpoch ||
          capturedUid != _activeUid) {
        return;
      }

      _isLoading = false;
      _status = ArtistRelationsStatus.error;
      _errorMessage = ErrorMessageMapper.map(
        e,
        fallbackMessage: 'Unable to load your followed and favourite artists.',
      );
      notifyListeners();
    }
  }

  /// Optimistically toggles follow state for [artistId] and persists to Firestore.
  ///
  /// Rolls back the optimistic change if the repository call fails.
  /// Returns `true` if persisted successfully, `false` otherwise.
  Future<bool> toggleFollow(String artistId) {
    return _toggleRelation(
      artistId: artistId,
      targetSet: _followedArtistIds,
      pendingSet: _pendingFollowIds,
      addAction: repository.followArtist,
      removeAction: repository.unfollowArtist,
      fallbackErrorMessage: 'Unable to update follow status. Please try again.',
    );
  }

  /// Optimistically toggles favourite state for [artistId] and persists to Firestore.
  ///
  /// Rolls back the optimistic change if the repository call fails.
  /// Returns `true` if persisted successfully, `false` otherwise.
  Future<bool> toggleFavourite(String artistId) {
    return _toggleRelation(
      artistId: artistId,
      targetSet: _favouriteArtistIds,
      pendingSet: _pendingFavouriteIds,
      addAction: repository.addFavouriteArtist,
      removeAction: repository.removeFavouriteArtist,
      fallbackErrorMessage:
          'Unable to update favourite status. Please try again.',
    );
  }

  Future<bool> _toggleRelation({
    required String artistId,
    required Set<String> targetSet,
    required Set<String> pendingSet,
    required Future<void> Function(String artistId) addAction,
    required Future<void> Function(String artistId) removeAction,
    required String fallbackErrorMessage,
  }) async {
    if (_isDisposed) return false;

    final trimmedId = artistId.trim();
    final validationError = _validateArtistId(trimmedId);
    if (validationError != null) {
      _errorMessage = ErrorMessageMapper.map(
        validationError,
        fallbackMessage: validationError.message,
      );
      _status = ArtistRelationsStatus.error;
      notifyListeners();
      return false;
    }

    if (pendingSet.contains(trimmedId)) {
      return false;
    }

    final capturedSessionEpoch = _sessionEpoch;
    final capturedUid = _activeUid;
    final wasPresent = targetSet.contains(trimmedId);

    // Optimistic update.
    pendingSet.add(trimmedId);
    if (wasPresent) {
      targetSet.remove(trimmedId);
    } else {
      targetSet.add(trimmedId);
    }
    _errorMessage = null;
    notifyListeners();

    try {
      if (wasPresent) {
        await removeAction(trimmedId);
      } else {
        await addAction(trimmedId);
      }

      if (_isDisposed ||
          capturedSessionEpoch != _sessionEpoch ||
          capturedUid != _activeUid) {
        return false;
      }

      pendingSet.remove(trimmedId);
      _status = ArtistRelationsStatus.success;
      notifyListeners();
      return true;
    } catch (e) {
      if (_isDisposed ||
          capturedSessionEpoch != _sessionEpoch ||
          capturedUid != _activeUid) {
        return false;
      }

      // Roll back optimistic mutation on failure.
      if (wasPresent) {
        targetSet.add(trimmedId);
      } else {
        targetSet.remove(trimmedId);
      }
      pendingSet.remove(trimmedId);
      _status = ArtistRelationsStatus.error;
      _errorMessage = ErrorMessageMapper.map(
        e,
        fallbackMessage: fallbackErrorMessage,
      );
      notifyListeners();
      return false;
    }
  }

  ValidationFailure? _validateArtistId(String trimmedId) {
    if (trimmedId.isEmpty) {
      return const ValidationFailure(
        'Artist ID cannot be empty.',
        code: 'invalid-argument',
      );
    }
    if (_numericMockIdPattern.hasMatch(trimmedId)) {
      return ValidationFailure(
        'Cannot update relationships for mock numeric artist ID "$trimmedId".',
        code: 'invalid-artist-id',
      );
    }
    return null;
  }

  void _resetState({bool notify = true}) {
    _sessionEpoch++;
    _loadEpoch++;
    _followedArtistIds = <String>{};
    _favouriteArtistIds = <String>{};
    _pendingFollowIds.clear();
    _pendingFavouriteIds.clear();
    _errorMessage = null;
    _isLoading = false;
    _status = ArtistRelationsStatus.initial;
    if (notify) {
      notifyListeners();
    }
  }
}
