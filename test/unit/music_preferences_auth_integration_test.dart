import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:viva/app/routes/app_routes.dart';
import 'package:viva/app/theme/app_theme.dart';
import 'package:viva/core/utils/app_notifications.dart';
import 'package:viva/features/authentication/domain/repositories/auth_repository.dart';
import 'package:viva/features/authentication/domain/usecases/auth_state_changes_usecase.dart';
import 'package:viva/features/authentication/domain/usecases/get_current_user_usecase.dart';
import 'package:viva/features/authentication/domain/usecases/is_email_verified_usecase.dart';
import 'package:viva/features/authentication/domain/usecases/login_usecase.dart';
import 'package:viva/features/authentication/domain/usecases/register_usecase.dart';
import 'package:viva/features/authentication/domain/usecases/send_email_verification_usecase.dart';
import 'package:viva/features/authentication/domain/usecases/send_password_reset_usecase.dart';
import 'package:viva/features/authentication/domain/usecases/sign_out_usecase.dart';
import 'package:viva/features/authentication/domain/usecases/update_user_profile_usecase.dart';
import 'package:viva/features/authentication/presentation/providers/auth_provider.dart';
import 'package:viva/features/music_discovery/presentation/pages/discover_screen.dart';
import 'package:viva/features/music_preferences/data/models/music_preference_model.dart';
import 'package:viva/features/music_preferences/domain/entities/music_preference_entity.dart';
import 'package:viva/features/music_preferences/domain/repositories/music_preference_repository.dart';
import 'package:viva/features/music_preferences/presentation/music_preferences_navigation.dart';
import 'package:viva/features/music_preferences/presentation/music_preferences_screen.dart';
import 'package:viva/features/music_preferences/presentation/viewmodels/music_preferences_viewmodel.dart';
import 'package:viva/features/music_preferences/presentation/widgets/artist_selection_card.dart';
import 'package:viva/features/music_preferences/presentation/widgets/preference_chip.dart';
import 'package:viva/shared/domain/entities/user_entity.dart';
import 'package:viva/shared/enums/auth_role.dart';

class _InMemoryAuthRepository implements AuthRepository {
  UserEntity? user;
  bool verified = true;
  int updateProfileCalls = 0;
  bool? lastIsProfileComplete;

  _InMemoryAuthRepository({this.user});

  @override
  Stream<UserEntity?> get authStateChanges => Stream.value(user);

  @override
  Future<UserEntity?> getCurrentUser() async => user;

  @override
  Future<bool> isEmailVerified() async => verified;

  @override
  Future<UserEntity> loginWithEmailAndPassword({
    required String email,
    required String password,
    AuthRole? expectedRole,
  }) async {
    return user!;
  }

  @override
  Future<UserEntity> registerWithEmailAndPassword({
    required String email,
    required String password,
    required String displayName,
    required AuthRole role,
    String? bio,
    String? genre,
    String? artistType,
  }) async {
    return user!;
  }

  @override
  Future<void> sendEmailVerification() async {}

  @override
  Future<void> sendPasswordResetEmail({required String email}) async {}

  @override
  Future<void> signOut() async {
    user = null;
  }

  @override
  Future<UserEntity> updateUserProfile({
    required String uid,
    String? displayName,
    String? photoUrl,
    bool? isProfileComplete,
  }) async {
    updateProfileCalls++;
    lastIsProfileComplete = isProfileComplete;
    user = user!.copyWith(
      displayName: displayName,
      photoUrl: photoUrl,
      isProfileComplete: isProfileComplete,
      updatedAt: DateTime.now().toUtc(),
    );
    return user!;
  }
}

class _InMemoryMusicPreferenceRepository implements MusicPreferenceRepository {
  final Map<String, MusicPreference> store = {};
  String? currentUid;
  int saveCalls = 0;
  int updateCalls = 0;
  Object? errorToThrow;

  _InMemoryMusicPreferenceRepository({this.currentUid});

  @override
  String? getCurrentUserId() => currentUid;

  @override
  Future<MusicPreference?> getMusicPreferencesByUserId(String userId) async {
    if (errorToThrow != null) throw errorToThrow!;
    return store[userId];
  }

  @override
  Future<void> saveMusicPreferences(MusicPreference preferences) async {
    if (errorToThrow != null) throw errorToThrow!;
    saveCalls++;
    store[preferences.userId] = preferences;
  }

  @override
  Future<void> updateMusicPreferences(MusicPreference preferences) async {
    if (errorToThrow != null) throw errorToThrow!;
    updateCalls++;
    store[preferences.userId] = preferences;
  }
}

AuthProvider _buildAuthProvider(_InMemoryAuthRepository repo) {
  return AuthProvider(
    loginUseCase: LoginUseCase(repo),
    registerUseCase: RegisterUseCase(repo),
    sendPasswordResetUseCase: SendPasswordResetUseCase(repo),
    getCurrentUserUseCase: GetCurrentUserUseCase(repo),
    signOutUseCase: SignOutUseCase(repo),
    authStateChangesUseCase: AuthStateChangesUseCase(repo),
    sendEmailVerificationUseCase: SendEmailVerificationUseCase(repo),
    updateUserProfileUseCase: UpdateUserProfileUseCase(repo),
    isEmailVerifiedUseCase: IsEmailVerifiedUseCase(repo),
  );
}

UserEntity _makeUser({
  required String uid,
  bool isProfileComplete = false,
}) {
  final now = DateTime.utc(2026, 12, 10);
  return UserEntity(
    uid: uid,
    email: '$uid@viva.app',
    role: AuthRole.listener,
    displayName: 'User $uid',
    isProfileComplete: isProfileComplete,
    createdAt: now,
    updatedAt: now,
  );
}

void main() {
  group('MusicPreferenceModel serialization', () {
    test('round-trips map conversion and preserves empty preference lists', () {
      final now = DateTime.utc(2026, 12, 10, 12, 0);
      final model = MusicPreferenceModel(
        userId: 'uid_empty',
        genres: const [],
        languages: const [],
        artists: const [],
        moods: const [],
        listeningPreferences: const [],
        updatedAt: now,
      );

      final parsed = MusicPreferenceModel.fromMap(model.toMap());
      expect(parsed.userId, 'uid_empty');
      expect(parsed.genres, isEmpty);
      expect(parsed.languages, isEmpty);
      expect(parsed.artists, isEmpty);
      expect(parsed.moods, isEmpty);
      expect(parsed.listeningPreferences, isEmpty);
      expect(parsed.updatedAt?.toUtc(), now);
    });
  });

  group('MusicPreferencesViewModel with authenticated UID', () {
    test('starts empty with no default preselected options', () {
      final prefRepo = _InMemoryMusicPreferenceRepository(
        currentUid: 'firebase_uid_empty',
      );
      final viewModel = MusicPreferencesViewModel(repository: prefRepo);

      expect(viewModel.selectedGenres, isEmpty);
      expect(viewModel.selectedLanguages, isEmpty);
      expect(viewModel.selectedArtists, isEmpty);
      expect(viewModel.selectedMoods, isEmpty);
      expect(viewModel.selectedListeningPreferences, isEmpty);
      expect(viewModel.totalSelections, 0);

      viewModel.dispose();
    });

    test('uses repository currentUserId when saving and loading preferences', () async {
      final prefRepo = _InMemoryMusicPreferenceRepository(
        currentUid: 'firebase_uid_123',
      );
      final viewModel = MusicPreferencesViewModel(repository: prefRepo);

      await viewModel.loadPreferences();
      expect(viewModel.isSuccess, isTrue);
      expect(viewModel.hasSavedPreferences, isFalse);
      expect(viewModel.selectedGenres, isEmpty);
      expect(viewModel.selectedLanguages, isEmpty);
      expect(viewModel.selectedArtists, isEmpty);
      expect(viewModel.selectedMoods, isEmpty);
      expect(viewModel.selectedListeningPreferences, isEmpty);
      expect(viewModel.totalSelections, 0);

      viewModel.toggleGenre('Rock');
      await viewModel.saveOrUpdatePreferences();

      expect(prefRepo.saveCalls, 1);
      expect(prefRepo.store.containsKey('firebase_uid_123'), isTrue);
      expect(prefRepo.store['firebase_uid_123']!.userId, 'firebase_uid_123');
      expect(prefRepo.store['firebase_uid_123']!.genres, equals(['Rock']));
      expect(viewModel.hasSavedPreferences, isTrue);

      // Returning later loads saved preferences for that UID and uses update on next save
      final returningViewModel = MusicPreferencesViewModel(repository: prefRepo);
      await returningViewModel.loadPreferences();
      expect(returningViewModel.hasSavedPreferences, isTrue);
      expect(returningViewModel.selectedGenres, equals({'Rock'}));

      await returningViewModel.saveOrUpdatePreferences();
      expect(prefRepo.updateCalls, 1);

      viewModel.dispose();
      returningViewModel.dispose();
    });

    test('clears selections on sign out and isolates preferences across user accounts', () async {
      final prefRepo = _InMemoryMusicPreferenceRepository(
        currentUid: 'user_a',
      )
        ..store['user_a'] = const MusicPreference(
          userId: 'user_a',
          genres: ['Pop'],
          languages: ['English'],
          artists: ['SZA'],
          moods: ['Chill'],
          listeningPreferences: ['Discovery'],
        );

      final viewModel = MusicPreferencesViewModel(repository: prefRepo);

      // Load User A's saved preferences
      await viewModel.loadPreferences();
      expect(viewModel.hasSavedPreferences, isTrue);
      expect(viewModel.selectedGenres, equals({'Pop'}));
      expect(viewModel.selectedArtists, equals({'SZA'}));

      // Sign out clears all selections
      prefRepo.currentUid = null;
      viewModel.resetForSignedOutUser();
      expect(viewModel.hasSavedPreferences, isFalse);
      expect(viewModel.totalSelections, 0);

      // Sign in as User B (no saved document) -> all selections remain empty
      prefRepo.currentUid = 'user_b';
      await viewModel.loadPreferences();
      expect(viewModel.isSuccess, isTrue);
      expect(viewModel.hasSavedPreferences, isFalse);
      expect(viewModel.totalSelections, 0);

      // User B saves their own selection without affecting User A
      viewModel.toggleGenre('Indie');
      await viewModel.saveOrUpdatePreferences();
      expect(prefRepo.store['user_b']?.genres, equals(['Indie']));
      expect(prefRepo.store['user_a']?.genres, equals(['Pop']));

      // Switching back to User A restores only User A's preferences
      prefRepo.currentUid = 'user_a';
      await viewModel.loadPreferences();
      expect(viewModel.selectedGenres, equals({'Pop'}));
      expect(viewModel.selectedArtists, equals({'SZA'}));

      viewModel.dispose();
    });

    test('sets error state when no authenticated user exists', () async {
      final prefRepo = _InMemoryMusicPreferenceRepository(currentUid: null);
      final viewModel = MusicPreferencesViewModel(repository: prefRepo);

      await viewModel.loadPreferences();
      expect(viewModel.hasError, isTrue);
      expect(viewModel.errorMessage, contains('sign in'));

      await viewModel.saveOrUpdatePreferences();
      expect(viewModel.hasError, isTrue);
      expect(prefRepo.saveCalls, 0);

      viewModel.dispose();
    });
  });

  group('Post-authentication listener routing', () {
    test('routes new/incomplete user without saved preferences to MusicPreferencesScreen', () async {
      final authRepo = _InMemoryAuthRepository(
        user: _makeUser(uid: 'new_user_uid', isProfileComplete: false),
      );
      final authProvider = _buildAuthProvider(authRepo);
      await Future<void>.delayed(Duration.zero);

      final prefRepo = _InMemoryMusicPreferenceRepository(currentUid: 'new_user_uid');

      final route = await resolveListenerPostAuthRoute(
        authProvider: authProvider,
        musicPreferenceRepository: prefRepo,
        completedRoute: AppRoutes.discover,
      );

      expect(route, AppRoutes.musicPreferences);
      expect(authRepo.updateProfileCalls, 0);
      authProvider.dispose();
    });

    test('skips onboarding for existing user whose preferences already exist', () async {
      final authRepo = _InMemoryAuthRepository(
        user: _makeUser(uid: 'existing_uid', isProfileComplete: false),
      );
      final authProvider = _buildAuthProvider(authRepo);
      await Future<void>.delayed(Duration.zero);

      final prefRepo = _InMemoryMusicPreferenceRepository(currentUid: 'existing_uid')
        ..store['existing_uid'] = const MusicPreference(
          userId: 'existing_uid',
          genres: ['Indie'],
          languages: ['English'],
          artists: ['Lana Del Rey'],
          moods: ['Chill'],
        );

      final route = await resolveListenerPostAuthRoute(
        authProvider: authProvider,
        musicPreferenceRepository: prefRepo,
        completedRoute: AppRoutes.lyricsSearch,
      );

      expect(route, AppRoutes.lyricsSearch);
      expect(authRepo.updateProfileCalls, 1);
      expect(authRepo.lastIsProfileComplete, isTrue);
      authProvider.dispose();
    });

    test('propagates repository errors rather than routing into onboarding', () async {
      final authRepo = _InMemoryAuthRepository(
        user: _makeUser(uid: 'err_uid', isProfileComplete: true),
      );
      final authProvider = _buildAuthProvider(authRepo);
      await Future<void>.delayed(Duration.zero);

      final prefRepo = _InMemoryMusicPreferenceRepository(currentUid: 'err_uid')
        ..errorToThrow = Exception('Unable to reach Firestore');

      await expectLater(
        resolveListenerPostAuthRoute(
          authProvider: authProvider,
          musicPreferenceRepository: prefRepo,
          completedRoute: AppRoutes.lyricsSearch,
        ),
        throwsException,
      );
      authProvider.dispose();
    });
  });

  group('MusicPreferencesScreen Provider and Auth integration', () {
    tearDown(() {
      AppNotifications.resetForTesting();
    });

    testWidgets('loads, saves under authenticated UID, marks profile complete, and navigates to Discover', (tester) async {
      final notifications = <(NotificationType, String)>[];
      AppNotifications.testDispatcher = ({
        required message,
        required type,
        required backgroundColor,
        required textColor,
        required webBgColor,
        required toastLength,
        required timeInSecForIosWeb,
      }) async {
        notifications.add((type, message));
      };

      final authRepo = _InMemoryAuthRepository(
        user: _makeUser(uid: 'widget_uid_99', isProfileComplete: false),
      );
      final authProvider = _buildAuthProvider(authRepo);
      await tester.pump();

      final prefRepo = _InMemoryMusicPreferenceRepository(currentUid: 'widget_uid_99');

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<AuthProvider>.value(value: authProvider),
            Provider<MusicPreferenceRepository>.value(value: prefRepo),
          ],
          child: MaterialApp(
            theme: AppTheme.darkTheme,
            routes: AppRoutes.routes,
            home: const MusicPreferencesScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Verify zero options are preselected when the user has no saved document
      final initialChips = tester.widgetList<PreferenceChip>(
        find.byType(PreferenceChip),
      );
      expect(initialChips.where((chip) => chip.isSelected), isEmpty);
      final initialArtists = tester.widgetList<ArtistSelectionCard>(
        find.byType(ArtistSelectionCard),
      );
      expect(initialArtists.where((card) => card.isSelected), isEmpty);

      // Select one genre manually and tap Continue button
      await tester.tap(find.text('Pop'));
      await tester.pump();
      await tester.tap(find.text('Continue →'));
      await tester.pumpAndSettle();

      expect(prefRepo.saveCalls, 1);
      expect(prefRepo.store['widget_uid_99']?.userId, 'widget_uid_99');
      expect(prefRepo.store['widget_uid_99']?.genres, equals(['Pop']));
      expect(authRepo.updateProfileCalls, 1);
      expect(authRepo.lastIsProfileComplete, isTrue);
      expect(find.byType(DiscoverScreen), findsOneWidget);
      expect(
        notifications.any(
          (n) =>
              n.$1 == NotificationType.success &&
              n.$2.contains('Saved') &&
              n.$2.contains('music preferences!'),
        ),
        isTrue,
      );

      authProvider.dispose();
    });

    testWidgets('displays only saved preferences for user with existing Firestore document', (tester) async {
      final authRepo = _InMemoryAuthRepository(
        user: _makeUser(uid: 'saved_user_uid', isProfileComplete: true),
      );
      final authProvider = _buildAuthProvider(authRepo);
      await tester.pump();

      final prefRepo = _InMemoryMusicPreferenceRepository(
        currentUid: 'saved_user_uid',
      )
        ..store['saved_user_uid'] = const MusicPreference(
          userId: 'saved_user_uid',
          genres: ['Indie'],
          languages: ['English'],
          artists: ['Lana Del Rey'],
          moods: ['Chill'],
          listeningPreferences: ['Lyrics Focused'],
        );

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<AuthProvider>.value(value: authProvider),
            Provider<MusicPreferenceRepository>.value(value: prefRepo),
          ],
          child: MaterialApp(
            theme: AppTheme.darkTheme,
            routes: AppRoutes.routes,
            home: const MusicPreferencesScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      final selectedChipLabels = tester
          .widgetList<PreferenceChip>(find.byType(PreferenceChip))
          .where((chip) => chip.isSelected)
          .map((chip) => chip.label)
          .toSet();
      expect(
        selectedChipLabels,
        equals({'Indie', 'English', 'Chill', 'Lyrics Focused'}),
      );

      final selectedArtistNames = tester
          .widgetList<ArtistSelectionCard>(find.byType(ArtistSelectionCard))
          .where((card) => card.isSelected)
          .map((card) => card.name)
          .toSet();
      expect(selectedArtistNames, equals({'Lana Del Rey'}));

      authProvider.dispose();
    });
  });
}
