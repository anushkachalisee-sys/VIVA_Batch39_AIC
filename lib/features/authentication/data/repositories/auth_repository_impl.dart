import '../../../../core/errors/failures.dart';
import '../../../../shared/domain/entities/user_entity.dart';
import '../../../../shared/enums/auth_role.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';

/// Implementation of [AuthRepository] mediating between domain use cases
/// and the remote Firebase data source.
class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource _remoteDataSource;

  AuthRepositoryImpl({AuthRemoteDataSource? remoteDataSource})
    : _remoteDataSource = remoteDataSource ?? AuthRemoteDataSourceImpl();

  @override
  Future<UserEntity> loginWithEmailAndPassword({
    required String email,
    required String password,
    AuthRole? expectedRole,
  }) async {
    try {
      final userModel = await _remoteDataSource.loginWithEmailAndPassword(
        email: email,
        password: password,
        expectedRole: expectedRole,
      );
      return userModel.toEntity();
    } catch (e) {
      if (e is Failure) rethrow;
      throw ServerFailure('Login operation failed: $e');
    }
  }

  @override
  Future<UserEntity> registerWithEmailAndPassword({
    required String email,
    required String password,
    required String displayName,
    required AuthRole role,
    String? bio,
    String? genre,
    String? artistType,
  }) async {
    try {
      final userModel = await _remoteDataSource.registerWithEmailAndPassword(
        email: email,
        password: password,
        displayName: displayName,
        role: role,
        bio: bio,
        genre: genre,
        artistType: artistType,
      );
      return userModel.toEntity();
    } catch (e) {
      if (e is Failure) rethrow;
      throw ServerFailure('Registration operation failed: $e');
    }
  }

  @override
  Future<void> sendPasswordResetEmail({required String email}) async {
    try {
      await _remoteDataSource.sendPasswordResetEmail(email: email);
    } catch (e) {
      if (e is Failure) rethrow;
      throw ServerFailure('Failed to send password reset email: $e');
    }
  }

  @override
  Future<void> sendEmailVerification() async {
    try {
      await _remoteDataSource.sendEmailVerification();
    } catch (e) {
      if (e is Failure) rethrow;
      throw ServerFailure('Failed to send email verification: $e');
    }
  }

  @override
  Future<bool> isEmailVerified() async {
    try {
      return await _remoteDataSource.isEmailVerified();
    } catch (e) {
      if (e is Failure) rethrow;
      throw ServerFailure('Failed to check email verification: $e');
    }
  }

  @override
  Future<UserEntity?> getCurrentUser() async {
    try {
      final userModel = await _remoteDataSource.getCurrentUser();
      return userModel?.toEntity();
    } catch (e) {
      if (e is Failure) rethrow;
      throw ServerFailure('Failed to retrieve current user: $e');
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _remoteDataSource.signOut();
    } catch (e) {
      if (e is Failure) rethrow;
      throw ServerFailure('Sign out operation failed: $e');
    }
  }

  @override
  Stream<UserEntity?> get authStateChanges {
    return _remoteDataSource.authStateChanges.map((model) => model?.toEntity());
  }

  @override
  Future<UserEntity> updateUserProfile({
    required String uid,
    String? displayName,
    String? photoUrl,
    bool? isProfileComplete,
  }) async {
    try {
      final updatedModel = await _remoteDataSource.updateUserProfile(
        uid: uid,
        displayName: displayName,
        photoUrl: photoUrl,
        isProfileComplete: isProfileComplete,
      );
      return updatedModel.toEntity();
    } catch (e) {
      if (e is Failure) rethrow;
      throw ServerFailure('Update profile operation failed: $e');
    }
  }
}
