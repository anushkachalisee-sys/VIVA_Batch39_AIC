import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';

import '../../../../core/errors/failures.dart';
import '../../../../shared/enums/auth_role.dart';
import '../models/artist_profile_model.dart';

/// Abstract contract for [ArtistProfileRemoteDataSource] operations on
/// Cloud Firestore and Firebase Storage for US30 (Artist Profile Editing & Management).
abstract class ArtistProfileRemoteDataSource {
  /// Fetches and combines the authenticated artist's profile data from
  /// `users/{uid}` and `artistProfiles/{uid}`.
  Future<ArtistProfileModel> getArtistProfile();

  /// Updates the artist's profile across `users/{uid}` and `artistProfiles/{uid}`
  /// using a batched write and `SetOptions(merge: true)` to preserve unedited fields.
  Future<ArtistProfileModel> updateArtistProfile({
    String? displayName,
    String? username,
    bool clearUsername = false,
    String? bio,
    bool clearBio = false,
    String? location,
    bool clearLocation = false,
    String? photoUrl,
    String? stageName,
    String? genre,
    List<String>? additionalGenres,
    Map<String, dynamic>? socialLinks,
    String? coverUrl,
  });

  /// Uploads a new profile avatar image bytes to Firebase Storage under
  /// `artist_avatars/{uid}/{fileName}` and returns the public download URL.
  Future<String> uploadAvatar({
    required Uint8List bytes,
    required String fileName,
  });

  /// Uploads a new cover image bytes to Firebase Storage under
  /// `artist_covers/{uid}/{fileName}` and returns the public download URL.
  Future<String> uploadCoverImage({
    required Uint8List bytes,
    required String fileName,
  });
}

/// Cloud Firestore and Firebase Storage implementation of [ArtistProfileRemoteDataSource].
/// Enforces artist authentication, role authorization, asset vs storage distinction,
/// and field preservation using batched writes with merge options.
class ArtistProfileRemoteDataSourceImpl implements ArtistProfileRemoteDataSource {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _firebaseAuth;
  final FirebaseStorage _storage;

  ArtistProfileRemoteDataSourceImpl({
    FirebaseFirestore? firestore,
    FirebaseAuth? firebaseAuth,
    FirebaseStorage? storage,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance,
        _storage = storage ?? FirebaseStorage.instance;

  /// Helper to verify currentUser is authenticated and has AuthRole.artist.
  Future<User> _verifyArtistAuth() async {
    final user = _firebaseAuth.currentUser;
    if (user == null) {
      throw const AuthFailure('User is not authenticated. Please log in.');
    }

    final userDoc = await _firestore.collection('users').doc(user.uid).get();
    if (!userDoc.exists || userDoc.data() == null) {
      throw const AuthFailure('User profile not found in database.');
    }

    final roleStr = userDoc.data()?['role'] as String? ?? '';
    if (roleStr != AuthRole.artist.name) {
      throw const AuthFailure('Listeners cannot modify artist profiles.');
    }

    return user;
  }

  Future<T> _runOperation<T>(Future<T> Function() operation) async {
    try {
      return await operation();
    } on Failure {
      rethrow;
    } on FirebaseException catch (e) {
      throw ServerFailure(e.message ?? 'Firebase operation failed.', code: e.code);
    } catch (e) {
      throw ServerFailure('An unexpected error occurred: ${e.toString()}');
    }
  }

  @override
  Future<ArtistProfileModel> getArtistProfile() async {
    final user = await _verifyArtistAuth();
    return _runOperation(() async {
      final userDoc = await _firestore.collection('users').doc(user.uid).get();
      final profileDoc =
          await _firestore.collection('artistProfiles').doc(user.uid).get();

      return ArtistProfileModel.fromFirestore(
        uid: user.uid,
        userData: userDoc.data(),
        profileData: profileDoc.data(),
      );
    });
  }

  @override
  Future<ArtistProfileModel> updateArtistProfile({
    String? displayName,
    String? username,
    bool clearUsername = false,
    String? bio,
    bool clearBio = false,
    String? location,
    bool clearLocation = false,
    String? photoUrl,
    String? stageName,
    String? genre,
    List<String>? additionalGenres,
    Map<String, dynamic>? socialLinks,
    String? coverUrl,
  }) async {
    final user = await _verifyArtistAuth();
    return _runOperation(() async {
      final batch = _firestore.batch();
      final userDocRef = _firestore.collection('users').doc(user.uid);
      final profileDocRef = _firestore.collection('artistProfiles').doc(user.uid);

      final userUpdates = <String, dynamic>{
        'updatedAt': FieldValue.serverTimestamp(),
      };
      if (displayName != null) {
        userUpdates['displayName'] = displayName.trim();
      }

      if (clearUsername) {
        userUpdates['username'] = FieldValue.delete();
      } else if (username != null) {
        userUpdates['username'] = username.trim();
      }

      if (clearBio) {
        userUpdates['bio'] = FieldValue.delete();
      } else if (bio != null) {
        userUpdates['bio'] = bio.trim();
      }

      if (clearLocation) {
        userUpdates['location'] = FieldValue.delete();
      } else if (location != null) {
        userUpdates['location'] = location.trim();
      }

      if (photoUrl != null && !photoUrl.startsWith('assets/')) {
        userUpdates['photoUrl'] = photoUrl;
      }

      final profileUpdates = <String, dynamic>{
        'updatedAt': FieldValue.serverTimestamp(),
      };
      if (stageName != null) {
        profileUpdates['stageName'] = stageName.trim();
      }
      if (genre != null) {
        profileUpdates['genre'] = genre.trim();
      }
      if (additionalGenres != null) {
        profileUpdates['additionalGenres'] = additionalGenres;
      }
      if (socialLinks != null) {
        profileUpdates['socialLinks'] = socialLinks;
      }
      if (coverUrl != null && !coverUrl.startsWith('assets/')) {
        profileUpdates['coverUrl'] = coverUrl;
      }

      // Synchronize bio in BOTH users/{uid} and artistProfiles/{uid}
      if (clearBio) {
        profileUpdates['bio'] = FieldValue.delete();
      } else if (bio != null) {
        profileUpdates['bio'] = bio.trim();
      }

      batch.set(userDocRef, userUpdates, SetOptions(merge: true));
      batch.set(profileDocRef, profileUpdates, SetOptions(merge: true));

      await batch.commit();

      // Fetch and return fresh profile representation after update
      final updatedUserDoc = await userDocRef.get();
      final updatedProfileDoc = await profileDocRef.get();

      return ArtistProfileModel.fromFirestore(
        uid: user.uid,
        userData: updatedUserDoc.data(),
        profileData: updatedProfileDoc.data(),
      );
    });
  }

  @override
  Future<String> uploadAvatar({
    required Uint8List bytes,
    required String fileName,
  }) async {
    final user = await _verifyArtistAuth();
    try {
      final ref = _storage.ref().child('artist_avatars/${user.uid}/$fileName');
      final uploadTask = ref.putData(bytes);
      final snapshot = await uploadTask;
      return await snapshot.ref.getDownloadURL();
    } on FirebaseException catch (e) {
      throw StorageFailure(
        e.message ?? 'Failed to upload avatar image.',
        code: e.code,
      );
    } catch (e) {
      throw StorageFailure('Unexpected error uploading avatar: ${e.toString()}');
    }
  }

  @override
  Future<String> uploadCoverImage({
    required Uint8List bytes,
    required String fileName,
  }) async {
    final user = await _verifyArtistAuth();
    try {
      final ref = _storage.ref().child('artist_covers/${user.uid}/$fileName');
      final uploadTask = ref.putData(bytes);
      final snapshot = await uploadTask;
      return await snapshot.ref.getDownloadURL();
    } on FirebaseException catch (e) {
      throw StorageFailure(
        e.message ?? 'Failed to upload cover image.',
        code: e.code,
      );
    } catch (e) {
      throw StorageFailure('Unexpected error uploading cover: ${e.toString()}');
    }
  }
}
