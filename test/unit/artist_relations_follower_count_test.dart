import 'package:flutter_test/flutter_test.dart';
import 'package:viva/features/artist_view_profile/data/models/artist_view_profile_model.dart';
import 'package:viva/features/music_discovery/data/datasources/artist_relations_remote_datasource.dart';

/// In-memory [FollowTransactionStore] that enforces Firestore's
/// all-reads-before-writes invariant and supports merge semantics.
class _InMemoryFollowTransactionStore implements FollowTransactionStore {
  final Map<String, Map<String, dynamic>> docs;
  bool _hasWritten = false;

  _InMemoryFollowTransactionStore([Map<String, Map<String, dynamic>>? initial])
      : docs = initial ?? <String, Map<String, dynamic>>{};

  void resetTurn() {
    _hasWritten = false;
  }

  @override
  Future<FollowTransactionSnapshot> getDoc(String path) async {
    if (_hasWritten) {
      throw StateError('Firestore transaction read attempted after write: $path');
    }
    final data = docs[path];
    return FollowTransactionSnapshot(
      exists: data != null,
      data: data == null ? null : Map<String, dynamic>.from(data),
    );
  }

  @override
  void setDoc(String path, Map<String, dynamic> data, {bool merge = false}) {
    _hasWritten = true;
    if (merge && docs.containsKey(path)) {
      docs[path] = {
        ...docs[path]!,
        ...data,
      };
    } else {
      docs[path] = Map<String, dynamic>.from(data);
    }
  }

  @override
  void deleteDoc(String path) {
    _hasWritten = true;
    docs.remove(path);
  }
}

void main() {
  const listenerA = 'listener_uid_a';
  const listenerB = 'listener_uid_b';
  const artistUid = 'artist_uid_1';

  const followingPathA = 'users/$listenerA/following_artists/$artistUid';
  const reversePathA = 'users/$artistUid/followers/$listenerA';
  const followingPathB = 'users/$listenerB/following_artists/$artistUid';
  const reversePathB = 'users/$artistUid/followers/$listenerB';
  const artistProfilePath = 'artistProfiles/$artistUid';

  group('ArtistRelationsRemoteDataSourceImpl transactional follow/unfollow', () {
    test('1. First follow creates both records and increments once', () async {
      final store = _InMemoryFollowTransactionStore({
        artistProfilePath: {'uid': artistUid, 'followersCount': 0},
      });

      await ArtistRelationsRemoteDataSourceImpl.runFollowTransaction(
        store: store,
        listenerUid: listenerA,
        artistId: artistUid,
        timestampValue: 'ts1',
      );

      expect(store.docs[followingPathA]?['artistId'], artistUid);
      expect(store.docs[reversePathA]?['followerId'], listenerA);
      expect(store.docs[artistProfilePath]?['followersCount'], 1);
    });

    test('2. Repeated follow does not increment again', () async {
      final store = _InMemoryFollowTransactionStore({
        followingPathA: {'artistId': artistUid},
        reversePathA: {'followerId': listenerA},
        artistProfilePath: {'followersCount': 1},
      });

      await ArtistRelationsRemoteDataSourceImpl.runFollowTransaction(
        store: store,
        listenerUid: listenerA,
        artistId: artistUid,
        timestampValue: 'ts2',
      );

      expect(store.docs[followingPathA], isNotNull);
      expect(store.docs[reversePathA], isNotNull);
      expect(store.docs[artistProfilePath]?['followersCount'], 1);
    });

    test('3. Missing reverse record is repaired without double-counting', () async {
      final store = _InMemoryFollowTransactionStore({
        followingPathA: {'artistId': artistUid},
        artistProfilePath: {'followersCount': 3},
      });

      await ArtistRelationsRemoteDataSourceImpl.runFollowTransaction(
        store: store,
        listenerUid: listenerA,
        artistId: artistUid,
        timestampValue: 'ts3',
      );

      expect(store.docs[followingPathA], isNotNull);
      expect(store.docs[reversePathA]?['followerId'], listenerA);
      expect(store.docs[artistProfilePath]?['followersCount'], 3);
    });

    test('4. Missing following record is recreated and increments once', () async {
      final store = _InMemoryFollowTransactionStore({
        reversePathA: {'followerId': listenerA},
        artistProfilePath: {'followersCount': 2},
      });

      await ArtistRelationsRemoteDataSourceImpl.runFollowTransaction(
        store: store,
        listenerUid: listenerA,
        artistId: artistUid,
        timestampValue: 'ts4',
      );

      expect(store.docs[followingPathA]?['artistId'], artistUid);
      expect(store.docs[reversePathA], isNotNull);
      expect(store.docs[artistProfilePath]?['followersCount'], 3);
    });

    test('5. Unfollow deletes both records and decrements once', () async {
      final store = _InMemoryFollowTransactionStore({
        followingPathA: {'artistId': artistUid},
        reversePathA: {'followerId': listenerA},
        artistProfilePath: {'followersCount': 1},
      });

      await ArtistRelationsRemoteDataSourceImpl.runUnfollowTransaction(
        store: store,
        listenerUid: listenerA,
        artistId: artistUid,
        timestampValue: 'ts5',
      );

      expect(store.docs[followingPathA], isNull);
      expect(store.docs[reversePathA], isNull);
      expect(store.docs[artistProfilePath]?['followersCount'], 0);
    });

    test('6. Repeated unfollow does not produce a negative count', () async {
      final store = _InMemoryFollowTransactionStore({
        artistProfilePath: {'followersCount': 0},
      });

      await ArtistRelationsRemoteDataSourceImpl.runUnfollowTransaction(
        store: store,
        listenerUid: listenerA,
        artistId: artistUid,
        timestampValue: 'ts6',
      );

      expect(store.docs[followingPathA], isNull);
      expect(store.docs[reversePathA], isNull);
      expect(store.docs[artistProfilePath]?['followersCount'], 0);
    });

    test('7. Reverse-only stale records are cleaned without decrementing', () async {
      final store = _InMemoryFollowTransactionStore({
        reversePathA: {'followerId': listenerA},
        artistProfilePath: {'followersCount': 5},
      });

      await ArtistRelationsRemoteDataSourceImpl.runUnfollowTransaction(
        store: store,
        listenerUid: listenerA,
        artistId: artistUid,
        timestampValue: 'ts7',
      );

      expect(store.docs[followingPathA], isNull);
      expect(store.docs[reversePathA], isNull);
      expect(store.docs[artistProfilePath]?['followersCount'], 5);
    });

    test('8. Two different listeners following the same artist produce count 2',
        () async {
      final store = _InMemoryFollowTransactionStore({
        artistProfilePath: {'followersCount': 0},
      });

      await ArtistRelationsRemoteDataSourceImpl.runFollowTransaction(
        store: store,
        listenerUid: listenerA,
        artistId: artistUid,
        timestampValue: 'ts_a',
      );
      store.resetTurn();

      await ArtistRelationsRemoteDataSourceImpl.runFollowTransaction(
        store: store,
        listenerUid: listenerB,
        artistId: artistUid,
        timestampValue: 'ts_b',
      );

      expect(store.docs[followingPathA], isNotNull);
      expect(store.docs[reversePathA], isNotNull);
      expect(store.docs[followingPathB], isNotNull);
      expect(store.docs[reversePathB], isNotNull);
      expect(store.docs[artistProfilePath]?['followersCount'], 2);
    });

    test('9. Artist profile with followersCount: 0 maps to "0 followers"', () {
      final model = ArtistViewProfileModel.fromFirestore(
        artistId: artistUid,
        userData: {'displayName': 'Luna Rae', 'role': 'artist'},
        artistProfileData: {'genre': 'Indie Pop', 'followersCount': 0},
      );

      expect(model.followersLabel, '0 followers');
    });
  });
}
