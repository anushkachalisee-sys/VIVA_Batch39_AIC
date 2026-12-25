import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:viva/core/errors/failures.dart';
import 'package:viva/features/music_discovery/data/datasources/artist_relations_remote_datasource.dart';
import 'package:viva/features/music_discovery/data/repositories/artist_relations_repository_impl.dart';
import 'package:viva/features/music_discovery/presentation/viewmodels/artist_relations_viewmodel.dart';

class _FakeArtistRelationsRemoteDataSource
    implements ArtistRelationsRemoteDataSource {
  String currentUserId = 'listener_uid_1';
  final Map<String, Set<String>> followedByUser = <String, Set<String>>{};
  final Map<String, Set<String>> favouriteByUser = <String, Set<String>>{};

  Object? loadErrorToThrow;
  Object? followErrorToThrow;
  Object? unfollowErrorToThrow;
  Object? favouriteErrorToThrow;
  Object? unfavouriteErrorToThrow;

  Completer<void>? pendingLoadCompleter;
  Completer<void>? pendingFollowCompleter;
  Completer<void>? pendingFavouriteCompleter;

  int followCalls = 0;
  int unfollowCalls = 0;
  int addFavouriteCalls = 0;
  int removeFavouriteCalls = 0;

  @override
  Future<Set<String>> getFollowedArtistIds() async {
    if (pendingLoadCompleter != null) {
      await pendingLoadCompleter!.future;
    }
    if (loadErrorToThrow != null) {
      throw loadErrorToThrow!;
    }
    return Set<String>.from(followedByUser[currentUserId] ?? const <String>{});
  }

  @override
  Future<Set<String>> getFavouriteArtistIds() async {
    if (loadErrorToThrow != null) {
      throw loadErrorToThrow!;
    }
    return Set<String>.from(favouriteByUser[currentUserId] ?? const <String>{});
  }

  @override
  Future<void> followArtist(String artistId) async {
    followCalls++;
    if (pendingFollowCompleter != null) {
      await pendingFollowCompleter!.future;
    }
    if (followErrorToThrow != null) {
      throw followErrorToThrow!;
    }
    followedByUser.putIfAbsent(currentUserId, () => <String>{}).add(artistId);
  }

  @override
  Future<void> unfollowArtist(String artistId) async {
    unfollowCalls++;
    if (unfollowErrorToThrow != null) {
      throw unfollowErrorToThrow!;
    }
    followedByUser[currentUserId]?.remove(artistId);
  }

  @override
  Future<void> addFavouriteArtist(String artistId) async {
    addFavouriteCalls++;
    if (pendingFavouriteCompleter != null) {
      await pendingFavouriteCompleter!.future;
    }
    if (favouriteErrorToThrow != null) {
      throw favouriteErrorToThrow!;
    }
    favouriteByUser.putIfAbsent(currentUserId, () => <String>{}).add(artistId);
  }

  @override
  Future<void> removeFavouriteArtist(String artistId) async {
    removeFavouriteCalls++;
    if (unfavouriteErrorToThrow != null) {
      throw unfavouriteErrorToThrow!;
    }
    favouriteByUser[currentUserId]?.remove(artistId);
  }
}

void main() {
  late _FakeArtistRelationsRemoteDataSource fakeDataSource;
  late ArtistRelationsRepositoryImpl repository;
  late ArtistRelationsViewModel viewModel;

  setUp(() {
    fakeDataSource = _FakeArtistRelationsRemoteDataSource();
    repository = ArtistRelationsRepositoryImpl(remoteDataSource: fakeDataSource);
    viewModel = ArtistRelationsViewModel(repository: repository);
  });

  tearDown(() {
    viewModel.dispose();
  });

  group('ArtistRelationsViewModel', () {
    test('starts with initial empty state', () {
      expect(viewModel.status, ArtistRelationsStatus.initial);
      expect(viewModel.followedArtistIds, isEmpty);
      expect(viewModel.favouriteArtistIds, isEmpty);
      expect(viewModel.isLoading, isFalse);
      expect(viewModel.hasError, isFalse);
      expect(viewModel.errorMessage, isNull);
      expect(viewModel.isFollowing('artist_uid_1'), isFalse);
      expect(viewModel.isFavourite('artist_uid_1'), isFalse);
    });

    test('loads followed and favourite artist IDs from repository', () async {
      fakeDataSource.followedByUser['listener_uid_1'] = {
        'artist_uid_a',
        'artist_uid_b',
      };
      fakeDataSource.favouriteByUser['listener_uid_1'] = {
        'artist_uid_b',
        'artist_uid_c',
      };

      final future = viewModel.loadRelationships();
      expect(viewModel.isLoading, isTrue);

      await future;

      expect(viewModel.status, ArtistRelationsStatus.success);
      expect(viewModel.isLoading, isFalse);
      expect(viewModel.followedArtistIds, {'artist_uid_a', 'artist_uid_b'});
      expect(viewModel.favouriteArtistIds, {'artist_uid_b', 'artist_uid_c'});
      expect(viewModel.isFollowing('artist_uid_a'), isTrue);
      expect(viewModel.isFavourite('artist_uid_c'), isTrue);
      expect(viewModel.errorMessage, isNull);
    });

    test('follow and unfollow update state optimistically and persist', () async {
      final followCompleter = Completer<void>();
      fakeDataSource.pendingFollowCompleter = followCompleter;

      final followFuture = viewModel.toggleFollow('artist_uid_101');
      // Optimistic state is applied immediately before Firestore completes.
      expect(viewModel.isFollowing('artist_uid_101'), isTrue);
      expect(viewModel.isFollowPending('artist_uid_101'), isTrue);

      // Duplicate concurrent toggle for the same artist is ignored.
      final duplicateResult = await viewModel.toggleFollow('artist_uid_101');
      expect(duplicateResult, isFalse);
      expect(fakeDataSource.followCalls, 1);

      followCompleter.complete();
      final followResult = await followFuture;
      expect(followResult, isTrue);
      expect(viewModel.isFollowPending('artist_uid_101'), isFalse);
      expect(
        fakeDataSource.followedByUser['listener_uid_1'],
        contains('artist_uid_101'),
      );

      fakeDataSource.pendingFollowCompleter = null;
      final unfollowResult = await viewModel.toggleFollow('artist_uid_101');
      expect(unfollowResult, isTrue);
      expect(viewModel.isFollowing('artist_uid_101'), isFalse);
      expect(
        fakeDataSource.followedByUser['listener_uid_1'],
        isNot(contains('artist_uid_101')),
      );
    });

    test('add and remove favourites update state optimistically and persist',
        () async {
      final favCompleter = Completer<void>();
      fakeDataSource.pendingFavouriteCompleter = favCompleter;

      final addFuture = viewModel.toggleFavourite('artist_uid_202');
      expect(viewModel.isFavourite('artist_uid_202'), isTrue);
      expect(viewModel.isFavouritePending('artist_uid_202'), isTrue);

      // Duplicate concurrent toggle for the same artist is ignored.
      final duplicateResult = await viewModel.toggleFavourite('artist_uid_202');
      expect(duplicateResult, isFalse);
      expect(fakeDataSource.addFavouriteCalls, 1);

      favCompleter.complete();
      final addResult = await addFuture;
      expect(addResult, isTrue);
      expect(viewModel.isFavouritePending('artist_uid_202'), isFalse);
      expect(
        fakeDataSource.favouriteByUser['listener_uid_1'],
        contains('artist_uid_202'),
      );

      fakeDataSource.pendingFavouriteCompleter = null;
      final removeResult = await viewModel.toggleFavourite('artist_uid_202');
      expect(removeResult, isTrue);
      expect(viewModel.isFavourite('artist_uid_202'), isFalse);
      expect(
        fakeDataSource.favouriteByUser['listener_uid_1'],
        isNot(contains('artist_uid_202')),
      );
    });

    test('rolls back optimistic follow/unfollow and sets error on failure',
        () async {
      fakeDataSource.followErrorToThrow = const ServerFailure(
        'Missing permissions',
        code: 'permission-denied',
      );

      final followResult = await viewModel.toggleFollow('artist_uid_fail');
      expect(followResult, isFalse);
      expect(viewModel.isFollowing('artist_uid_fail'), isFalse);
      expect(viewModel.hasError, isTrue);
      expect(
        viewModel.errorMessage,
        'You do not have permission to perform this action.',
      );

      // Seed an existing follow and verify unfollow failure rolls back to followed.
      fakeDataSource.followErrorToThrow = null;
      await viewModel.toggleFollow('artist_uid_keep');
      expect(viewModel.isFollowing('artist_uid_keep'), isTrue);

      fakeDataSource.unfollowErrorToThrow = const ServerFailure(
        'Network error',
        code: 'unavailable',
      );
      final unfollowResult = await viewModel.toggleFollow('artist_uid_keep');
      expect(unfollowResult, isFalse);
      expect(viewModel.isFollowing('artist_uid_keep'), isTrue);
      expect(viewModel.hasError, isTrue);
      expect(
        viewModel.errorMessage,
        'Network connection failed. Please check your internet and try again.',
      );
    });

    test('rolls back optimistic favourite/unfavourite and sets error on failure',
        () async {
      fakeDataSource.favouriteErrorToThrow = const ServerFailure(
        'Timed out',
        code: 'timeout',
      );

      final addResult = await viewModel.toggleFavourite('artist_uid_fav_fail');
      expect(addResult, isFalse);
      expect(viewModel.isFavourite('artist_uid_fav_fail'), isFalse);
      expect(viewModel.hasError, isTrue);
      expect(
        viewModel.errorMessage,
        'The request timed out. Please try again.',
      );

      // Seed an existing favourite and verify removal failure rolls back.
      fakeDataSource.favouriteErrorToThrow = null;
      await viewModel.toggleFavourite('artist_uid_fav_keep');
      expect(viewModel.isFavourite('artist_uid_fav_keep'), isTrue);

      fakeDataSource.unfavouriteErrorToThrow = const ServerFailure(
        'Missing permissions',
        code: 'permission-denied',
      );
      final removeResult =
          await viewModel.toggleFavourite('artist_uid_fav_keep');
      expect(removeResult, isFalse);
      expect(viewModel.isFavourite('artist_uid_fav_keep'), isTrue);
      expect(viewModel.hasError, isTrue);
    });

    test('clears relationship state when user signs out', () async {
      fakeDataSource.followedByUser['listener_uid_1'] = {'artist_uid_1'};
      fakeDataSource.favouriteByUser['listener_uid_1'] = {'artist_uid_2'};

      viewModel.syncWithAuthenticatedUser('listener_uid_1');
      await Future<void>.delayed(Duration.zero);

      expect(viewModel.followedArtistIds, {'artist_uid_1'});
      expect(viewModel.favouriteArtistIds, {'artist_uid_2'});

      viewModel.syncWithAuthenticatedUser(null);
      await Future<void>.delayed(Duration.zero);

      expect(viewModel.activeUid, isNull);
      expect(viewModel.status, ArtistRelationsStatus.initial);
      expect(viewModel.followedArtistIds, isEmpty);
      expect(viewModel.favouriteArtistIds, isEmpty);
      expect(viewModel.errorMessage, isNull);
    });

    test('reloads relationships when switching between authenticated users',
        () async {
      fakeDataSource.followedByUser['listener_uid_1'] = {'artist_from_user_1'};
      fakeDataSource.favouriteByUser['listener_uid_1'] = {'fav_from_user_1'};
      fakeDataSource.followedByUser['listener_uid_2'] = {'artist_from_user_2'};
      fakeDataSource.favouriteByUser['listener_uid_2'] = {'fav_from_user_2'};

      fakeDataSource.currentUserId = 'listener_uid_1';
      viewModel.syncWithAuthenticatedUser('listener_uid_1');
      await Future<void>.delayed(Duration.zero);

      expect(viewModel.followedArtistIds, {'artist_from_user_1'});
      expect(viewModel.favouriteArtistIds, {'fav_from_user_1'});

      // Switch to user 2.
      fakeDataSource.currentUserId = 'listener_uid_2';
      viewModel.syncWithAuthenticatedUser('listener_uid_2');
      await Future<void>.delayed(Duration.zero);

      expect(viewModel.activeUid, 'listener_uid_2');
      expect(viewModel.followedArtistIds, {'artist_from_user_2'});
      expect(viewModel.favouriteArtistIds, {'fav_from_user_2'});
    });

    test('discards stale in-flight load when user signs out mid-request',
        () async {
      final slowLoadCompleter = Completer<void>();
      fakeDataSource.pendingLoadCompleter = slowLoadCompleter;
      fakeDataSource.followedByUser['listener_uid_1'] = {'stale_artist'};

      final loadFuture = viewModel.loadRelationships();
      expect(viewModel.isLoading, isTrue);

      viewModel.syncWithAuthenticatedUser(null);
      slowLoadCompleter.complete();
      await loadFuture;

      expect(viewModel.followedArtistIds, isEmpty);
      expect(viewModel.status, ArtistRelationsStatus.initial);
    });

    test('rejects empty, whitespace, and numeric mock artist IDs', () async {
      for (final invalidId in ['', '   ', '1', '42']) {
        final followResult = await viewModel.toggleFollow(invalidId);
        expect(followResult, isFalse);
        expect(viewModel.hasError, isTrue);
        expect(viewModel.errorMessage, isNotNull);

        final favResult = await viewModel.toggleFavourite(invalidId);
        expect(favResult, isFalse);
        expect(viewModel.hasError, isTrue);
        expect(viewModel.errorMessage, isNotNull);
      }

      expect(fakeDataSource.followCalls, 0);
      expect(fakeDataSource.unfollowCalls, 0);
      expect(fakeDataSource.addFavouriteCalls, 0);
      expect(fakeDataSource.removeFavouriteCalls, 0);
      expect(viewModel.followedArtistIds, isEmpty);
      expect(viewModel.favouriteArtistIds, isEmpty);
    });
  });
}
