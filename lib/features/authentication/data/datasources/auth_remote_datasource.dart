import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/errors/failures.dart';
import '../../../../shared/data/models/user_model.dart';
import '../../../../shared/enums/auth_role.dart';

/// Abstract contract for authentication remote data source.
abstract class AuthRemoteDataSource {
  /// Registers a new user with Firebase Auth and creates Firestore document(s).
  Future<UserModel> registerWithEmailAndPassword({
    required String email,
    required String password,
    required String displayName,
    required AuthRole role,
    String? bio,
    String? genre,
    String? artistType,
  });

  /// Authenticates an existing user with email and password and fetches their profile.
  Future<UserModel> loginWithEmailAndPassword({
    required String email,
    required String password,
    AuthRole? expectedRole,
  });

  /// Sends a password reset email to the specified address.
  Future<void> sendPasswordResetEmail({required String email});

  /// Sends email verification to the currently authenticated Firebase user.
  Future<void> sendEmailVerification();

  /// Checks whether the current Firebase user's email is verified.
  Future<bool> isEmailVerified();

  /// Signs out the current Firebase user.
  Future<void> signOut();

  /// Retrieves the current Firebase user mapped with their Firestore profile.
  Future<UserModel?> getCurrentUser();

  /// Listens to real-time Firebase Auth state changes mapped to [UserModel].
  Stream<UserModel?> get authStateChanges;

  /// Retrieves a user document from Firestore by [uid].
  Future<UserModel?> getUserProfile({required String uid});

  /// Creates a Firestore user document (and optional artist document).
  Future<void> createUserProfile({
    required UserModel userModel,
    String? bio,
    String? genre,
    String? artistType,
  });

  /// Updates allowed profile fields for a user document in Firestore.
  Future<UserModel> updateUserProfile({
    required String uid,
    String? displayName,
    String? photoUrl,
    bool? isProfileComplete,
  });
}

/// Firebase implementation of [AuthRemoteDataSource].
class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final FirebaseAuth _firebaseAuth;
  final FirebaseFirestore _firestore;

  AuthRemoteDataSourceImpl({
    FirebaseAuth? firebaseAuth,
    FirebaseFirestore? firestore,
  }) : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance,
       _firestore = firestore ?? FirebaseFirestore.instance;

  @override
  Future<UserModel> registerWithEmailAndPassword({
    required String email,
    required String password,
    required String displayName,
    required AuthRole role,
    String? bio,
    String? genre,
    String? artistType,
  }) async {
    UserCredential? credential;
    try {
      // 1. Create Firebase Auth account
      credential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final firebaseUser = credential.user;
      if (firebaseUser == null) {
        throw const AuthFailure('Firebase account creation returned no user.');
      }

      final uid = firebaseUser.uid;

      // Update Firebase Auth display name
      if (displayName.trim().isNotEmpty) {
        await firebaseUser.updateDisplayName(displayName.trim());
      }

      final now = DateTime.now();
      final userModel = UserModel(
        uid: uid,
        email: email.trim(),
        role: role,
        displayName: displayName.trim(),
        photoUrl: firebaseUser.photoURL,
        isProfileComplete: false,
        createdAt: now,
        updatedAt: now,
      );

      // 2. Write Firestore profile (and artist profile if applicable)
      await createUserProfile(
        userModel: userModel,
        bio: bio,
        genre: genre,
        artistType: artistType,
      );

      // 3. Send email verification after Firestore profile is created
      try {
        await firebaseUser.sendEmailVerification();
      } catch (verificationError) {
        // Do not delete account since user and profile exist, but throw informative error
        throw AuthFailure(
          'Account created successfully, but verification email failed to send: ${verificationError.toString()}. You can click "Resend Email" on the verification screen.',
          code: 'verification-email-delivery-failed',
        );
      }

      return userModel;
    } catch (e) {
      // Partial registration cleanup: delete newly created Firebase Auth user ONLY if Firestore profile write failed
      if (credential?.user != null && e is! AuthFailure ||
          (e is AuthFailure &&
              e.code != 'verification-email-delivery-failed')) {
        // Only delete if the failure happened BEFORE Firestore write completed or during Firestore write
        // If e.code == 'verification-email-delivery-failed', Firestore write already succeeded!
        if (e is! AuthFailure ||
            e.code != 'verification-email-delivery-failed') {
          try {
            await credential!.user!.delete();
          } catch (cleanupError) {
            debugPrint('Failed to delete orphaned Auth user: $cleanupError');
          }
        }
      }

      if (e is Failure) rethrow;
      if (e is FirebaseAuthException) {
        throw AuthFailure(_mapFirebaseAuthException(e), code: e.code);
      }
      if (e is FirebaseException) {
        throw ServerFailure(
          'Firestore error during registration: ${e.message}',
          code: e.code,
        );
      }
      throw ServerFailure('Unexpected error during registration: $e');
    }
  }

  @override
  Future<UserModel> loginWithEmailAndPassword({
    required String email,
    required String password,
    AuthRole? expectedRole,
  }) async {
    try {
      final credential = await _firebaseAuth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final firebaseUser = credential.user;
      if (firebaseUser == null) {
        throw const AuthFailure('Sign in succeeded but returned no user.');
      }

      final userModel = await getUserProfile(uid: firebaseUser.uid);
      if (userModel == null) {
        throw AuthFailure(
          'User profile document not found in Firestore for UID: ${firebaseUser.uid}',
          code: 'user-profile-not-found',
        );
      }

      // Enforce Role-Specific Login
      if (expectedRole != null && userModel.role != expectedRole) {
        await _firebaseAuth.signOut();
        final actualLabel = userModel.role == AuthRole.listener
            ? 'Listener'
            : 'Artist';
        final pageLabel = userModel.role == AuthRole.listener
            ? 'User'
            : 'Artist';
        throw AuthFailure(
          'This account is registered as a $actualLabel. Please log in on the $pageLabel login page.',
          code: 'role-mismatch',
        );
      }

      return userModel;
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(_mapFirebaseAuthException(e), code: e.code);
    } on FirebaseException catch (e) {
      throw ServerFailure(
        'Database connection error: ${e.message}',
        code: e.code,
      );
    } on Failure {
      rethrow;
    } catch (e) {
      throw ServerFailure('Unexpected error during login: $e');
    }
  }

  @override
  Future<void> sendPasswordResetEmail({required String email}) async {
    try {
      await _firebaseAuth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(_mapFirebaseAuthException(e), code: e.code);
    } catch (e) {
      throw ServerFailure('Failed to send password reset email: $e');
    }
  }

  @override
  Future<void> sendEmailVerification() async {
    try {
      final user = _firebaseAuth.currentUser;
      if (user != null) {
        await user.sendEmailVerification();
      } else {
        throw const AuthFailure(
          'No user currently signed in to send verification email.',
        );
      }
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(_mapFirebaseAuthException(e), code: e.code);
    } catch (e) {
      if (e is Failure) rethrow;
      throw ServerFailure('Failed to send email verification: $e');
    }
  }

  @override
  Future<bool> isEmailVerified() async {
    final user = _firebaseAuth.currentUser;
    if (user == null) return false;
    try {
      await user.reload();
      return _firebaseAuth.currentUser?.emailVerified ?? false;
    } catch (e) {
      debugPrint('Error reloading user for email verification check: $e');
      return user.emailVerified;
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _firebaseAuth.signOut();
    } catch (e) {
      throw ServerFailure('Sign out failed: $e');
    }
  }

  @override
  Future<UserModel?> getCurrentUser() async {
    final firebaseUser = _firebaseAuth.currentUser;
    if (firebaseUser == null) return null;
    return await getUserProfile(uid: firebaseUser.uid);
  }

  @override
  Stream<UserModel?> get authStateChanges {
    return _firebaseAuth.authStateChanges().asyncMap((firebaseUser) async {
      if (firebaseUser == null) return null;
      final profile = await getUserProfile(uid: firebaseUser.uid);
      if (profile == null) {
        throw AuthFailure(
          'User profile document not found in Firestore for UID: ${firebaseUser.uid}',
          code: 'user-profile-not-found',
        );
      }
      return profile;
    });
  }

  @override
  Future<UserModel?> getUserProfile({required String uid}) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      if (!doc.exists || doc.data() == null) {
        return null;
      }
      return UserModel.fromFirestore(doc);
    } catch (e) {
      if (e is FormatException) {
        throw ServerFailure('Corrupted user profile data: ${e.message}');
      }
      if (e is FirebaseException) {
        throw ServerFailure(
          'Firestore error fetching profile: ${e.message}',
          code: e.code,
        );
      }
      throw ServerFailure('Failed to fetch user profile: $e');
    }
  }

  @override
  Future<void> createUserProfile({
    required UserModel userModel,
    String? bio,
    String? genre,
    String? artistType,
  }) async {
    final batch = _firestore.batch();

    // 1. Common user document: users/{uid}
    final userRef = _firestore.collection('users').doc(userModel.uid);
    batch.set(userRef, {
      'uid': userModel.uid,
      'email': userModel.email,
      'role': userModel.role.name,
      'displayName': userModel.displayName,
      'photoUrl': userModel.photoUrl,
      'isProfileComplete': userModel.isProfileComplete,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });

    // 2. Artist specific profile document: artistProfiles/{uid}
    if (userModel.role == AuthRole.artist) {
      final artistRef = _firestore
          .collection('artistProfiles')
          .doc(userModel.uid);
      batch.set(artistRef, {
        'uid': userModel.uid,
        'bio': bio?.trim() ?? '',
        'genre': genre?.trim() ?? '',
        'artistType': artistType?.trim() ?? '',
        'followersCount': 0,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }

    await batch.commit();
  }

  @override
  Future<UserModel> updateUserProfile({
    required String uid,
    String? displayName,
    String? photoUrl,
    bool? isProfileComplete,
  }) async {
    try {
      final userRef = _firestore.collection('users').doc(uid);
      final snapshot = await userRef.get();
      if (!snapshot.exists || snapshot.data() == null) {
        throw const AuthFailure('User document does not exist for update.');
      }

      final Map<String, dynamic> updates = {
        'updatedAt': FieldValue.serverTimestamp(),
      };

      if (displayName != null) {
        updates['displayName'] = displayName.trim();
      }
      if (photoUrl != null) {
        updates['photoUrl'] = photoUrl;
      }
      if (isProfileComplete != null) {
        updates['isProfileComplete'] = isProfileComplete;
      }

      await userRef.update(updates);

      // Re-fetch updated profile
      final updatedSnapshot = await userRef.get();
      return UserModel.fromFirestore(updatedSnapshot);
    } on FirebaseException catch (e) {
      throw ServerFailure(
        'Failed to update profile: ${e.message}',
        code: e.code,
      );
    } catch (e) {
      if (e is Failure) rethrow;
      throw ServerFailure('Unexpected error updating profile: $e');
    }
  }

  String _mapFirebaseAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'No account found with this email address.';
      case 'wrong-password':
      case 'invalid-credential':
        return 'Incorrect password. Please try again.';
      case 'email-already-in-use':
        return 'An account already exists with this email address.';
      case 'invalid-email':
        return 'The email address provided is invalid.';
      case 'weak-password':
        return 'The password is too weak. Please use a stronger password.';
      case 'user-disabled':
        return 'This account has been disabled. Please contact support.';
      case 'too-many-requests':
        return 'Too many unsuccessful attempts. Please try again later.';
      case 'network-request-failed':
        return 'Network connection failed. Please check your internet.';
      default:
        return e.message ?? 'Authentication failed (${e.code}).';
    }
  }
}
