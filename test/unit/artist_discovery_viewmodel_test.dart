import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:viva/app/routes/app_routes.dart';
import 'package:viva/app/theme/app_theme.dart';
import 'package:viva/core/errors/failures.dart';
import 'package:viva/features/music_discovery/data/datasources/artist_discovery_remote_datasource.dart';
import 'package:viva/features/music_discovery/data/datasources/artist_relations_remote_datasource.dart';
import 'package:viva/features/music_discovery/data/models/artist_item.dart';
import 'package:viva/features/music_discovery/data/models/discovered_artist_model.dart';
import 'package:viva/features/music_discovery/data/repositories/artist_discovery_repository_impl.dart';
import 'package:viva/features/music_discovery/data/repositories/artist_relations_repository_impl.dart';
import 'package:viva/features/music_discovery/presentation/pages/discover_artists_screen.dart';
import 'package:viva/features/music_discovery/presentation/viewmodels/artist_discovery_viewmodel.dart';
import 'package:viva/features/music_discovery/presentation/viewmodels/artist_relations_viewmodel.dart';

class _FakeArtistDiscoveryRemoteDataSource
    implements ArtistDiscoveryRemoteDataSource {
  List<DiscoveredArtistModel> resultToReturn = const [];
  Object? errorToThrow;

  @override
  Future<List<DiscoveredArtistModel>> getArtists() async {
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
  Object? followError;
  Object? unfollowError;
  Object? favouriteError;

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
    if (favouriteError != null) throw favouriteError!;
    favourites.add(artistId);
  }

  @override
  Future<void> removeFavouriteArtist(String artistId) async {
    favourites.remove(artistId);
  }
}

void main() {
  group('DiscoveredArtistModel.fromFirestore', () {
    test('maps users and artistProfiles with real Firebase UID', () {
      final model = DiscoveredArtistModel.fromFirestore(
        uid: 'firebase_uid_abc',
        userData: {
          'uid': 'firebase_uid_abc',
          'displayName': 'Luna Rae',
          'photoUrl': 'https://example.com/luna.jpg',
          'role': 'artist',
        },
        artistProfileData: {
          'uid': 'firebase_uid_abc',
          'bio': 'Dreamy indie pop artist.',
          'genre': 'Indie Pop',
          'artistType': 'Solo',
          'followersCount': 12400,
        },
      );

      expect(model.uid, 'firebase_uid_abc');
      expect(model.displayName, 'Luna Rae');
      expect(model.photoUrl, 'https://example.com/luna.jpg');
      expect(model.bio, 'Dreamy indie pop artist.');
      expect(model.genre, 'Indie Pop');
      expect(model.artistType, 'Solo');
      expect(model.followersLabel, '12.4K followers');

      final item = ArtistItem.fromDiscoveredArtist(model);
      expect(item.id, 'firebase_uid_abc');
      expect(item.isFirestoreBacked, isTrue);
    });

    test('handles missing artistProfiles document safely', () {
      final model = DiscoveredArtistModel.fromFirestore(
        uid: 'firebase_uid_only_user',
        userData: {
          'displayName': 'Nova',
          'role': 'artist',
        },
        artistProfileData: null,
      );

      expect(model.uid, 'firebase_uid_only_user');
      expect(model.displayName, 'Nova');
      expect(model.photoUrl, isNull);
      expect(model.bio, isNull);
      expect(model.genre, 'Music Artist');
      expect(model.followersLabel, '0 followers');
    });
  });

  group('ArtistDiscoveryViewModel', () {
    late _FakeArtistDiscoveryRemoteDataSource fakeDataSource;
    late ArtistDiscoveryRepositoryImpl repository;
    late ArtistDiscoveryViewModel viewModel;

    setUp(() {
      fakeDataSource = _FakeArtistDiscoveryRemoteDataSource();
      repository = ArtistDiscoveryRepositoryImpl(
        remoteDataSource: fakeDataSource,
      );
      viewModel = ArtistDiscoveryViewModel(repository: repository);
    });

    tearDown(() {
      viewModel.dispose();
    });

    test('transitions from loading to success with real Firebase UIDs',
        () async {
      fakeDataSource.resultToReturn = const [
        DiscoveredArtistModel(
          uid: 'uid_artist_1',
          displayName: 'Aria',
          genre: 'Pop',
        ),
        DiscoveredArtistModel(
          uid: 'uid_artist_2',
          displayName: 'Sora',
          genre: 'Indie',
        ),
      ];

      final future = viewModel.loadArtists();
      expect(viewModel.isLoading, isTrue);

      final items = await future;
      expect(viewModel.status, ArtistDiscoveryStatus.success);
      expect(items.length, 2);
      expect(items[0].id, 'uid_artist_1');
      expect(items[0].isFirestoreBacked, isTrue);
      expect(items[1].id, 'uid_artist_2');
    });

    test('transitions to empty when no artists exist', () async {
      fakeDataSource.resultToReturn = const [];

      await viewModel.loadArtists();

      expect(viewModel.status, ArtistDiscoveryStatus.empty);
      expect(viewModel.isEmpty, isTrue);
      expect(viewModel.artists, isEmpty);
    });

    test('transitions to error with mapped message on ServerFailure', () async {
      fakeDataSource.errorToThrow = const ServerFailure(
        'Missing permissions',
        code: 'permission-denied',
      );

      await viewModel.loadArtists();

      expect(viewModel.status, ArtistDiscoveryStatus.error);
      expect(viewModel.hasError, isTrue);
      expect(
        viewModel.errorMessage,
        'You do not have permission to perform this action.',
      );
    });
  });

  group('DiscoverArtistsScreen integration', () {
    testWidgets('renders mock artists when no Provider is present',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: const DiscoverArtistsScreen(),
        ),
      );

      expect(find.text('Discover Artists'), findsOneWidget);
      expect(find.text('The Weeknd'), findsWidgets);
    });

    testWidgets(
        'renders Firestore artists and navigates to US12 with real Firebase UID',
        (tester) async {
      final fakeDataSource = _FakeArtistDiscoveryRemoteDataSource()
        ..resultToReturn = const [
          DiscoveredArtistModel(
            uid: 'real_firebase_uid_999',
            displayName: 'Luna Rae',
            genre: 'Indie Pop',
            bio: 'Atmospheric indie pop',
          ),
        ];
      final vm = ArtistDiscoveryViewModel(
        repository: ArtistDiscoveryRepositoryImpl(
          remoteDataSource: fakeDataSource,
        ),
      );
      addTearDown(vm.dispose);

      String? navigatedRoute;
      Object? navigatedArgs;

      await tester.pumpWidget(
        ChangeNotifierProvider<ArtistDiscoveryViewModel>.value(
          value: vm,
          child: MaterialApp(
            theme: AppTheme.darkTheme,
            onGenerateRoute: (settings) {
              navigatedRoute = settings.name;
              navigatedArgs = settings.arguments;
              return MaterialPageRoute(
                builder: (_) => const Scaffold(body: Text('US12 Target')),
              );
            },
            home: const DiscoverArtistsScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Luna Rae'), findsOneWidget);
      await tester.tap(find.text('Luna Rae'));
      await tester.pumpAndSettle();

      expect(navigatedRoute, AppRoutes.artistViewProfile);
      expect(navigatedArgs, 'real_firebase_uid_999');
    });

    testWidgets(
        'renders hydrated following/favourite states and toggles them via ArtistRelationsViewModel',
        (tester) async {
      final discoveryDataSource = _FakeArtistDiscoveryRemoteDataSource()
        ..resultToReturn = const [
          DiscoveredArtistModel(
            uid: 'artist_uid_1',
            displayName: 'Luna Rae',
            genre: 'Indie Pop',
            isFeatured: true,
          ),
          DiscoveredArtistModel(
            uid: 'artist_uid_2',
            displayName: 'Nova Pulse',
            genre: 'Electronic',
            isFeatured: false,
          ),
        ];
      final relationsDataSource = _FakeArtistRelationsRemoteDataSource()
        ..followed.add('artist_uid_1')
        ..favourites.add('artist_uid_1');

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
        MultiProvider(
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
            home: const DiscoverArtistsScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Hydrated states: Luna Rae is Following + Favourited; Nova Pulse is Follow + not Favourited.
      expect(find.text('Following'), findsOneWidget);
      expect(find.text('Follow'), findsOneWidget);
      expect(find.byIcon(Icons.favorite), findsOneWidget);
      expect(find.byIcon(Icons.favorite_border), findsNWidgets(2)); // header + Nova Pulse

      // Follow Nova Pulse.
      final followButton = find.text('Follow');
      await tester.ensureVisible(followButton);
      await tester.tap(followButton);
      await tester.pumpAndSettle();
      expect(relationsVm.isFollowing('artist_uid_2'), isTrue);
      expect(relationsDataSource.followed, contains('artist_uid_2'));
      expect(find.text('Following Nova Pulse'), findsOneWidget);
      expect(find.text('Following'), findsNWidgets(2));

      // Unfollow Luna Rae.
      final unfollowButton = find.text('Following').first;
      await tester.ensureVisible(unfollowButton);
      await tester.tap(unfollowButton);
      await tester.pumpAndSettle();
      expect(relationsVm.isFollowing('artist_uid_1'), isFalse);
      expect(relationsDataSource.followed, isNot(contains('artist_uid_1')));
      expect(find.text('Unfollowed Luna Rae'), findsOneWidget);

      // Add Nova Pulse to favourites (the second favorite_border icon, after the header button).
      final favAddButton = find.byIcon(Icons.favorite_border).last;
      await tester.ensureVisible(favAddButton);
      await tester.tap(favAddButton);
      await tester.pumpAndSettle();
      expect(relationsVm.isFavourite('artist_uid_2'), isTrue);
      expect(relationsDataSource.favourites, contains('artist_uid_2'));
      expect(find.text('Added Nova Pulse to favourites'), findsOneWidget);

      // Remove Luna Rae from favourites.
      final favRemoveButton = find.byIcon(Icons.favorite).first;
      await tester.ensureVisible(favRemoveButton);
      await tester.tap(favRemoveButton);
      await tester.pumpAndSettle();
      expect(relationsVm.isFavourite('artist_uid_1'), isFalse);
      expect(relationsDataSource.favourites, isNot(contains('artist_uid_1')));
      expect(find.text('Removed Luna Rae from favourites'), findsOneWidget);
    });

    testWidgets(
        'shows error SnackBar and rolls back UI when ArtistRelationsViewModel fails',
        (tester) async {
      final discoveryDataSource = _FakeArtistDiscoveryRemoteDataSource()
        ..resultToReturn = const [
          DiscoveredArtistModel(
            uid: 'artist_uid_err',
            displayName: 'Echo Lane',
            genre: 'Pop',
          ),
        ];
      final relationsDataSource = _FakeArtistRelationsRemoteDataSource()
        ..followError = const ServerFailure(
          'Missing permissions',
          code: 'permission-denied',
        );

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
        MultiProvider(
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
            home: const DiscoverArtistsScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      await tester.tap(find.text('Follow'));
      await tester.pumpAndSettle();

      expect(relationsVm.isFollowing('artist_uid_err'), isFalse);
      expect(find.text('Follow'), findsOneWidget);
      expect(
        find.text('You do not have permission to perform this action.'),
        findsOneWidget,
      );
    });

    testWidgets('preserves in-memory mock follow toggle when no providers exist',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: const DiscoverArtistsScreen(),
        ),
      );

      // Mock fallback: Ariana Grande starts with Follow.
      final mockFollowButton = find.text('Follow').first;
      expect(mockFollowButton, findsOneWidget);
      await tester.ensureVisible(mockFollowButton);
      await tester.tap(mockFollowButton);
      await tester.pump();

      expect(find.text('Following Ariana Grande'), findsOneWidget);
    });
  });
}
