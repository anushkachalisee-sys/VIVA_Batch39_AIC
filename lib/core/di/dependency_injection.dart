import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;
import 'package:flutter/foundation.dart';

import '../../features/authentication/data/datasources/auth_remote_datasource.dart';
import '../../features/authentication/data/repositories/auth_repository_impl.dart';
import '../../features/authentication/domain/repositories/auth_repository.dart';
import '../../features/authentication/domain/usecases/auth_state_changes_usecase.dart';
import '../../features/authentication/domain/usecases/get_current_user_usecase.dart';
import '../../features/authentication/domain/usecases/is_email_verified_usecase.dart';
import '../../features/authentication/domain/usecases/login_usecase.dart';
import '../../features/authentication/domain/usecases/register_usecase.dart';
import '../../features/authentication/domain/usecases/send_email_verification_usecase.dart';
import '../../features/authentication/domain/usecases/send_password_reset_usecase.dart';
import '../../features/authentication/domain/usecases/sign_out_usecase.dart';
import '../../features/authentication/domain/usecases/update_user_profile_usecase.dart';
import '../../features/authentication/presentation/providers/auth_provider.dart';
import '../../features/music_preferences/data/datasources/music_preference_firestore_datasource.dart';
import '../../features/music_preferences/data/repositories/music_preference_repository_impl.dart';
import '../../features/music_preferences/domain/repositories/music_preference_repository.dart';
import '../../features/music_preferences/presentation/viewmodels/music_preferences_viewmodel.dart';
import '../../features/artist_dashboard/data/datasources/artist_post_remote_datasource.dart';
import '../../features/artist_dashboard/data/repositories/artist_post_repository_impl.dart';
import '../../features/artist_dashboard/domain/repositories/artist_post_repository.dart';
import '../../features/artist_dashboard/presentation/artist_post_provider.dart';

/// Centralized Dependency Injection container for VIVA.
///
/// Handles Clean Architecture dependency registration and instantiation:
/// Firebase -> Remote Data Source -> Repository -> Use Cases -> AuthProvider.
class DependencyInjection {
  DependencyInjection._();

  // Singletons initialized once
  static FirebaseAuth? _firebaseAuth;
  static FirebaseFirestore? _firestore;
  static AuthRemoteDataSource? _authRemoteDataSource;
  static AuthRepository? _authRepository;
  static MusicPreferenceFirestoreDataSource? _musicPreferenceFirestoreDataSource;
  static MusicPreferenceRepository? _musicPreferenceRepository;

  // Use Cases
  static LoginUseCase? _loginUseCase;
  static RegisterUseCase? _registerUseCase;
  static SendPasswordResetUseCase? _sendPasswordResetUseCase;
  static GetCurrentUserUseCase? _getCurrentUserUseCase;
  static SignOutUseCase? _signOutUseCase;
  static AuthStateChangesUseCase? _authStateChangesUseCase;
  static SendEmailVerificationUseCase? _sendEmailVerificationUseCase;
  static UpdateUserProfileUseCase? _updateUserProfileUseCase;
  static IsEmailVerifiedUseCase? _isEmailVerifiedUseCase;

  // Presentation Provider
  static AuthProvider? _authProvider;

  // Getters for Core Firebase Instances
  static FirebaseAuth get firebaseAuth =>
      _firebaseAuth ??= FirebaseAuth.instance;

  static FirebaseFirestore get firestore =>
      _firestore ??= FirebaseFirestore.instance;

  // Getter for Remote Data Source
  static AuthRemoteDataSource get authRemoteDataSource =>
      _authRemoteDataSource ??= AuthRemoteDataSourceImpl(
        firebaseAuth: firebaseAuth,
        firestore: firestore,
      );

  // Getter for Repository Implementation
  static AuthRepository get authRepository => _authRepository ??=
      AuthRepositoryImpl(remoteDataSource: authRemoteDataSource);

  // Getters for US05 Music Preferences
  static MusicPreferenceFirestoreDataSource
  get musicPreferenceFirestoreDataSource =>
      _musicPreferenceFirestoreDataSource ??=
          MusicPreferenceFirestoreDataSourceImpl(
            firestore: firestore,
            firebaseAuth: firebaseAuth,
          );

  static MusicPreferenceRepository get musicPreferenceRepository =>
      _musicPreferenceRepository ??= MusicPreferenceRepositoryImpl(
        remoteDataSource: musicPreferenceFirestoreDataSource,
      );

  static MusicPreferencesViewModel createMusicPreferencesViewModel({
    MusicPreferenceRepository? repository,
  }) {
    return MusicPreferencesViewModel(
      repository: repository ?? musicPreferenceRepository,
    );
  }

  // Getters for All 9 Domain Use Cases
  static LoginUseCase get loginUseCase =>
      _loginUseCase ??= LoginUseCase(authRepository);

  static RegisterUseCase get registerUseCase =>
      _registerUseCase ??= RegisterUseCase(authRepository);

  static SendPasswordResetUseCase get sendPasswordResetUseCase =>
      _sendPasswordResetUseCase ??= SendPasswordResetUseCase(authRepository);

  static GetCurrentUserUseCase get getCurrentUserUseCase =>
      _getCurrentUserUseCase ??= GetCurrentUserUseCase(authRepository);

  static SignOutUseCase get signOutUseCase =>
      _signOutUseCase ??= SignOutUseCase(authRepository);

  static AuthStateChangesUseCase get authStateChangesUseCase =>
      _authStateChangesUseCase ??= AuthStateChangesUseCase(authRepository);

  static SendEmailVerificationUseCase get sendEmailVerificationUseCase =>
      _sendEmailVerificationUseCase ??= SendEmailVerificationUseCase(
        authRepository,
      );

  static UpdateUserProfileUseCase get updateUserProfileUseCase =>
      _updateUserProfileUseCase ??= UpdateUserProfileUseCase(authRepository);

  static IsEmailVerifiedUseCase get isEmailVerifiedUseCase =>
      _isEmailVerifiedUseCase ??= IsEmailVerifiedUseCase(authRepository);

  // Getters for US31 Artist Posts & Announcements
  static ArtistPostRemoteDataSource? _artistPostRemoteDataSource;
  static ArtistPostRepository? _artistPostRepository;
  static ArtistPostProvider? _artistPostProvider;

  static ArtistPostRemoteDataSource get artistPostRemoteDataSource =>
      _artistPostRemoteDataSource ??= ArtistPostRemoteDataSourceImpl(
        firestore: firestore,
        firebaseAuth: firebaseAuth,
      );

  static ArtistPostRepository get artistPostRepository =>
      _artistPostRepository ??= ArtistPostRepositoryImpl(
        remoteDataSource: artistPostRemoteDataSource,
      );

  static ArtistPostProvider get artistPostProvider =>
      _artistPostProvider ??= createArtistPostProvider();

  static ArtistPostProvider createArtistPostProvider({
    ArtistPostRepository? repository,
  }) {
    return ArtistPostProvider(
      repository: repository ?? artistPostRepository,
    );
  }

  /// Returns a centralized, lazy-initialized instance of [AuthProvider]
  /// with all nine required domain use cases injected.
  static AuthProvider get authProvider =>
      _authProvider ??= createAuthProvider();

  /// Factory method to construct a fresh [AuthProvider] instance with all 9 use cases.
  static AuthProvider createAuthProvider() {
    return AuthProvider(
      loginUseCase: loginUseCase,
      registerUseCase: registerUseCase,
      sendPasswordResetUseCase: sendPasswordResetUseCase,
      getCurrentUserUseCase: getCurrentUserUseCase,
      signOutUseCase: signOutUseCase,
      authStateChangesUseCase: authStateChangesUseCase,
      sendEmailVerificationUseCase: sendEmailVerificationUseCase,
      updateUserProfileUseCase: updateUserProfileUseCase,
      isEmailVerifiedUseCase: isEmailVerifiedUseCase,
    );
  }

  /// Resets DI container singletons (useful for testing or session isolation).
  @visibleForTesting
  static void reset() {
    _artistPostProvider?.dispose();
    _artistPostProvider = null;
    _artistPostRemoteDataSource = null;
    _artistPostRepository = null;
    _authProvider?.dispose();
    _authProvider = null;
    _firebaseAuth = null;
    _firestore = null;
    _authRemoteDataSource = null;
    _authRepository = null;
    _musicPreferenceFirestoreDataSource = null;
    _musicPreferenceRepository = null;
    _loginUseCase = null;
    _registerUseCase = null;
    _sendPasswordResetUseCase = null;
    _getCurrentUserUseCase = null;
    _signOutUseCase = null;
    _authStateChangesUseCase = null;
    _sendEmailVerificationUseCase = null;
    _updateUserProfileUseCase = null;
    _isEmailVerifiedUseCase = null;
  }
}
