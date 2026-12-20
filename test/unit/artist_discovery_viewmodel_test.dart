import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:viva/app/routes/app_routes.dart';
import 'package:viva/app/theme/app_theme.dart';
import 'package:viva/core/errors/failures.dart';
import 'package:viva/features/music_discovery/data/datasources/artist_discovery_remote_datasource.dart';
import 'package:viva/features/music_discovery/data/models/artist_item.dart';
import 'package:viva/features/music_discovery/data/models/discovered_artist_model.dart';
import 'package:viva/features/music_discovery/data/repositories/artist_discovery_repository_impl.dart';
import 'package:viva/features/music_discovery/presentation/pages/discover_artists_screen.dart';
import 'package:viva/features/music_discovery/presentation/viewmodels/artist_discovery_viewmodel.dart';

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
  });
}
