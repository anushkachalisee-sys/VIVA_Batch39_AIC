import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:viva/features/listener_profile/data/datasources/listener_profile_remote_datasource.dart';
import 'package:viva/features/listener_profile/data/models/listener_profile_model.dart';
import 'package:viva/features/listener_profile/data/repositories/listener_profile_repository_impl.dart';
import 'package:viva/features/listener_profile/domain/entities/listener_profile_entity.dart';
import 'package:viva/shared/data/models/user_model.dart';
import 'package:viva/shared/domain/entities/user_entity.dart';
import 'package:viva/shared/enums/auth_role.dart';

class _FakeListenerProfileRemoteDataSource
    implements ListenerProfileRemoteDataSource {
  String? currentUserId = 'listener-1';
  UserModel? profileToReturn;
  String? lastMethodCalled;

  @override
  String? getCurrentUserId() => currentUserId;

  @override
  Future<UserModel?> getListenerProfile() async {
    lastMethodCalled = 'getListenerProfile';
    return profileToReturn;
  }

  @override
  Future<UserModel> createListenerProfile({
    required String displayName,
    required String username,
    String? bio,
    String? location,
  }) async {
    lastMethodCalled = 'createListenerProfile';
    return profileToReturn!.copyWith(
      displayName: displayName,
      username: username,
      bio: bio,
      location: location,
      isListenerProfileComplete: true,
    );
  }

  @override
  Future<UserModel> completeListenerProfile({
    required String displayName,
    required String username,
    String? bio,
    String? location,
  }) async {
    lastMethodCalled = 'completeListenerProfile';
    return profileToReturn!.copyWith(
      displayName: displayName,
      username: username,
      bio: bio,
      location: location,
      isListenerProfileComplete: true,
    );
  }

  @override
  Future<UserModel> updateListenerProfile({
    String? displayName,
    String? username,
    String? bio,
    String? location,
  }) async {
    lastMethodCalled = 'updateListenerProfile';
    return profileToReturn!.copyWith(
      displayName: displayName,
      username: username,
      bio: bio,
      location: location,
    );
  }

  @override
  Future<UserModel> uploadAvatar({
    required Uint8List bytes,
    required String fileName,
  }) async {
    lastMethodCalled = 'uploadAvatar';
    return profileToReturn!.copyWith(
      photoUrl: 'https://example.com/avatar.png',
    );
  }

  @override
  Future<UserModel> replaceAvatar({
    required Uint8List bytes,
    required String fileName,
  }) async {
    lastMethodCalled = 'replaceAvatar';
    return profileToReturn!.copyWith(
      photoUrl: 'https://example.com/replaced.png',
    );
  }

  @override
  Future<UserModel> removeAvatar() async {
    lastMethodCalled = 'removeAvatar';
    return profileToReturn!.copyWith(photoUrl: null);
  }
}

void main() {
  final tCreatedAt = DateTime.utc(2026, 1, 1, 10, 0);
  final tUpdatedAt = DateTime.utc(2026, 1, 2, 12, 0);
  final tNewerUpdatedAt = DateTime.utc(2026, 1, 3, 15, 30);

  UserModel makeUser({
    String uid = 'listener-1',
    String displayName = 'Barsha Tamang',
    String? username,
    String? bio,
    String? location,
    String? photoUrl = 'https://example.com/photo.jpg',
    bool isProfileComplete = true,
    bool isListenerProfileComplete = false,
  }) {
    return UserModel(
      uid: uid,
      email: 'barsha@example.com',
      role: AuthRole.listener,
      displayName: displayName,
      username: username,
      bio: bio,
      location: location,
      photoUrl: photoUrl,
      isProfileComplete: isProfileComplete,
      isListenerProfileComplete: isListenerProfileComplete,
      createdAt: tCreatedAt,
      updatedAt: tUpdatedAt,
    );
  }

  group('ListenerProfileEntity', () {
    test('copyWith preserves omitted fields and clears explicitly nulled fields',
        () {
      final entity = ListenerProfileEntity(
        uid: 'listener-1',
        username: 'barsha',
        bio: 'Music lover',
        location: 'Kathmandu',
        isListenerProfileComplete: true,
        createdAt: tCreatedAt,
        updatedAt: tUpdatedAt,
      );

      final preserved = entity.copyWith(username: 'barsha_viva');
      expect(preserved.username, 'barsha_viva');
      expect(preserved.bio, 'Music lover');
      expect(preserved.location, 'Kathmandu');
      expect(preserved.hasUsername, isTrue);

      final cleared = entity.copyWith(
        username: null,
        bio: null,
        location: null,
      );
      expect(cleared.username, isNull);
      expect(cleared.bio, isNull);
      expect(cleared.location, isNull);
      expect(cleared.hasUsername, isFalse);
    });
  });

  group('ListenerProfileModel', () {
    test('fromMap and toMap round-trip all listenerProfiles/{uid} fields', () {
      final model = ListenerProfileModel.fromMap({
        'uid': 'listener-1',
        'username': 'barsha',
        'bio': 'Indie fan',
        'location': 'Kathmandu',
        'isListenerProfileComplete': true,
        'createdAt': Timestamp.fromDate(tCreatedAt),
        'updatedAt': Timestamp.fromDate(tUpdatedAt),
      });

      expect(model.uid, 'listener-1');
      expect(model.username, 'barsha');
      expect(model.bio, 'Indie fan');
      expect(model.location, 'Kathmandu');
      expect(model.isListenerProfileComplete, isTrue);
      expect(model.createdAt.isAtSameMomentAs(tCreatedAt), isTrue);
      expect(model.updatedAt.isAtSameMomentAs(tUpdatedAt), isTrue);

      final serialized = model.toMap();
      expect(serialized['uid'], 'listener-1');
      expect(serialized['username'], 'barsha');
      expect(serialized['bio'], 'Indie fan');
      expect(serialized['location'], 'Kathmandu');
      expect(serialized['isListenerProfileComplete'], isTrue);
      expect(serialized['createdAt'], isA<Timestamp>());
      expect(serialized['updatedAt'], isA<Timestamp>());
    });

    test('throws FormatException when uid and documentId are missing', () {
      expect(
        () => ListenerProfileModel.fromMap({
          'username': 'barsha',
        }),
        throwsA(isA<FormatException>()),
      );
    });

    test('mergeWithUser combines users/{uid} and listenerProfiles/{uid}', () {
      final sharedUser = makeUser(
        displayName: 'Barsha Tamang',
        photoUrl: 'https://example.com/avatar.png',
        isProfileComplete: true,
        username: 'legacy_name',
        bio: 'Legacy bio',
        location: null,
        isListenerProfileComplete: false,
      );

      final listenerProfile = ListenerProfileModel(
        uid: 'listener-1',
        username: 'new_handle',
        bio: null,
        location: 'Pokhara',
        isListenerProfileComplete: true,
        createdAt: tCreatedAt,
        updatedAt: tNewerUpdatedAt,
      );

      final merged = listenerProfile.mergeWithUser(sharedUser);

      expect(merged.uid, 'listener-1');
      expect(merged.displayName, 'Barsha Tamang');
      expect(merged.photoUrl, 'https://example.com/avatar.png');
      expect(merged.isProfileComplete, isTrue);
      expect(merged.username, 'new_handle');
      // Falls back to legacy bio when listenerProfiles/{uid}.bio is null.
      expect(merged.bio, 'Legacy bio');
      expect(merged.location, 'Pokhara');
      expect(merged.isListenerProfileComplete, isTrue);
      expect(merged.updatedAt, tNewerUpdatedAt);
    });
  });

  group('ListenerProfileRemoteDataSourceImpl separation & backward compatibility',
      () {
    test('composeProfile falls back to legacy users/{uid} when listenerProfiles/{uid} is absent',
        () {
      final legacyUser = makeUser(
        username: 'legacy_user',
        bio: 'Legacy bio',
        location: 'Lalitpur',
        isListenerProfileComplete: true,
      );

      final composed = ListenerProfileRemoteDataSourceImpl.composeProfile(
        user: legacyUser,
        listenerProfile: null,
      );

      expect(composed, equals(legacyUser));
      expect(composed.username, 'legacy_user');
      expect(composed.bio, 'Legacy bio');
      expect(composed.location, 'Lalitpur');
      expect(composed.isListenerProfileComplete, isTrue);
    });

    test('buildCreateUserPayload keeps only shared users/{uid} fields', () {
      final payload = ListenerProfileRemoteDataSourceImpl.buildCreateUserPayload(
        uid: 'listener-1',
        email: 'barsha@example.com',
        displayName: 'Barsha Tamang',
        photoUrl: 'https://example.com/p.png',
      );

      expect(payload.keys, containsAll([
        'uid',
        'email',
        'role',
        'displayName',
        'photoUrl',
        'isProfileComplete',
        'createdAt',
        'updatedAt',
      ]));
      expect(payload.containsKey('username'), isFalse);
      expect(payload.containsKey('bio'), isFalse);
      expect(payload.containsKey('location'), isFalse);
      expect(payload.containsKey('isListenerProfileComplete'), isFalse);
      expect(payload['role'], 'listener');
      expect(payload['isProfileComplete'], isFalse);
    });

    test('buildCreateListenerProfilePayload keeps only listenerProfiles/{uid} fields',
        () {
      final payload = ListenerProfileRemoteDataSourceImpl
          .buildCreateListenerProfilePayload(
        uid: 'listener-1',
        username: 'barsha',
        bio: 'Concert explorer',
        location: 'Kathmandu',
      );

      expect(payload.keys, containsAll([
        'uid',
        'username',
        'bio',
        'location',
        'isListenerProfileComplete',
        'createdAt',
        'updatedAt',
      ]));
      expect(payload.containsKey('email'), isFalse);
      expect(payload.containsKey('role'), isFalse);
      expect(payload.containsKey('displayName'), isFalse);
      expect(payload.containsKey('photoUrl'), isFalse);
      expect(payload.containsKey('isProfileComplete'), isFalse);
      expect(payload['isListenerProfileComplete'], isTrue);
    });

    test('buildCompleteListenerProfilePayload includes uid/createdAt only for new docs',
        () {
      final updatePayload = ListenerProfileRemoteDataSourceImpl
          .buildCompleteListenerProfilePayload(
        uid: 'listener-1',
        username: 'barsha',
        bio: null,
        location: null,
        includeBio: false,
        includeLocation: false,
        isNewDocument: false,
      );

      expect(updatePayload.containsKey('uid'), isFalse);
      expect(updatePayload.containsKey('createdAt'), isFalse);
      expect(updatePayload.containsKey('bio'), isFalse);
      expect(updatePayload.containsKey('location'), isFalse);
      expect(updatePayload['username'], 'barsha');
      expect(updatePayload['isListenerProfileComplete'], isTrue);

      final createPayload = ListenerProfileRemoteDataSourceImpl
          .buildCompleteListenerProfilePayload(
        uid: 'listener-1',
        username: 'barsha',
        bio: 'Bio',
        location: 'Kathmandu',
        includeBio: true,
        includeLocation: true,
        isNewDocument: true,
      );

      expect(createPayload['uid'], 'listener-1');
      expect(createPayload.containsKey('createdAt'), isTrue);
      expect(createPayload['bio'], 'Bio');
      expect(createPayload['location'], 'Kathmandu');
    });

    test('buildUpdateListenerProfilePayload materializes legacy doc or updates existing',
        () {
      final existingUpdate = ListenerProfileRemoteDataSourceImpl
          .buildUpdateListenerProfilePayload(
        uid: 'listener-1',
        username: null,
        bio: 'Updated bio',
        location: null,
        includeBio: true,
        includeLocation: false,
        markComplete: false,
        isNewDocument: false,
      );

      expect(existingUpdate.containsKey('uid'), isFalse);
      expect(existingUpdate.containsKey('username'), isFalse);
      expect(existingUpdate['bio'], 'Updated bio');
      expect(existingUpdate.containsKey('updatedAt'), isTrue);

      final legacyMaterialize = ListenerProfileRemoteDataSourceImpl
          .buildUpdateListenerProfilePayload(
        uid: 'listener-1',
        username: 'barsha',
        bio: 'Legacy bio',
        location: 'Kathmandu',
        includeBio: true,
        includeLocation: true,
        markComplete: true,
        isNewDocument: true,
      );

      expect(legacyMaterialize['uid'], 'listener-1');
      expect(legacyMaterialize['username'], 'barsha');
      expect(legacyMaterialize['isListenerProfileComplete'], isTrue);
      expect(legacyMaterialize.containsKey('createdAt'), isTrue);
    });
  });

  group('ListenerProfileRepositoryImpl', () {
    test('delegates all operations and returns UserEntity', () async {
      final fakeDataSource = _FakeListenerProfileRemoteDataSource()
        ..profileToReturn = makeUser(
          username: 'barsha',
          bio: 'Music lover',
          location: 'Kathmandu',
          isListenerProfileComplete: true,
        );
      final repository = ListenerProfileRepositoryImpl(
        remoteDataSource: fakeDataSource,
      );

      expect(repository.getCurrentUserId(), 'listener-1');

      final fetched = await repository.getListenerProfile();
      expect(fetched, isA<UserEntity>());
      expect(fakeDataSource.lastMethodCalled, 'getListenerProfile');

      final created = await repository.createListenerProfile(
        displayName: 'Barsha Tamang',
        username: 'barsha',
      );
      expect(created.isListenerProfileComplete, isTrue);
      expect(fakeDataSource.lastMethodCalled, 'createListenerProfile');

      final completed = await repository.completeListenerProfile(
        displayName: 'Barsha Tamang',
        username: 'barsha',
      );
      expect(completed.isListenerProfileComplete, isTrue);
      expect(fakeDataSource.lastMethodCalled, 'completeListenerProfile');

      final updated = await repository.updateListenerProfile(
        bio: 'Updated',
      );
      expect(updated.bio, 'Updated');
      expect(fakeDataSource.lastMethodCalled, 'updateListenerProfile');

      final uploaded = await repository.uploadAvatar(
        bytes: Uint8List.fromList([1, 2, 3]),
        fileName: 'avatar.png',
      );
      expect(uploaded.photoUrl, 'https://example.com/avatar.png');
      expect(fakeDataSource.lastMethodCalled, 'uploadAvatar');

      final replaced = await repository.replaceAvatar(
        bytes: Uint8List.fromList([1, 2, 3]),
        fileName: 'avatar.png',
      );
      expect(replaced.photoUrl, 'https://example.com/replaced.png');
      expect(fakeDataSource.lastMethodCalled, 'replaceAvatar');

      final removed = await repository.removeAvatar();
      expect(removed.photoUrl, isNull);
      expect(fakeDataSource.lastMethodCalled, 'removeAvatar');
    });
  });
}
