import 'package:flutter_test/flutter_test.dart';
import 'package:viva/core/errors/failures.dart';
import 'package:viva/features/artist_dashboard/data/artist_post_model.dart';
import 'package:viva/features/artist_dashboard/data/datasources/artist_post_remote_datasource.dart';
import 'package:viva/features/artist_view_profile/data/datasources/artist_view_profile_remote_datasource.dart';
import 'package:viva/features/artist_view_profile/data/models/artist_view_profile_model.dart';
import 'package:viva/features/artist_view_profile/data/repositories/artist_view_profile_repository_impl.dart';
import 'package:viva/features/artist_view_profile/domain/entities/artist_view_profile_entity.dart';
import 'package:viva/features/artist_view_profile/domain/usecases/get_artist_view_profile.dart';
import 'package:viva/features/artist_view_profile/presentation/viewmodels/artist_view_profile_viewmodel.dart';

class _FakeArtistViewProfileRemoteDataSource
    implements ArtistViewProfileRemoteDataSource {
  ArtistViewProfileModel? resultToReturn;
  Object? errorToThrow;
  final List<String?> requestedArtistIds = <String?>[];

  @override
  Future<ArtistViewProfileModel?> getArtistViewProfile({
    String? artistId,
  }) async {
    requestedArtistIds.add(artistId);
    if (errorToThrow != null) {
      throw errorToThrow!;
    }
    return resultToReturn;
  }
}

void main() {
  group('ArtistViewProfileModel.fromFirestore', () {
    test('maps users and artistProfiles documents with missing optional sections',
        () {
      final model = ArtistViewProfileModel.fromFirestore(
        artistId: 'artist_123',
        userData: {
          'uid': 'artist_123',
          'displayName': 'Luna Rae',
          'photoUrl': 'https://example.com/avatar.jpg',
          'role': 'artist',
        },
        artistProfileData: {
          'uid': 'artist_123',
          'genre': 'Indie Pop / Dream Pop',
          'bio': 'Dreamy soundscapes from Kathmandu.',
          'followersCount': 12400,
          'isVerified': true,
        },
      );

      expect(model.id, 'artist_123');
      expect(model.name, 'Luna Rae');
      expect(model.genre, 'Indie Pop / Dream Pop');
      expect(model.genreBadge, 'INDIE POP');
      expect(model.followersLabel, '12.4K followers');
      expect(model.isVerified, isTrue);
      expect(model.bio, 'Dreamy soundscapes from Kathmandu.');
      expect(model.avatarAssetPath, 'https://example.com/avatar.jpg');
      expect(model.coverAssetPath, 'https://example.com/avatar.jpg');
      expect(model.popularSongs, isEmpty);
      expect(model.latestUpdates, isEmpty);
      expect(model.upcomingEvents, isEmpty);
      expect(model.community.name, 'Luna Rae Community');
      expect(model.community.fansCountLabel, '0 fans');
    });

    test('maps song, update, community, and event documents with defaults', () {
      final song = ArtistViewProfileModel.songFromMap(
        {'title': 'Midnight Echo', 'popularityScore': 91},
        documentId: 'song_1',
        fallbackArtistName: 'Luna Rae',
      );
      expect(song.id, 'song_1');
      expect(song.title, 'Midnight Echo');
      expect(song.artistName, 'Luna Rae');
      expect(song.albumTitle, 'Single');
      expect(song.popularityScore, 91);

      final update = ArtistViewProfileModel.updateFromMap(
        {'content': 'New single Friday!', 'likesCount': 42, 'commentsCount': 5},
        documentId: 'post_1',
        fallbackAuthorName: 'Luna Rae',
      );
      expect(update.id, 'post_1');
      expect(update.authorName, 'Luna Rae');
      expect(update.content, 'New single Friday!');
      expect(update.likesCount, 42);
      expect(update.commentsCount, 5);

      final community = ArtistViewProfileModel.communityFromMap(
        {'fansCount': 2500},
        documentId: 'comm_1',
        fallbackArtistName: 'Luna Rae',
      );
      expect(community.id, 'comm_1');
      expect(community.name, 'Luna Rae Community');
      expect(community.fansCountLabel, '2.5K fans');

      final event = ArtistViewProfileModel.eventFromMap(
        {'title': 'Live Acoustic Night', 'venue': 'Patan Durbar'},
        documentId: 'evt_1',
      );
      expect(event.id, 'evt_1');
      expect(event.title, 'Live Acoustic Night');
      expect(event.venue, 'Patan Durbar');
      expect(event.month, 'TBA');
    });
  });

  group('artist_posts integration mapping', () {
    test('datasource uses artist_posts collection', () {
      expect(
        ArtistViewProfileRemoteDataSourceImpl.postsCollection,
        ArtistPostRemoteDataSourceImpl.collectionName,
      );
      expect(
        ArtistViewProfileRemoteDataSourceImpl.postsCollection,
        'artist_posts',
      );
    });

    test(
        'excludes drafts, sorts by publishedAt descending with createdAt fallback, and maps ArtistPostModel fields',
        () {
      final now = DateTime.now();
      final olderPublished = ArtistPostModel(
        postId: 'post_older',
        artistId: 'artist_1',
        artistName: 'Luna Rae',
        artistAvatarUrl: 'https://example.com/luna.jpg',
        content: 'Older published announcement',
        category: 'Announcement',
        mediaUrls: const ['https://example.com/media1.jpg'],
        isDraft: false,
        createdAt: now.subtract(const Duration(days: 5)),
        updatedAt: now.subtract(const Duration(days: 5)),
        publishedAt: now.subtract(const Duration(days: 3)),
      );
      final newerFallback = ArtistPostModel(
        postId: 'post_newer',
        artistId: 'artist_1',
        artistName: null,
        artistAvatarUrl: null,
        content: 'Newer post without publishedAt',
        category: 'New Release',
        isDraft: false,
        createdAt: now.subtract(const Duration(hours: 2)),
        updatedAt: now.subtract(const Duration(hours: 2)),
        publishedAt: null,
      );
      final draftPost = ArtistPostModel(
        postId: 'post_draft',
        artistId: 'artist_1',
        artistName: 'Luna Rae',
        content: 'Secret draft post',
        category: 'Announcement',
        isDraft: true,
        createdAt: now,
        updatedAt: now,
        publishedAt: null,
      );

      final updates = ArtistViewProfileModel.mapPublishedArtistPosts(
        [
          (post: olderPublished, rawData: const {'likesCount': 15}),
          (post: draftPost, rawData: const <String, dynamic>{}),
          (post: newerFallback, rawData: const <String, dynamic>{}),
        ],
        fallbackAuthorName: 'Fallback Artist',
        fallbackAvatarPath: 'https://example.com/fallback.jpg',
      );

      expect(updates.length, 2);
      expect(updates.any((u) => u.id == 'post_draft'), isFalse);

      expect(updates[0].id, 'post_newer');
      expect(updates[0].authorName, 'Fallback Artist');
      expect(updates[0].authorAvatarPath, 'https://example.com/fallback.jpg');
      expect(updates[0].content, 'Newer post without publishedAt');
      expect(updates[0].postedAt, '2h ago');
      expect(updates[0].likesCount, 0);
      expect(updates[0].commentsCount, 0);

      expect(updates[1].id, 'post_older');
      expect(updates[1].authorName, 'Luna Rae');
      expect(updates[1].authorAvatarPath, 'https://example.com/luna.jpg');
      expect(updates[1].content, 'Older published announcement');
      expect(updates[1].postedAt, '3 days ago');
      expect(updates[1].likesCount, 15);
    });

    test('updateFromMap handles artist_posts fields and missing optional fields',
        () {
      final now = DateTime.now();
      final mapped = ArtistViewProfileModel.updateFromMap(
        {
          'postId': 'p_100',
          'artistName': 'Aria',
          'artistAvatarUrl': 'https://example.com/aria.jpg',
          'content': 'Tour dates soon!',
          'publishedAt': now.subtract(const Duration(days: 1)).toIso8601String(),
          'createdAt': now.subtract(const Duration(days: 4)).toIso8601String(),
        },
        documentId: '',
        fallbackAuthorName: 'Fallback',
      );

      expect(mapped.id, 'p_100');
      expect(mapped.authorName, 'Aria');
      expect(mapped.authorAvatarPath, 'https://example.com/aria.jpg');
      expect(mapped.content, 'Tour dates soon!');
      expect(mapped.postedAt, '1 day ago');
      expect(mapped.likesCount, 0);
      expect(mapped.commentsCount, 0);
    });
  });

  group('ArtistViewProfileViewModel', () {
    late _FakeArtistViewProfileRemoteDataSource fakeDataSource;
    late ArtistViewProfileRepositoryImpl repository;
    late GetArtistViewProfileUseCase useCase;
    late ArtistViewProfileViewModel viewModel;

    setUp(() {
      fakeDataSource = _FakeArtistViewProfileRemoteDataSource();
      repository = ArtistViewProfileRepositoryImpl(
        remoteDataSource: fakeDataSource,
      );
      useCase = GetArtistViewProfileUseCase(repository);
      viewModel = ArtistViewProfileViewModel(
        getArtistViewProfileUseCase: useCase,
      );
    });

    tearDown(() {
      viewModel.dispose();
    });

    test('transitions from loading to success when artist profile exists',
        () async {
      fakeDataSource.resultToReturn = ArtistViewProfileModel.fromFirestore(
        artistId: 'artist_1',
        userData: {'displayName': 'Aria', 'role': 'artist'},
        artistProfileData: {'genre': 'Pop', 'bio': 'Pop artist'},
      );

      final future = viewModel.loadProfile(artistId: 'artist_1');
      expect(viewModel.isLoading, isTrue);

      final result = await future;
      expect(result, isA<ArtistViewProfileEntity>());
      expect(viewModel.status, ArtistViewProfileStatus.success);
      expect(viewModel.profile?.id, 'artist_1');
      expect(viewModel.profile?.name, 'Aria');
      expect(viewModel.errorMessage, isNull);
    });

    test('transitions to empty when artist profile is not found', () async {
      fakeDataSource.resultToReturn = null;

      await viewModel.loadProfile(artistId: 'missing_artist');

      expect(viewModel.status, ArtistViewProfileStatus.empty);
      expect(viewModel.isEmpty, isTrue);
      expect(viewModel.profile, isNull);
      expect(viewModel.errorMessage, isNull);
    });

    test('transitions to error with mapped message on ServerFailure', () async {
      fakeDataSource.errorToThrow = const ServerFailure(
        'Missing permissions',
        code: 'permission-denied',
      );

      await viewModel.loadProfile(artistId: 'artist_1');

      expect(viewModel.status, ArtistViewProfileStatus.error);
      expect(viewModel.hasError, isTrue);
      expect(
        viewModel.errorMessage,
        'You do not have permission to perform this action.',
      );
    });

    test('refreshProfile reloads using activeArtistId', () async {
      fakeDataSource.resultToReturn = ArtistViewProfileModel.fromFirestore(
        artistId: 'artist_99',
        userData: {'displayName': 'Nova', 'role': 'artist'},
      );

      await viewModel.loadProfile(artistId: 'artist_99');
      await viewModel.refreshProfile();

      expect(fakeDataSource.requestedArtistIds, ['artist_99', 'artist_99']);
      expect(viewModel.isSuccess, isTrue);
    });
  });
}
