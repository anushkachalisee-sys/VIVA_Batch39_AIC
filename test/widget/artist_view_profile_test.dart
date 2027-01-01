import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:viva/app/routes/app_routes.dart';
import 'package:viva/app/theme/app_theme.dart';
import 'package:viva/core/errors/failures.dart';
import 'package:viva/features/artist_view_profile/data/datasources/artist_view_profile_remote_datasource.dart';
import 'package:viva/features/artist_view_profile/data/models/artist_view_profile_model.dart';
import 'package:viva/features/artist_view_profile/data/repositories/artist_view_profile_repository_impl.dart';
import 'package:viva/features/artist_view_profile/domain/usecases/get_artist_view_profile.dart';
import 'package:viva/features/artist_view_profile/presentation/screens/artist_view_profile_screen.dart';
import 'package:viva/features/artist_view_profile/presentation/viewmodels/artist_view_profile_viewmodel.dart';
import 'package:viva/features/artist_view_profile/presentation/widgets/artist_about_section.dart';
import 'package:viva/features/artist_view_profile/presentation/widgets/artist_community_card.dart';
import 'package:viva/features/artist_view_profile/presentation/widgets/artist_cover_header.dart';
import 'package:viva/features/artist_view_profile/presentation/widgets/artist_info_section.dart';
import 'package:viva/features/artist_view_profile/presentation/widgets/artist_updates_section.dart';
import 'package:viva/features/artist_view_profile/presentation/widgets/popular_songs_section.dart';
import 'package:viva/features/artist_view_profile/presentation/widgets/upcoming_events_section.dart';
import 'package:viva/features/music_discovery/data/datasources/artist_relations_remote_datasource.dart';
import 'package:viva/features/music_discovery/data/repositories/artist_relations_repository_impl.dart';
import 'package:viva/features/music_discovery/presentation/viewmodels/artist_relations_viewmodel.dart';

class _FakeArtistViewProfileRemoteDataSource
    implements ArtistViewProfileRemoteDataSource {
  ArtistViewProfileModel? resultToReturn;

  @override
  Future<ArtistViewProfileModel?> getArtistViewProfile({
    String? artistId,
  }) async {
    return resultToReturn;
  }
}

class _FakeArtistRelationsRemoteDataSource
    implements ArtistRelationsRemoteDataSource {
  final Set<String> followed = <String>{};
  final Set<String> favourites = <String>{};
  Object? followError;
  Object? unfollowError;

  @override
  Future<Set<String>> getFollowedArtistIds() async => Set<String>.from(followed);

  @override
  Future<Set<String>> getFavouriteArtistIds() async =>
      Set<String>.from(favourites);

  @override
  Future<void> followArtist(String artistId) async {
    if (followError != null) throw followError!;
    followed.add(artistId);
  }

  @override
  Future<void> unfollowArtist(String artistId) async {
    if (unfollowError != null) throw unfollowError!;
    followed.remove(artistId);
  }

  @override
  Future<void> addFavouriteArtist(String artistId) async {
    favourites.add(artistId);
  }

  @override
  Future<void> removeFavouriteArtist(String artistId) async {
    favourites.remove(artistId);
  }
}

void main() {
  Widget buildTestableScreen({Size size = const Size(390, 844)}) {
    return MediaQuery(
      data: MediaQueryData(size: size),
      child: MaterialApp(
        theme: AppTheme.darkTheme,
        routes: AppRoutes.routes,
        home: const ArtistViewProfileScreen(),
      ),
    );
  }

  group('ArtistViewProfileScreen Tests', () {
    testWidgets('renders all modular sections and Lana Del Rey content',
        (tester) async {
      await tester.pumpWidget(buildTestableScreen());

      // Modular section widgets
      expect(find.byType(ArtistCoverHeader), findsOneWidget);
      expect(find.byType(ArtistInfoSection), findsOneWidget);
      expect(find.byType(ArtistAboutSection), findsOneWidget);
      expect(find.byType(PopularSongsSection), findsOneWidget);
      expect(find.byType(ArtistUpdatesSection), findsOneWidget);
      expect(find.byType(ArtistCommunityCard), findsOneWidget);
      expect(find.byType(UpcomingEventsSection), findsOneWidget);

      // Core Lana Del Rey content
      expect(find.text('VIVA'), findsOneWidget);
      expect(find.text('ALT POP'), findsOneWidget);
      expect(find.text('Lana Del Rey'), findsWidgets);
      expect(
        find.text('Alternative Pop / Indie Pop • 128K followers'),
        findsOneWidget,
      );
      expect(find.text('Summertime Sadness'), findsOneWidget);
      expect(find.text('Young and Beautiful'), findsOneWidget);
      expect(find.text('Video Games'), findsOneWidget);
      expect(find.text('Born to Die'), findsOneWidget);
      expect(find.text('Lana Del Rey Community'), findsOneWidget);
      expect(find.text('24.8K fans'), findsOneWidget);
    });

    testWidgets('toggles Follow/Following and Join Community/Joined states',
        (tester) async {
      await tester.pumpWidget(buildTestableScreen());

      // Follow button toggles to Following and back
      expect(find.text('Follow'), findsOneWidget);
      await tester.tap(find.text('Follow'));
      await tester.pump();
      expect(find.text('Following'), findsOneWidget);

      await tester.tap(find.text('Following'));
      await tester.pump();
      expect(find.text('Follow'), findsOneWidget);

      // Scroll to community card and toggle Join Community -> Joined
      final joinButton = find.text('Join Community');
      await tester.ensureVisible(joinButton);
      await tester.tap(joinButton);
      await tester.pump();
      expect(find.text('Joined'), findsOneWidget);
    });

    testWidgets('updates like count and opens comment and event bottom sheets',
        (tester) async {
      await tester.pumpWidget(buildTestableScreen());

      // Like count increments locally from 8,412 to 8,413
      expect(find.text('8,412'), findsOneWidget);
      await tester.ensureVisible(find.text('8,412'));
      await tester.tap(find.text('8,412'));
      await tester.pump();
      expect(find.text('8,413'), findsOneWidget);

      // Comment button opens comments sheet
      await tester.tap(find.text('612'));
      await tester.pumpAndSettle();
      expect(find.text('Comments (612)'), findsOneWidget);
      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();

      // View Event button opens event details sheet
      final viewEventButton = find.text('View Event').first;
      await tester.ensureVisible(viewEventButton);
      await tester.tap(viewEventButton);
      await tester.pumpAndSettle();
      expect(find.text('TICKETS AVAILABLE'), findsOneWidget);
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
    });

    testWidgets('renders cleanly on compact 320px width without overflow',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 640));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(buildTestableScreen(size: const Size(320, 640)));
      await tester.pumpAndSettle();

      expect(find.byType(ArtistViewProfileScreen), findsOneWidget);
    });

    testWidgets(
        'renders hydrated Following state and persists follow/unfollow for Firestore artist',
        (tester) async {
      final profileDataSource = _FakeArtistViewProfileRemoteDataSource()
        ..resultToReturn = ArtistViewProfileModel.fromFirestore(
          artistId: 'firebase_artist_uid_1',
          userData: {'displayName': 'Luna Rae', 'role': 'artist'},
          artistProfileData: {'genre': 'Indie Pop', 'bio': 'Dreamy pop.'},
        );
      final relationsDataSource = _FakeArtistRelationsRemoteDataSource()
        ..followed.add('firebase_artist_uid_1');

      final profileVm = ArtistViewProfileViewModel(
        getArtistViewProfileUseCase: GetArtistViewProfileUseCase(
          ArtistViewProfileRepositoryImpl(remoteDataSource: profileDataSource),
        ),
      );
      final relationsVm = ArtistRelationsViewModel(
        repository: ArtistRelationsRepositoryImpl(
          remoteDataSource: relationsDataSource,
        ),
      );
      addTearDown(() {
        profileVm.dispose();
        relationsVm.dispose();
      });

      await relationsVm.loadRelationships();

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<ArtistViewProfileViewModel>.value(
              value: profileVm,
            ),
            ChangeNotifierProvider<ArtistRelationsViewModel>.value(
              value: relationsVm,
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.darkTheme,
            home: const ArtistViewProfileScreen(
              artistId: 'firebase_artist_uid_1',
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Hydrated Following state.
      expect(find.text('Luna Rae'), findsOneWidget);
      expect(find.text('Following'), findsOneWidget);

      // Unfollow.
      await tester.tap(find.text('Following'));
      await tester.pumpAndSettle();
      expect(relationsVm.isFollowing('firebase_artist_uid_1'), isFalse);
      expect(
        relationsDataSource.followed,
        isNot(contains('firebase_artist_uid_1')),
      );
      expect(find.text('Follow'), findsOneWidget);
      expect(find.text('Unfollowed Luna Rae'), findsOneWidget);

      // Follow again.
      await tester.tap(find.text('Follow'));
      await tester.pumpAndSettle();
      expect(relationsVm.isFollowing('firebase_artist_uid_1'), isTrue);
      expect(
        relationsDataSource.followed,
        contains('firebase_artist_uid_1'),
      );
      expect(find.text('Following'), findsOneWidget);
      expect(find.text('Following Luna Rae'), findsOneWidget);
    });

    testWidgets(
        'shows error SnackBar and rolls back Follow button when Firestore fails',
        (tester) async {
      final profileDataSource = _FakeArtistViewProfileRemoteDataSource()
        ..resultToReturn = ArtistViewProfileModel.fromFirestore(
          artistId: 'firebase_artist_uid_err',
          userData: {'displayName': 'Nova Pulse', 'role': 'artist'},
          artistProfileData: {'genre': 'Electronic'},
        );
      final relationsDataSource = _FakeArtistRelationsRemoteDataSource()
        ..followError = const ServerFailure(
          'Missing permissions',
          code: 'permission-denied',
        );

      final profileVm = ArtistViewProfileViewModel(
        getArtistViewProfileUseCase: GetArtistViewProfileUseCase(
          ArtistViewProfileRepositoryImpl(remoteDataSource: profileDataSource),
        ),
      );
      final relationsVm = ArtistRelationsViewModel(
        repository: ArtistRelationsRepositoryImpl(
          remoteDataSource: relationsDataSource,
        ),
      );
      addTearDown(() {
        profileVm.dispose();
        relationsVm.dispose();
      });

      await relationsVm.loadRelationships();

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<ArtistViewProfileViewModel>.value(
              value: profileVm,
            ),
            ChangeNotifierProvider<ArtistRelationsViewModel>.value(
              value: relationsVm,
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.darkTheme,
            home: const ArtistViewProfileScreen(
              artistId: 'firebase_artist_uid_err',
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      await tester.tap(find.text('Follow'));
      await tester.pumpAndSettle();

      expect(relationsVm.isFollowing('firebase_artist_uid_err'), isFalse);
      expect(find.text('Follow'), findsOneWidget);
      expect(
        find.text('You do not have permission to perform this action.'),
        findsOneWidget,
      );
    });

    testWidgets(
        'toggles Favourite independently from Follow and preserves hydrated state',
        (tester) async {
      final profileDataSource = _FakeArtistViewProfileRemoteDataSource()
        ..resultToReturn = ArtistViewProfileModel.fromFirestore(
          artistId: 'firebase_artist_uid_fav',
          userData: {'displayName': 'Sajjan Raj Vaidya', 'role': 'artist'},
          artistProfileData: {'genre': 'Indie Folk'},
        );
      final relationsDataSource = _FakeArtistRelationsRemoteDataSource();

      final profileVm = ArtistViewProfileViewModel(
        getArtistViewProfileUseCase: GetArtistViewProfileUseCase(
          ArtistViewProfileRepositoryImpl(remoteDataSource: profileDataSource),
        ),
      );
      final relationsVm = ArtistRelationsViewModel(
        repository: ArtistRelationsRepositoryImpl(
          remoteDataSource: relationsDataSource,
        ),
      );
      addTearDown(() {
        profileVm.dispose();
        relationsVm.dispose();
      });

      await relationsVm.loadRelationships();

      Widget buildApp() => MultiProvider(
            providers: [
              ChangeNotifierProvider<ArtistViewProfileViewModel>.value(
                value: profileVm,
              ),
              ChangeNotifierProvider<ArtistRelationsViewModel>.value(
                value: relationsVm,
              ),
            ],
            child: MaterialApp(
              theme: AppTheme.darkTheme,
              home: const ArtistViewProfileScreen(
                artistId: 'firebase_artist_uid_fav',
              ),
            ),
          );

      await tester.pumpWidget(buildApp());
      await tester.pumpAndSettle();

      // Initially neither followed nor favourited.
      expect(find.text('Follow'), findsOneWidget);
      expect(find.byIcon(Icons.favorite_border_rounded), findsOneWidget);
      expect(find.byIcon(Icons.favorite_rounded), findsNothing);

      // Tap Favourite without following.
      await tester.tap(find.byIcon(Icons.favorite_border_rounded));
      await tester.pumpAndSettle();

      expect(relationsVm.isFavourite('firebase_artist_uid_fav'), isTrue);
      expect(relationsDataSource.favourites, contains('firebase_artist_uid_fav'));
      expect(relationsVm.isFollowing('firebase_artist_uid_fav'), isFalse);
      expect(relationsDataSource.followed, isEmpty);
      expect(find.byIcon(Icons.favorite_rounded), findsOneWidget);
      expect(find.text('Follow'), findsOneWidget);

      // Reopen the profile and confirm favourite state persists.
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(buildApp());
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.favorite_rounded), findsOneWidget);
      expect(find.text('Follow'), findsOneWidget);

      // Unfavourite without affecting Follow.
      await tester.tap(find.byIcon(Icons.favorite_rounded));
      await tester.pumpAndSettle();

      expect(relationsVm.isFavourite('firebase_artist_uid_fav'), isFalse);
      expect(relationsDataSource.favourites, isEmpty);
      expect(find.byIcon(Icons.favorite_border_rounded), findsOneWidget);
      expect(find.text('Follow'), findsOneWidget);
    });

    testWidgets(
        'refreshes ArtistViewProfileViewModel follower count after follow/unfollow',
        (tester) async {
      var followerCount = 0;
      final profileDataSource = _FakeArtistViewProfileRemoteDataSource();
      ArtistViewProfileModel buildModel() => ArtistViewProfileModel.fromFirestore(
            artistId: 'firebase_artist_uid_count',
            userData: {'displayName': 'Luna Rae', 'role': 'artist'},
            artistProfileData: {
              'genre': 'Indie Pop',
              'followersCount': followerCount,
            },
          );
      profileDataSource.resultToReturn = buildModel();

      final relationsDataSource = _FakeArtistRelationsRemoteDataSource();
      final profileVm = ArtistViewProfileViewModel(
        getArtistViewProfileUseCase: GetArtistViewProfileUseCase(
          ArtistViewProfileRepositoryImpl(remoteDataSource: profileDataSource),
        ),
      );
      final relationsVm = ArtistRelationsViewModel(
        repository: ArtistRelationsRepositoryImpl(
          remoteDataSource: relationsDataSource,
        ),
      );
      addTearDown(() {
        profileVm.dispose();
        relationsVm.dispose();
      });

      await relationsVm.loadRelationships();

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<ArtistViewProfileViewModel>.value(
              value: profileVm,
            ),
            ChangeNotifierProvider<ArtistRelationsViewModel>.value(
              value: relationsVm,
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.darkTheme,
            home: const ArtistViewProfileScreen(
              artistId: 'firebase_artist_uid_count',
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.text('Indie Pop • 0 followers'), findsOneWidget);

      // Simulate backend increment on follow.
      followerCount = 1;
      profileDataSource.resultToReturn = buildModel();

      await tester.tap(find.text('Follow'));
      await tester.pumpAndSettle();

      expect(relationsVm.isFollowing('firebase_artist_uid_count'), isTrue);
      expect(find.text('Following'), findsOneWidget);
      expect(find.text('Indie Pop • 1 followers'), findsOneWidget);

      // Simulate backend decrement on unfollow.
      followerCount = 0;
      profileDataSource.resultToReturn = buildModel();

      await tester.tap(find.text('Following'));
      await tester.pumpAndSettle();

      expect(relationsVm.isFollowing('firebase_artist_uid_count'), isFalse);
      expect(find.text('Follow'), findsOneWidget);
      expect(find.text('Indie Pop • 0 followers'), findsOneWidget);
    });
  });
}
