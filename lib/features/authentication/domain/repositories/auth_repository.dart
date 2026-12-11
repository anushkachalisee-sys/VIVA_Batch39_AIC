import '../../../../shared/domain/entities/user_entity.dart';
import '../../../../shared/enums/auth_role.dart';

/// Abstract contract for authentication operations in VIVA.
abstract class AuthRepository {
  /// Authenticates a user with email and password, with optional role enforcement.
  Future<UserEntity> loginWithEmailAndPassword({
    required String email,
    required String password,
    AuthRole? expectedRole,
  });

  /// Registers a new user with email, password, display name, role, and optional artist details.
  Future<UserEntity> registerWithEmailAndPassword({
    required String email,
    required String password,
    required String displayName,
    required AuthRole role,
    String? bio,
    String? genre,
    String? artistType,
  });

  /// Sends a password reset email to the specified address.
  Future<void> sendPasswordResetEmail({required String email});

  /// Sends email verification to the currently authenticated user.
  Future<void> sendEmailVerification();

  /// Checks whether the currently authenticated user's email is verified.
  Future<bool> isEmailVerified();

  /// Retrieves the currently authenticated user entity, or `null` if unauthenticated.
  Future<UserEntity?> getCurrentUser();

  /// Signs out the currently authenticated user.
  Future<void> signOut();

  /// Emits real-time changes to the current authenticated [UserEntity].
  Stream<UserEntity?> get authStateChanges;

  /// Updates allowed profile details for an authenticated user.
  Future<UserEntity> updateUserProfile({
    required String uid,
    String? displayName,
    String? photoUrl,
    bool? isProfileComplete,
  });
}
