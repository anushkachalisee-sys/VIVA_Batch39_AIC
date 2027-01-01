import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../../core/errors/failures.dart';
import '../../../../shared/enums/auth_role.dart';
import '../artist_post_model.dart';

/// Contract for [ArtistPostRemoteDataSource] operations on Cloud Firestore.
abstract class ArtistPostRemoteDataSource {
  /// Creates a new artist post or draft in Firestore.
  Future<ArtistPostModel> createPost({
    required String content,
    required String category,
    List<String> mediaUrls = const [],
    String? attachedEventId,
    required bool isDraft,
  });

  /// Updates an existing artist post in Firestore.
  Future<ArtistPostModel> updatePost(ArtistPostModel post);

  /// Publishes an existing draft post.
  Future<ArtistPostModel> publishDraft(String postId);

  /// Retrieves all posts created by the currently authenticated artist.
  Future<List<ArtistPostModel>> getPostsByCurrentArtist();

  /// Deletes an existing artist post in Firestore.
  Future<void> deletePost(String postId);
}

/// Cloud Firestore implementation of [ArtistPostRemoteDataSource].
/// Enforces artist authentication, role checks, and document ownership.
class ArtistPostRemoteDataSourceImpl implements ArtistPostRemoteDataSource {
  static const String collectionName = 'artist_posts';

  final FirebaseFirestore _firestore;
  final FirebaseAuth _firebaseAuth;

  ArtistPostRemoteDataSourceImpl({
    FirebaseFirestore? firestore,
    FirebaseAuth? firebaseAuth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance;

  CollectionReference<Map<String, dynamic>> get _postsCollection =>
      _firestore.collection(collectionName);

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
      throw const AuthFailure('Listeners cannot create or modify artist posts.');
    }

    return user;
  }

  @override
  Future<ArtistPostModel> createPost({
    required String content,
    required String category,
    List<String> mediaUrls = const [],
    String? attachedEventId,
    required bool isDraft,
  }) async {
    final currentUser = await _verifyArtistAuth();
    final docRef = _postsCollection.doc();
    final now = DateTime.now();

    // Fetch artist profile display info if available
    String? artistName;
    String? artistAvatarUrl;
    final userDoc = await _firestore.collection('users').doc(currentUser.uid).get();
    if (userDoc.exists && userDoc.data() != null) {
      artistName = userDoc.data()?['displayName'] as String?;
      artistAvatarUrl = userDoc.data()?['photoUrl'] as String?;
    }

    final post = ArtistPostModel(
      postId: docRef.id,
      artistId: currentUser.uid,
      artistName: artistName,
      artistAvatarUrl: artistAvatarUrl,
      content: content.trim(),
      category: category,
      mediaUrls: mediaUrls,
      attachedEventId: attachedEventId,
      isDraft: isDraft,
      createdAt: now,
      updatedAt: now,
      publishedAt: isDraft ? null : now,
    );

    await docRef.set(post.toMap());
    return post;
  }

  @override
  Future<ArtistPostModel> updatePost(ArtistPostModel post) async {
    final currentUser = await _verifyArtistAuth();

    // Check ownership
    if (post.artistId != currentUser.uid) {
      throw const AuthFailure('You can only edit your own posts.');
    }

    final docRef = _postsCollection.doc(post.postId);
    final docSnap = await docRef.get();
    if (!docSnap.exists) {
      throw const ServerFailure('Post to edit was not found in Firestore.');
    }

    final existingArtistId = docSnap.data()?['artistId'] as String?;
    if (existingArtistId != currentUser.uid) {
      throw const AuthFailure('Unauthorized: Post ownership check failed.');
    }

    final updatedPost = post.copyWith(
      updatedAt: DateTime.now(),
    );

    await docRef.update(updatedPost.toMap());
    return updatedPost;
  }

  @override
  Future<ArtistPostModel> publishDraft(String postId) async {
    final currentUser = await _verifyArtistAuth();
    final docRef = _postsCollection.doc(postId);
    final docSnap = await docRef.get();

    if (!docSnap.exists || docSnap.data() == null) {
      throw const ServerFailure('Draft post not found.');
    }

    final post = ArtistPostModel.fromFirestore(docSnap);
    if (post.artistId != currentUser.uid) {
      throw const AuthFailure('You can only publish your own draft posts.');
    }

    final now = DateTime.now();
    final publishedPost = post.copyWith(
      isDraft: false,
      updatedAt: now,
      publishedAt: now,
    );

    await docRef.update(publishedPost.toMap());
    return publishedPost;
  }

  @override
  Future<List<ArtistPostModel>> getPostsByCurrentArtist() async {
    final currentUser = await _verifyArtistAuth();

    final querySnapshot = await _postsCollection
        .where('artistId', isEqualTo: currentUser.uid)
        .get();

    final posts = querySnapshot.docs
        .map((doc) => ArtistPostModel.fromFirestore(doc))
        .toList();

    posts.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return posts;
  }

  @override
  Future<void> deletePost(String postId) async {
    final currentUser = await _verifyArtistAuth();
    final docRef = _postsCollection.doc(postId);
    final docSnap = await docRef.get();

    if (!docSnap.exists || docSnap.data() == null) {
      throw const ServerFailure('Post to delete was not found in Firestore.');
    }

    final post = ArtistPostModel.fromFirestore(docSnap);
    if (post.artistId != currentUser.uid) {
      throw const AuthFailure('You can only delete your own posts.');
    }

    await docRef.delete();
  }
}
