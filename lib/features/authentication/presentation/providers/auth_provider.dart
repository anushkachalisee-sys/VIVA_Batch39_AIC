import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../../core/errors/failures.dart';
import '../../../../shared/domain/entities/user_entity.dart';
import '../../../../shared/enums/auth_role.dart';
import '../../domain/usecases/auth_state_changes_usecase.dart';
import '../../domain/usecases/get_current_user_usecase.dart';
import '../../domain/usecases/is_email_verified_usecase.dart';
import '../../domain/usecases/login_usecase.dart';
import '../../domain/usecases/register_usecase.dart';
import '../../domain/usecases/send_email_verification_usecase.dart';
import '../../domain/usecases/send_password_reset_usecase.dart';
import '../../domain/usecases/sign_out_usecase.dart';
import '../../domain/usecases/update_user_profile_usecase.dart';

/// Represents the high-level authentication state of the application.
enum AuthStatus {
  initializing,
  unauthenticated,
  authenticating,
  authenticated,
  verificationPending,
  error,
}

/// Presentation State Management for VIVA Authentication.
///
/// Follows Clean Architecture and standard [ChangeNotifier] patterns.
/// Receives domain use cases via constructor injection.
class AuthProvider extends ChangeNotifier {
  final LoginUseCase loginUseCase;
  final RegisterUseCase registerUseCase;
  final SendPasswordResetUseCase sendPasswordResetUseCase;
  final GetCurrentUserUseCase getCurrentUserUseCase;
  final SignOutUseCase signOutUseCase;
  final AuthStateChangesUseCase authStateChangesUseCase;
  final SendEmailVerificationUseCase sendEmailVerificationUseCase;
  final UpdateUserProfileUseCase updateUserProfileUseCase;
  final IsEmailVerifiedUseCase isEmailVerifiedUseCase;

  AuthProvider({
    required this.loginUseCase,
    required this.registerUseCase,
    required this.sendPasswordResetUseCase,
    required this.getCurrentUserUseCase,
    required this.signOutUseCase,
    required this.authStateChangesUseCase,
    required this.sendEmailVerificationUseCase,
    required this.updateUserProfileUseCase,
    required this.isEmailVerifiedUseCase,
  }) {
    initialize();
  }

  AuthStatus _status = AuthStatus.initializing;
  UserEntity? _currentUser;
  String? _errorMessage;
  bool _isLoading = false;
  StreamSubscription<UserEntity?>? _authStateSubscription;
  bool _isDisposed = false;

  AuthStatus get status => _status;
  UserEntity? get currentUser => _currentUser;
  String? get errorMessage => _errorMessage;
  bool get isLoading => _isLoading;

  bool get isAuthenticated => _status == AuthStatus.authenticated;
  bool get isVerificationPending => _status == AuthStatus.verificationPending;
  bool get isUnauthenticated => _status == AuthStatus.unauthenticated;

  @override
  void dispose() {
    _isDisposed = true;
    _authStateSubscription?.cancel();
    _authStateSubscription = null;
    super.dispose();
  }

  @override
  void notifyListeners() {
    if (!_isDisposed) {
      super.notifyListeners();
    }
  }

  /// Initializes the provider by subscribing to real-time auth state changes
  /// and restoring existing user sessions with email verification checks.
  void initialize() {
    _status = AuthStatus.initializing;
    notifyListeners();

    _authStateSubscription?.cancel();
    _authStateSubscription = authStateChangesUseCase.execute().listen(
      (user) async {
        if (_isDisposed) return;
        _currentUser = user;
        if (user == null) {
          _status = AuthStatus.unauthenticated;
          _errorMessage = null;
          notifyListeners();
        } else {
          try {
            final isVerified = await isEmailVerifiedUseCase.execute();
            if (_isDisposed) return;
            if (isVerified) {
              _status = AuthStatus.authenticated;
            } else {
              _status = AuthStatus.verificationPending;
            }
            _errorMessage = null;
            notifyListeners();
          } catch (e) {
            if (_isDisposed) return;
            _errorMessage = e is Failure ? e.message : e.toString();
            _status = AuthStatus.error;
            notifyListeners();
          }
        }
      },
      onError: (error) {
        if (_isDisposed) return;
        _errorMessage = error is Failure ? error.message : error.toString();
        _status = AuthStatus.error;
        notifyListeners();
      },
    );
  }

  /// Refreshes the email verification status for the current user session.
  /// Call this when the user clicks "I've Verified" on the verification screen.
  Future<bool> refreshEmailVerificationStatus() async {
    if (_currentUser == null) return false;
    try {
      final isVerified = await isEmailVerifiedUseCase.execute();
      if (isVerified) {
        _status = AuthStatus.authenticated;
        _errorMessage = null;
      } else {
        _status = AuthStatus.verificationPending;
      }
      notifyListeners();
      return isVerified;
    } catch (e) {
      _errorMessage = e is Failure ? e.message : e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Clears any active error message.
  void clearError() {
    if (_errorMessage != null) {
      _errorMessage = null;
      notifyListeners();
    }
  }

  /// Authenticates a user with email and password, enforcing [expectedRole].
  Future<bool> login({
    required String email,
    required String password,
    AuthRole? expectedRole,
  }) async {
    if (_isLoading) return false;

    _isLoading = true;
    _errorMessage = null;
    _status = AuthStatus.authenticating;
    notifyListeners();

    try {
      final user = await loginUseCase.execute(
        email: email,
        password: password,
        expectedRole: expectedRole,
      );
      _currentUser = user;
      final isVerified = await isEmailVerifiedUseCase.execute();
      _status = isVerified
          ? AuthStatus.authenticated
          : AuthStatus.verificationPending;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e is Failure ? e.message : e.toString();
      _status = AuthStatus.error;
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Registers a new user account (listener or artist).
  Future<bool> register({
    required String email,
    required String password,
    required String displayName,
    required AuthRole role,
    String? bio,
    String? genre,
    String? artistType,
  }) async {
    if (_isLoading) return false;

    _isLoading = true;
    _errorMessage = null;
    _status = AuthStatus.authenticating;
    notifyListeners();

    try {
      final user = await registerUseCase.execute(
        email: email,
        password: password,
        displayName: displayName,
        role: role,
        bio: bio,
        genre: genre,
        artistType: artistType,
      );
      _currentUser = user;
      _status = AuthStatus.verificationPending;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e is Failure ? e.message : e.toString();
      // Handle non-fatal verification email delivery warnings
      if (e is AuthFailure && e.code == 'verification-email-delivery-failed') {
        _status = AuthStatus.verificationPending;
      } else {
        _status = AuthStatus.error;
      }
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Requests a password reset email.
  Future<bool> sendPasswordReset({required String email}) async {
    if (_isLoading) return false;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await sendPasswordResetUseCase.execute(email: email);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e is Failure ? e.message : e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Sends an email verification to the currently signed-in user.
  Future<bool> sendEmailVerification() async {
    try {
      await sendEmailVerificationUseCase.execute();
      return true;
    } catch (e) {
      _errorMessage = e is Failure ? e.message : e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Signs out the current user and clears session state.
  Future<bool> signOut() async {
    _isLoading = true;
    notifyListeners();

    try {
      await signOutUseCase.execute();
      _currentUser = null;
      _status = AuthStatus.unauthenticated;
      _errorMessage = null;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e is Failure ? e.message : e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Updates allowed profile details for the active user without allowing role modification.
  Future<bool> updateUserProfile({
    String? displayName,
    String? photoUrl,
    bool? isProfileComplete,
  }) async {
    if (_currentUser == null) return false;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final updatedUser = await updateUserProfileUseCase.execute(
        uid: _currentUser!.uid,
        displayName: displayName,
        photoUrl: photoUrl,
        isProfileComplete: isProfileComplete,
      );
      _currentUser = updatedUser;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e is Failure ? e.message : e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
}
