import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluttertoast/fluttertoast.dart';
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
import 'package:viva/features/authentication/presentation/listener/user_login_page.dart';
import 'package:viva/features/authentication/presentation/password/check_your_inbox_screen.dart';
import 'package:viva/features/authentication/presentation/providers/auth_provider.dart';
import 'package:viva/features/listener_profile/domain/repositories/listener_profile_repository.dart';
import 'package:viva/features/music_preferences/domain/entities/music_preference_entity.dart';
import 'package:viva/features/music_preferences/domain/repositories/music_preference_repository.dart';
import 'package:viva/shared/domain/entities/user_entity.dart';
import 'package:viva/shared/enums/auth_role.dart';

class _FakeRoleAuthRepository implements AuthRepository {
  UserEntity? user;
  bool verified = true;
  int signOutCalls = 0;

  _FakeRoleAuthRepository({this.user});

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
    signOutCalls++;
    user = null;
  }

  @override
  Future<UserEntity> updateUserProfile({
    required String uid,
    String? displayName,
    String? photoUrl,
    bool? isProfileComplete,
  }) async {
    user = user!.copyWith(
      displayName: displayName,
      photoUrl: photoUrl,
      isProfileComplete: isProfileComplete,
    );
    return user!;
  }
}

class _FakeListenerProfileRepository implements ListenerProfileRepository {
  final UserEntity? profile;

  _FakeListenerProfileRepository(this.profile);

  @override
  Future<UserEntity> completeListenerProfile({
    required String displayName,
    required String username,
    String? bio,
    String? location,
  }) async => profile!;

  @override
  Future<UserEntity> createListenerProfile({
    required String displayName,
    required String username,
    String? bio,
    String? location,
  }) async => profile!;

  @override
  String? getCurrentUserId() => profile?.uid;

  @override
  Future<UserEntity?> getListenerProfile() async => profile;

  @override
  Future<UserEntity> removeAvatar() async => profile!;

  @override
  Future<UserEntity> replaceAvatar({
    required Uint8List bytes,
    required String fileName,
  }) async => profile!;

  @override
  Future<UserEntity> updateListenerProfile({
    String? displayName,
    String? username,
    String? bio,
    String? location,
  }) async => profile!;

  @override
  Future<UserEntity> uploadAvatar({
    required Uint8List bytes,
    required String fileName,
  }) async => profile!;
}

class _FakeMusicPreferenceRepository implements MusicPreferenceRepository {
  final MusicPreference? preference;

  _FakeMusicPreferenceRepository(this.preference);

  @override
  String? getCurrentUserId() => preference?.userId;

  @override
  Future<MusicPreference?> getMusicPreferencesByUserId(String userId) async {
    return preference;
  }

  @override
  Future<void> saveMusicPreferences(MusicPreference preferences) async {}

  @override
  Future<void> updateMusicPreferences(MusicPreference preferences) async {}
}

AuthProvider _buildAuthProvider(_FakeRoleAuthRepository repo) {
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
  required AuthRole role,
  bool isListenerProfileComplete = true,
  bool isProfileComplete = true,
}) {
  final now = DateTime(2026, 1, 1);
  return UserEntity(
    uid: 'uid_${role.name}',
    email: '${role.name}@viva.test',
    role: role,
    displayName: 'Barsha Tamang (${role.name})',
    username: 'barsha_${role.name}',
    isListenerProfileComplete: isListenerProfileComplete,
    isProfileComplete: isProfileComplete,
    createdAt: now,
    updatedAt: now,
  );
}

void main() {
  setUp(() {
    AppNotifications.testDispatcher = ({
      required String message,
      required NotificationType type,
      required Color backgroundColor,
      required Color textColor,
      required String webBgColor,
      required Toast toastLength,
      required int timeInSecForIosWeb,
    }) async {};
  });

  tearDown(() {
    AppNotifications.testDispatcher = null;
  });

  group('Listener & Artist Role Routing', () {
    testWidgets('UserLoginPage routes verified listener to AppRoutes.discover', (
      tester,
    ) async {
      final user = _makeUser(role: AuthRole.listener);
      final authRepo = _FakeRoleAuthRepository(user: user);
      final authProvider = _buildAuthProvider(authRepo);
      final listenerRepo = _FakeListenerProfileRepository(user);
      final prefRepo = _FakeMusicPreferenceRepository(
        MusicPreference(
          userId: user.uid,
          genres: const ['Pop'],
          languages: const ['English'],
          artists: const ['Barsha Tamang'],
          moods: const ['Chill'],
          updatedAt: DateTime(2026, 1, 1),
        ),
      );

      String? navigatedRoute;

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<AuthProvider>.value(value: authProvider),
            Provider<ListenerProfileRepository>.value(value: listenerRepo),
            Provider<MusicPreferenceRepository>.value(value: prefRepo),
          ],
          child: MaterialApp(
            theme: AppTheme.darkTheme,
            home: const UserLoginPage(),
            routes: {
              AppRoutes.discover: (_) {
                navigatedRoute = AppRoutes.discover;
                return const Scaffold(body: Text('Discover'));
              },
              AppRoutes.artistVerification: (_) {
                navigatedRoute = AppRoutes.artistVerification;
                return const Scaffold(body: Text('ArtistVerification'));
              },
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byType(TextFormField).at(0),
        'listener@viva.test',
      );
      await tester.enterText(find.byType(TextFormField).at(1), 'password123');
      await tester.ensureVisible(find.text('Log In'));
      await tester.tap(find.text('Log In'));
      await tester.pumpAndSettle();

      expect(navigatedRoute, AppRoutes.discover);
      expect(authRepo.signOutCalls, 0);
    });

    testWidgets(
      'UserLoginPage signs out and blocks navigation if role is unexpectedly artist',
      (tester) async {
        final artistUser = _makeUser(role: AuthRole.artist);
        final authRepo = _FakeRoleAuthRepository(user: artistUser);
        final authProvider = _buildAuthProvider(authRepo);
        final listenerRepo = _FakeListenerProfileRepository(artistUser);
        final prefRepo = _FakeMusicPreferenceRepository(null);

        String? navigatedRoute;

        await tester.pumpWidget(
          MultiProvider(
            providers: [
              ChangeNotifierProvider<AuthProvider>.value(value: authProvider),
              Provider<ListenerProfileRepository>.value(value: listenerRepo),
              Provider<MusicPreferenceRepository>.value(value: prefRepo),
            ],
            child: MaterialApp(
              theme: AppTheme.darkTheme,
              home: const UserLoginPage(),
              routes: {
                AppRoutes.discover: (_) {
                  navigatedRoute = AppRoutes.discover;
                  return const Scaffold(body: Text('Discover'));
                },
                AppRoutes.artistVerification: (_) {
                  navigatedRoute = AppRoutes.artistVerification;
                  return const Scaffold(body: Text('ArtistVerification'));
                },
              },
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.enterText(
          find.byType(TextFormField).at(0),
          'artist@viva.test',
        );
        await tester.enterText(find.byType(TextFormField).at(1), 'password123');
        await tester.ensureVisible(find.text('Log In'));
        await tester.tap(find.text('Log In'));
        await tester.pumpAndSettle();

        expect(navigatedRoute, isNull);
        expect(authRepo.signOutCalls, 1);
      },
    );

    testWidgets(
      'CheckYourInboxScreen routes verified listener to AppRoutes.discover',
      (tester) async {
        final user = _makeUser(role: AuthRole.listener);
        final authRepo = _FakeRoleAuthRepository(user: user);
        final authProvider = _buildAuthProvider(authRepo);
        final listenerRepo = _FakeListenerProfileRepository(user);
        final prefRepo = _FakeMusicPreferenceRepository(
          MusicPreference(
            userId: user.uid,
            genres: const ['Pop'],
            languages: const ['English'],
            artists: const ['Barsha Tamang'],
            moods: const ['Chill'],
            updatedAt: DateTime(2026, 1, 1),
          ),
        );

        String? navigatedRoute;

        await tester.pumpWidget(
          MultiProvider(
            providers: [
              ChangeNotifierProvider<AuthProvider>.value(value: authProvider),
              Provider<ListenerProfileRepository>.value(value: listenerRepo),
              Provider<MusicPreferenceRepository>.value(value: prefRepo),
            ],
            child: MaterialApp(
              theme: AppTheme.darkTheme,
              home: const CheckYourInboxScreen(role: AuthRole.listener),
              routes: {
                AppRoutes.discover: (_) {
                  navigatedRoute = AppRoutes.discover;
                  return const Scaffold(body: Text('Discover'));
                },
                AppRoutes.artistVerification: (_) {
                  navigatedRoute = AppRoutes.artistVerification;
                  return const Scaffold(body: Text('ArtistVerification'));
                },
              },
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text("I've Verified My Email"));
        await tester.pumpAndSettle();

        expect(navigatedRoute, AppRoutes.discover);
      },
    );

    testWidgets(
      'CheckYourInboxScreen routes verified artist to AppRoutes.artistVerification',
      (tester) async {
        final user = _makeUser(role: AuthRole.artist);
        final authRepo = _FakeRoleAuthRepository(user: user);
        final authProvider = _buildAuthProvider(authRepo);

        String? navigatedRoute;

        await tester.pumpWidget(
          MultiProvider(
            providers: [
              ChangeNotifierProvider<AuthProvider>.value(value: authProvider),
            ],
            child: MaterialApp(
              theme: AppTheme.darkTheme,
              home: const CheckYourInboxScreen(role: AuthRole.artist),
              routes: {
                AppRoutes.discover: (_) {
                  navigatedRoute = AppRoutes.discover;
                  return const Scaffold(body: Text('Discover'));
                },
                AppRoutes.artistVerification: (_) {
                  navigatedRoute = AppRoutes.artistVerification;
                  return const Scaffold(body: Text('ArtistVerification'));
                },
              },
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text("I've Verified My Email"));
        await tester.pumpAndSettle();

        expect(navigatedRoute, AppRoutes.artistVerification);
      },
    );
  });
}
