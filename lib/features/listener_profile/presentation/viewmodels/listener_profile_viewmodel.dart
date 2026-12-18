import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';

import '../../../../core/errors/error_message_mapper.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/utils/app_notifications.dart';
import '../../../../shared/domain/entities/user_entity.dart';
import '../../domain/usecases/complete_listener_profile_usecase.dart';
import '../../domain/usecases/create_listener_profile_usecase.dart';
import '../../domain/usecases/get_listener_profile_usecase.dart';
import '../../domain/usecases/remove_listener_avatar_usecase.dart';
import '../../domain/usecases/replace_listener_avatar_usecase.dart';
import '../../domain/usecases/update_listener_profile_usecase.dart';
import '../../domain/usecases/upload_listener_avatar_usecase.dart';

/// Asynchronous state for [ListenerProfileViewModel].
enum ListenerProfileStatus {
  initial,
  loading,
  success,
  error,
}

/// ViewModel exposing US04 Listener Profile Management & Avatar Setup
/// operations to the presentation layer using [ChangeNotifier] / Provider.
class ListenerProfileViewModel extends ChangeNotifier {
  final GetListenerProfileUseCase getListenerProfileUseCase;
  final CreateListenerProfileUseCase createListenerProfileUseCase;
  final CompleteListenerProfileUseCase completeListenerProfileUseCase;
  final UpdateListenerProfileUseCase updateListenerProfileUseCase;
  final UploadListenerAvatarUseCase uploadListenerAvatarUseCase;
  final ReplaceListenerAvatarUseCase replaceListenerAvatarUseCase;
  final RemoveListenerAvatarUseCase removeListenerAvatarUseCase;
  final bool showNotifications;

  ListenerProfileViewModel({
    required this.getListenerProfileUseCase,
    required this.createListenerProfileUseCase,
    required this.completeListenerProfileUseCase,
    required this.updateListenerProfileUseCase,
    required this.uploadListenerAvatarUseCase,
    required this.replaceListenerAvatarUseCase,
    required this.removeListenerAvatarUseCase,
    this.showNotifications = true,
  });

  ListenerProfileStatus _status = ListenerProfileStatus.initial;
  UserEntity? _profile;
  String? _activeUid;
  int _sessionEpoch = 0;
  String? _errorMessage;
  String? _successMessage;
  bool _isSaving = false;
  bool _isAvatarUploading = false;
  bool _isDisposed = false;

  ListenerProfileStatus get status => _status;
  UserEntity? get profile => _profile;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;

  bool get isLoading => _status == ListenerProfileStatus.loading;
  bool get isSaving => _isSaving;
  bool get isAvatarUploading => _isAvatarUploading;
  bool get isBusy => isLoading || _isSaving || _isAvatarUploading;
  bool get isSuccess => _status == ListenerProfileStatus.success;
  bool get hasError => _status == ListenerProfileStatus.error;
  bool get hasProfile => _profile != null;

  /// Indicates whether the listener's profile details are complete,
  /// independent of US05 music preferences completion.
  bool get isListenerProfileComplete =>
      _profile?.hasCompletedListenerProfile ?? false;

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

  /// Retrieves the currently authenticated listener's profile from Firestore.
  Future<UserEntity?> loadProfile({bool notifyOnError = true}) async {
    if (_isDisposed) return null;

    final capturedEpoch = _sessionEpoch;
    final capturedUid = _activeUid;

    _status = ListenerProfileStatus.loading;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();

    try {
      final fetched = await getListenerProfileUseCase.execute();
      if (!_isSessionCurrent(capturedEpoch, capturedUid) ||
          !_matchesActiveUid(fetched)) {
        return null;
      }

      _profile = fetched;
      _activeUid = fetched?.uid ?? _activeUid;
      _status = ListenerProfileStatus.success;
      _successMessage = fetched != null
          ? 'Profile loaded successfully.'
          : null;
      notifyListeners();
      return fetched;
    } catch (e) {
      if (!_isSessionCurrent(capturedEpoch, capturedUid)) {
        return null;
      }

      final message = ErrorMessageMapper.map(
        e,
        fallbackMessage: 'Unable to load your profile right now.',
      );
      _status = ListenerProfileStatus.error;
      _errorMessage = message;
      notifyListeners();
      if (notifyOnError && showNotifications) {
        unawaited(AppNotifications.showError(e, fallbackMessage: message));
      }
      return null;
    }
  }

  /// Creates a listener profile document in Firestore when one does not exist.
  Future<bool> createProfile({
    required String displayName,
    required String username,
    String? bio,
    String? location,
  }) {
    return _runProfileWrite(
      operation: () => createListenerProfileUseCase.execute(
        displayName: displayName,
        username: username,
        bio: bio,
        location: location,
      ),
      successNotification: 'Profile created successfully.',
      fallbackError: 'Failed to create profile. Please try again.',
    );
  }

  /// Completes an existing incomplete listener profile in Firestore.
  Future<bool> completeProfile({
    required String displayName,
    required String username,
    String? bio,
    String? location,
  }) {
    return _runProfileWrite(
      operation: () => completeListenerProfileUseCase.execute(
        displayName: displayName,
        username: username,
        bio: bio,
        location: location,
      ),
      successNotification: 'Profile updated successfully.',
      fallbackError: 'Profile update failed. Please try again.',
    );
  }

  /// Creates a new listener profile if missing, or completes an existing one.
  Future<bool> createOrCompleteProfile({
    required String displayName,
    required String username,
    String? bio,
    String? location,
  }) async {
    if (_isDisposed || _isSaving || _isAvatarUploading) return false;

    final capturedEpoch = _sessionEpoch;
    final capturedUid = _activeUid;

    _isSaving = true;
    _status = ListenerProfileStatus.loading;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();

    try {
      final existing = _profile ?? await getListenerProfileUseCase.execute();
      if (!_isSessionCurrent(capturedEpoch, capturedUid) ||
          !_matchesActiveUid(existing)) {
        return false;
      }

      final bool isNew = existing == null;
      final updated = isNew
          ? await createListenerProfileUseCase.execute(
              displayName: displayName,
              username: username,
              bio: bio,
              location: location,
            )
          : await completeListenerProfileUseCase.execute(
              displayName: displayName,
              username: username,
              bio: bio,
              location: location,
            );

      if (!_isSessionCurrent(capturedEpoch, capturedUid) ||
          !_matchesActiveUid(updated)) {
        return false;
      }

      final successMsg = isNew
          ? 'Profile created successfully.'
          : 'Profile updated successfully.';
      _profile = updated;
      _activeUid = updated.uid;
      _status = ListenerProfileStatus.success;
      _successMessage = successMsg;
      _isSaving = false;
      notifyListeners();

      if (showNotifications) {
        unawaited(AppNotifications.showSuccess(successMsg));
      }
      return true;
    } catch (e) {
      if (!_isSessionCurrent(capturedEpoch, capturedUid)) {
        return false;
      }

      final message = ErrorMessageMapper.map(
        e,
        fallbackMessage: 'Profile update failed. Please try again.',
      );
      _status = ListenerProfileStatus.error;
      _errorMessage = message;
      _isSaving = false;
      notifyListeners();

      if (showNotifications) {
        unawaited(AppNotifications.showError(e, fallbackMessage: message));
      }
      return false;
    }
  }

  /// Partially updates listener profile fields while preserving unrelated fields.
  Future<bool> updateProfile({
    String? displayName,
    String? username,
    String? bio,
    String? location,
  }) {
    return _runProfileWrite(
      operation: () => updateListenerProfileUseCase.execute(
        displayName: displayName,
        username: username,
        bio: bio,
        location: location,
      ),
      successNotification: 'Profile updated successfully.',
      fallbackError: 'Profile update failed. Please try again.',
    );
  }

  /// Validates and uploads an avatar image [File] from device storage.
  Future<bool> uploadAvatar(File imageFile) {
    return _runAvatarFileOperation(
      imageFile: imageFile,
      operation: (bytes, fileName) => uploadListenerAvatarUseCase.execute(
        bytes: bytes,
        fileName: fileName,
      ),
      successNotification: 'Avatar uploaded successfully.',
    );
  }

  /// Validates and uploads an avatar image from raw bytes and [fileName].
  Future<bool> uploadAvatarBytes({
    required Uint8List bytes,
    required String fileName,
  }) {
    return _runAvatarMutation(
      operation: () => uploadListenerAvatarUseCase.execute(
        bytes: bytes,
        fileName: fileName,
      ),
      successNotification: 'Avatar uploaded successfully.',
      fallbackError: 'Avatar upload failed. Please try again.',
    );
  }

  /// Validates and replaces the current avatar with [imageFile].
  Future<bool> replaceAvatar(File imageFile) {
    return _runAvatarFileOperation(
      imageFile: imageFile,
      operation: (bytes, fileName) => replaceListenerAvatarUseCase.execute(
        bytes: bytes,
        fileName: fileName,
      ),
      successNotification: 'Avatar uploaded successfully.',
    );
  }

  /// Validates and replaces the current avatar from raw bytes and [fileName].
  Future<bool> replaceAvatarBytes({
    required Uint8List bytes,
    required String fileName,
  }) {
    return _runAvatarMutation(
      operation: () => replaceListenerAvatarUseCase.execute(
        bytes: bytes,
        fileName: fileName,
      ),
      successNotification: 'Avatar uploaded successfully.',
      fallbackError: 'Avatar upload failed. Please try again.',
    );
  }

  /// Removes the listener's current avatar from Firebase Storage and Firestore.
  Future<bool> removeAvatar() {
    return _runAvatarMutation(
      operation: () => removeListenerAvatarUseCase.execute(),
      successNotification: 'Avatar removed successfully.',
      fallbackError: 'Failed to remove avatar. Please try again.',
    );
  }

  /// Synchronizes cached profile state with the active authenticated [uid].
  ///
  /// Increments the session epoch and clears stale profile data whenever the
  /// authenticated UID changes (including sign-out) so one listener's
  /// in-flight or cached profile cannot leak to another user.
  void syncWithAuthenticatedUser(String? uid) {
    final normalizedUid = (uid != null && uid.trim().isNotEmpty)
        ? uid.trim()
        : null;

    if (normalizedUid == _activeUid &&
        (_profile == null ||
            normalizedUid == null ||
            _profile!.uid == normalizedUid)) {
      return;
    }

    final hadVisibleState = _profile != null ||
        _activeUid != null ||
        _status != ListenerProfileStatus.initial ||
        _errorMessage != null ||
        _successMessage != null ||
        _isSaving ||
        _isAvatarUploading;

    if (normalizedUid == null) {
      resetForSignedOutUser(notify: false);
      if (hadVisibleState) {
        scheduleMicrotask(notifyListeners);
      }
      return;
    }

    resetForSignedOutUser(notify: false);
    _activeUid = normalizedUid;
    if (hadVisibleState) {
      scheduleMicrotask(notifyListeners);
    }
  }

  /// Clears cached user profile state when the user signs out and invalidates
  /// any in-flight asynchronous requests from the previous session.
  void resetForSignedOutUser({bool notify = true}) {
    _sessionEpoch++;
    _profile = null;
    _activeUid = null;
    _status = ListenerProfileStatus.initial;
    _errorMessage = null;
    _successMessage = null;
    _isSaving = false;
    _isAvatarUploading = false;
    if (notify) {
      notifyListeners();
    }
  }

  bool _isSessionCurrent(int capturedEpoch, String? capturedUid) {
    return !_isDisposed &&
        capturedEpoch == _sessionEpoch &&
        capturedUid == _activeUid;
  }

  bool _matchesActiveUid(UserEntity? user) {
    return _activeUid == null || user == null || user.uid == _activeUid;
  }

  /// Clears feedback status and messages.
  void clearStatus() {
    _status = ListenerProfileStatus.initial;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }

  Future<bool> _runProfileWrite({
    required Future<UserEntity> Function() operation,
    required String successNotification,
    required String fallbackError,
  }) async {
    if (_isDisposed || _isSaving || _isAvatarUploading) return false;

    final capturedEpoch = _sessionEpoch;
    final capturedUid = _activeUid;

    _isSaving = true;
    _status = ListenerProfileStatus.loading;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();

    try {
      final updated = await operation();
      if (!_isSessionCurrent(capturedEpoch, capturedUid) ||
          !_matchesActiveUid(updated)) {
        return false;
      }

      _profile = updated;
      _activeUid = updated.uid;
      _status = ListenerProfileStatus.success;
      _successMessage = successNotification;
      _isSaving = false;
      notifyListeners();

      if (showNotifications) {
        unawaited(AppNotifications.showSuccess(successNotification));
      }
      return true;
    } catch (e) {
      if (!_isSessionCurrent(capturedEpoch, capturedUid)) {
        return false;
      }

      final message = ErrorMessageMapper.map(e, fallbackMessage: fallbackError);
      _status = ListenerProfileStatus.error;
      _errorMessage = message;
      _isSaving = false;
      notifyListeners();

      if (showNotifications) {
        unawaited(AppNotifications.showError(e, fallbackMessage: message));
      }
      return false;
    }
  }

  Future<bool> _runAvatarFileOperation({
    required File imageFile,
    required Future<UserEntity> Function(Uint8List bytes, String fileName)
        operation,
    required String successNotification,
  }) async {
    if (_isDisposed || _isSaving || _isAvatarUploading) return false;

    final capturedEpoch = _sessionEpoch;
    final capturedUid = _activeUid;

    _isAvatarUploading = true;
    _status = ListenerProfileStatus.loading;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();

    try {
      if (!await imageFile.exists()) {
        throw const ValidationFailure(
          'Selected image file could not be found.',
          code: 'invalid-image-file',
        );
      }
      if (!_isSessionCurrent(capturedEpoch, capturedUid)) {
        return false;
      }

      final bytes = await imageFile.readAsBytes();
      if (!_isSessionCurrent(capturedEpoch, capturedUid)) {
        return false;
      }

      final segments = imageFile.uri.pathSegments;
      final fileName = segments.isNotEmpty ? segments.last : 'avatar.jpg';

      final updated = await operation(bytes, fileName);
      if (!_isSessionCurrent(capturedEpoch, capturedUid) ||
          !_matchesActiveUid(updated)) {
        return false;
      }

      _profile = updated;
      _activeUid = updated.uid;
      _status = ListenerProfileStatus.success;
      _successMessage = successNotification;
      _isAvatarUploading = false;
      notifyListeners();

      if (showNotifications) {
        unawaited(AppNotifications.showSuccess(successNotification));
      }
      return true;
    } catch (e) {
      if (!_isSessionCurrent(capturedEpoch, capturedUid)) {
        return false;
      }

      final message = ErrorMessageMapper.map(
        e,
        fallbackMessage: 'Avatar upload failed. Please try again.',
      );
      _status = ListenerProfileStatus.error;
      _errorMessage = message;
      _isAvatarUploading = false;
      notifyListeners();

      if (showNotifications) {
        unawaited(AppNotifications.showError(e, fallbackMessage: message));
      }
      return false;
    }
  }

  Future<bool> _runAvatarMutation({
    required Future<UserEntity> Function() operation,
    required String successNotification,
    required String fallbackError,
  }) async {
    if (_isDisposed || _isSaving || _isAvatarUploading) return false;

    final capturedEpoch = _sessionEpoch;
    final capturedUid = _activeUid;

    _isAvatarUploading = true;
    _status = ListenerProfileStatus.loading;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();

    try {
      final updated = await operation();
      if (!_isSessionCurrent(capturedEpoch, capturedUid) ||
          !_matchesActiveUid(updated)) {
        return false;
      }

      _profile = updated;
      _activeUid = updated.uid;
      _status = ListenerProfileStatus.success;
      _successMessage = successNotification;
      _isAvatarUploading = false;
      notifyListeners();

      if (showNotifications) {
        unawaited(AppNotifications.showSuccess(successNotification));
      }
      return true;
    } catch (e) {
      if (!_isSessionCurrent(capturedEpoch, capturedUid)) {
        return false;
      }

      final message = ErrorMessageMapper.map(e, fallbackMessage: fallbackError);
      _status = ListenerProfileStatus.error;
      _errorMessage = message;
      _isAvatarUploading = false;
      notifyListeners();

      if (showNotifications) {
        unawaited(AppNotifications.showError(e, fallbackMessage: message));
      }
      return false;
    }
  }
}
