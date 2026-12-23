import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:viva/app/routes/app_routes.dart';
import 'package:viva/app/theme/app_theme.dart';
import 'package:viva/core/errors/failures.dart';
import 'package:viva/features/music_discovery/data/datasources/artist_discovery_remote_datasource.dart';
import 'package:viva/features/music_discovery/data/datasources/artist_relations_remote_datasource.dart';
import 'package:viva/features/music_discovery/data/models/discovered_artist_model.dart';
import 'package:viva/features/music_discovery/data/repositories/artist_discovery_repository_impl.dart';
import 'package:viva/features/music_discovery/data/repositories/artist_relations_repository_impl.dart';
import 'package:viva/features/music_discovery/presentation/pages/following_artists_screen.dart';
import 'package:viva/features/music_discovery/presentation/viewmodels/artist_discovery_viewmodel.dart';
import 'package:viva/features/music_discovery/presentation/viewmodels/artist_relations_viewmodel.dart';

class _FakeArtistDiscoveryRemoteDataSource
    implements ArtistDiscoveryRemoteDataSource {
  List<DiscoveredArtistModel> resultToReturn = const [];
  Object? errorToThrow;
  Completer<void>? pendingCompleter;

  @override
  Future<List<DiscoveredArtistModel>> getArtists() async {
    if (pendingCompleter != null) {
      await pendingCompleter!.future;
    }
    if (errorToThrow != null) {
      throw errorToThrow!;
    }
    return resultToReturn;
  }
}

class _FakeArtistRelationsRemoteDataSource
    implements ArtistRelationsRemoteDataSource {
  final Set<String> followed = <String>{};
  final Set<String> favourites = <String>{};
  Object? loadError;
  Object? unfollowError;
  Object? favouriteError;

  @override
  Future<Set<String>> getFollowedArtistIds() async {
    if (loadError != null) throw loadError!;
    return Set<String>.from(followed);
  }

  @override
  Future<Set<String>> getFavouriteArtistIds() async {
    if (loadError != null) throw loadError!;
    return Set<String>.from(favourites);
  }

  @override
  Future<void> followArtist(String artistId) async {
    followed.add(artistId);
  }

  @override
  Future<void> unfollowArtist(String artistId) async {
    if (unfollowError != null) throw unfollowError!;
    followed.remove(artistId);
  }

  @override
  Future<void> addFavouriteArtist(String artistId) async {
    if (favouriteError != null) throw favouriteError!;
    favourites.add(artistId);
  }

  @override
  Future<void> removeFavouriteArtist(String artistId) async {
    if (favouriteError != null) throw favouriteError!;
    favourites.remove(artistId);
  }
}

void main() {
  Widget buildWithProviders({
    required ArtistDiscoveryViewModel discoveryVm,
    required ArtistRelationsViewModel relationsVm,
    RouteFactory? onGenerateRoute,
  }) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<ArtistDiscoveryViewModel>.value(
          value: discoveryVm,
        ),
        ChangeNotifierProvider<ArtistRelationsViewModel>.value(
          value: relationsVm,
        ),
      ],
      child: MaterialApp(
        theme: AppTheme.darkTheme,
        onGenerateRoute: onGenerateRoute,
        home: const FollowingArtistsScreen(),
      ),
    );
  }

  group('FollowingArtistsScreen', () {
    testWidgets('shows loading indicator while discovery artists are loading',
        (tester) async {
      final completer = Completer<void>();
      final discoveryDataSource = _FakeArtistDiscoveryRemoteDataSource()
        ..pendingCompleter = completer;
      final relationsDataSource = _FakeArtistRelationsRemoteDataSource();

      final discoveryVm = ArtistDiscoveryViewModel(
        repository: ArtistDiscoveryRepositoryImpl(
          remoteDataSource: discoveryDataSource,
        ),
      );
      final relationsVm = ArtistRelationsViewModel(
        repository: ArtistRelationsRepositoryImpl(
          remoteDataSource: relationsDataSource,
        ),
      );
      addTearDown(() {
        discoveryVm.dispose();
        relationsVm.dispose();
      });

      await tester.pumpWidget(
        buildWithProviders(discoveryVm: discoveryVm, relationsVm: relationsVm),
      );
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      completer.complete();
      await tester.pumpAndSettle();

      expect(find.text("You're not following anyone yet."), findsOneWidget);
    });

    testWidgets('shows error state and retries loading when Retry is tapped',
        (tester) async {
      final discoveryDataSource = _FakeArtistDiscoveryRemoteDataSource()
        ..errorToThrow = const ServerFailure(
          'Network error',
          code: 'unavailable',
        );
      final relationsDataSource = _FakeArtistRelationsRemoteDataSource()
        ..followed.add('uid_luna');

      final discoveryVm = ArtistDiscoveryViewModel(
        repository: ArtistDiscoveryRepositoryImpl(
          remoteDataSource: discoveryDataSource,
        ),
      );
      final relationsVm = ArtistRelationsViewModel(
        repository: ArtistRelationsRepositoryImpl(
          remoteDataSource: relationsDataSource,
        ),
      );
      addTearDown(() {
        discoveryVm.dispose();
        relationsVm.dispose();
      });

      await relationsVm.loadRelationships();

      await tester.pumpWidget(
        buildWithProviders(discoveryVm: discoveryVm, relationsVm: relationsVm),
      );
      await tester.pumpAndSettle();

      expect(find.text('Unable to load followed artists'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);

      discoveryDataSource.errorToThrow = null;
      discoveryDataSource.resultToReturn = const [
        DiscoveredArtistModel(
          uid: 'uid_luna',
          displayName: 'Luna Rae',
          genre: 'Indie Pop',
        ),
      ];

      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();

      expect(find.text('Luna Rae'), findsOneWidget);
      expect(find.text('1 followed'), findsOneWidget);
    });

    testWidgets(
        'excludes missing/deleted artist UIDs from list and followed count, and supports search',
        (tester) async {
      final discoveryDataSource = _FakeArtistDiscoveryRemoteDataSource()
        ..resultToReturn = const [
          DiscoveredArtistModel(
            uid: 'uid_luna',
            displayName: 'Luna Rae',
            genre: 'Indie Pop',
          ),
          DiscoveredArtistModel(
            uid: 'uid_not_followed',
            displayName: 'Sora',
            genre: 'Pop',
          ),
        ];
      final relationsDataSource = _FakeArtistRelationsRemoteDataSource()
        ..followed.addAll(['uid_luna', 'uid_deleted_artist'])
        ..favourites.add('uid_luna');

      final discoveryVm = ArtistDiscoveryViewModel(
        repository: ArtistDiscoveryRepositoryImpl(
          remoteDataSource: discoveryDataSource,
        ),
      );
      final relationsVm = ArtistRelationsViewModel(
        repository: ArtistRelationsRepositoryImpl(
          remoteDataSource: relationsDataSource,
        ),
      );
      addTearDown(() {
        discoveryVm.dispose();
        relationsVm.dispose();
      });

      await relationsVm.loadRelationships();

      await tester.pumpWidget(
        buildWithProviders(discoveryVm: discoveryVm, relationsVm: relationsVm),
      );
      await tester.pumpAndSettle();

      expect(find.text('Luna Rae'), findsOneWidget);
      expect(find.text('Sora'), findsNothing);
      expect(find.text('1 followed'), findsOneWidget);
      expect(find.byIcon(Icons.favorite), findsOneWidget);

      // Search with no match shows search empty state.
      await tester.enterText(find.byType(TextField), 'jazz');
      await tester.pumpAndSettle();
      expect(find.text('No followed artists found'), findsOneWidget);

      // Search matching genre restores Luna Rae.
      await tester.enterText(find.byType(TextField), 'indie');
      await tester.pumpAndSettle();
      expect(find.text('Luna Rae'), findsOneWidget);
    });

    testWidgets(
        'confirms unfollow, toggles favourite, handles errors, and navigates to US12 with real UID',
        (tester) async {
      final discoveryDataSource = _FakeArtistDiscoveryRemoteDataSource()
        ..resultToReturn = const [
          DiscoveredArtistModel(
            uid: 'real_artist_uid_42',
            displayName: 'Luna Rae',
            genre: 'Indie Pop',
          ),
        ];
      final relationsDataSource = _FakeArtistRelationsRemoteDataSource()
        ..followed.add('real_artist_uid_42');

      final discoveryVm = ArtistDiscoveryViewModel(
        repository: ArtistDiscoveryRepositoryImpl(
          remoteDataSource: discoveryDataSource,
        ),
      );
      final relationsVm = ArtistRelationsViewModel(
        repository: ArtistRelationsRepositoryImpl(
          remoteDataSource: relationsDataSource,
        ),
      );
      addTearDown(() {
        discoveryVm.dispose();
        relationsVm.dispose();
      });

      await relationsVm.loadRelationships();

      String? navigatedRoute;
      Object? navigatedArgs;

      await tester.pumpWidget(
        buildWithProviders(
          discoveryVm: discoveryVm,
          relationsVm: relationsVm,
          onGenerateRoute: (settings) {
            navigatedRoute = settings.name;
            navigatedArgs = settings.arguments;
            return MaterialPageRoute(
              builder: (_) => const Scaffold(body: Text('US12 Profile')),
            );
          },
        ),
      );
      await tester.pumpAndSettle();

      // Toggle favourite on.
      await tester.tap(find.byIcon(Icons.favorite_border));
      await tester.pumpAndSettle();
      expect(relationsVm.isFavourite('real_artist_uid_42'), isTrue);
      expect(relationsDataSource.favourites, contains('real_artist_uid_42'));
      expect(find.text('Added Luna Rae to favourites'), findsOneWidget);

      // Navigate to US12 with real Firebase UID.
      await tester.tap(find.text('Luna Rae'));
      await tester.pumpAndSettle();
      expect(navigatedRoute, AppRoutes.artistViewProfile);
      expect(navigatedArgs, 'real_artist_uid_42');

      // Pop back to FollowingArtistsScreen.
      Navigator.of(tester.element(find.text('US12 Profile'))).pop();
      await tester.pumpAndSettle();

      // Unfollow failure rolls back and shows error SnackBar.
      relationsDataSource.unfollowError = const ServerFailure(
        'Missing permissions',
        code: 'permission-denied',
      );
      await tester.tap(find.text('Following'));
      await tester.pumpAndSettle();
      expect(find.text('Unfollow Luna Rae?'), findsOneWidget);
      await tester.tap(find.text('Unfollow'));
      await tester.pumpAndSettle();
      expect(relationsVm.isFollowing('real_artist_uid_42'), isTrue);
      expect(find.text('Luna Rae'), findsOneWidget);
      expect(
        find.text('You do not have permission to perform this action.'),
        findsOneWidget,
      );

      // Successful unfollow removes artist and shows empty state.
      relationsDataSource.unfollowError = null;
      await tester.tap(find.text('Following'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Unfollow'));
      await tester.pumpAndSettle();
      expect(relationsVm.isFollowing('real_artist_uid_42'), isFalse);
      expect(relationsDataSource.followed, isNot(contains('real_artist_uid_42')));
      expect(find.text('0 followed'), findsOneWidget);
      expect(find.text("You're not following anyone yet."), findsOneWidget);
    });

    testWidgets('preserves mock fallback when providers are unavailable',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: const FollowingArtistsScreen(),
        ),
      );

      expect(find.text('Following Artists'), findsOneWidget);
      expect(find.text('The Weeknd'), findsOneWidget);
      expect(find.text('Justin Bieber'), findsOneWidget);
    });
  });
}
