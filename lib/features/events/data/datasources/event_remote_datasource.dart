import 'dart:async';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/errors/failures.dart';
import '../../../../shared/enums/auth_role.dart';
import '../models/event_model.dart';

/// Contract for Cloud Firestore operations on the `events` collection (US38).
abstract class EventRemoteDataSource {
  /// Creates and persists an event (published or draft) owned by the
  /// currently authenticated artist.
  Future<EventModel> createEvent(EventModel event, {bool isDraft = false});

  /// Updates an existing event owned by the currently authenticated artist.
  Future<EventModel> updateEvent(EventModel event);

  /// Publishes an existing draft event owned by the currently authenticated artist.
  Future<EventModel> publishDraft(String eventId);

  /// Retrieves all published (`isDraft == false`) events.
  Future<List<EventModel>> getPublishedEvents();

  /// Retrieves events created by [artistId], or the current artist when omitted.
  /// Excludes drafts by default unless [includeDrafts] is `true`.
  Future<List<EventModel>> getEventsByArtist({
    String? artistId,
    bool includeDrafts = false,
  });

  /// Retrieves a single event by [eventId], or `null` if not found.
  Future<EventModel?> getEventById(String eventId);

  /// Toggles bookmark state for [eventId] under the authenticated user.
  Future<bool> toggleBookmark(String eventId);

  /// Retrieves all event IDs bookmarked by the authenticated user.
  Future<Set<String>> getBookmarkedEventIds();
}

/// Cloud Firestore implementation of [EventRemoteDataSource].
///
/// Enforces authenticated artist role checks and document ownership on writes,
/// and writes compatibility fields for US12 (`ArtistViewProfileModel`) and
/// US25 (`SearchResultModel`).
class EventRemoteDataSourceImpl implements EventRemoteDataSource {
  static const String eventsCollection = 'events';
  static const String usersCollection = 'users';
  static const String artistProfilesCollection = 'artistProfiles';
  static const String bookmarkedEventsSubcollection = 'bookmarkedEvents';

  final FirebaseFirestore? _firestoreOverride;
  final FirebaseAuth? _firebaseAuthOverride;
  final DateTime Function() _now;

  EventRemoteDataSourceImpl({
    FirebaseFirestore? firestore,
    FirebaseAuth? firebaseAuth,
    DateTime Function()? nowProvider,
  })  : _firestoreOverride = firestore,
        _firebaseAuthOverride = firebaseAuth,
        _now = nowProvider ?? DateTime.now;

  FirebaseFirestore get _firestore =>
      _firestoreOverride ?? FirebaseFirestore.instance;

  FirebaseAuth get _firebaseAuth =>
      _firebaseAuthOverride ?? FirebaseAuth.instance;

  CollectionReference<Map<String, dynamic>> get _eventsRef =>
      _firestore.collection(eventsCollection);

  @override
  Future<EventModel> createEvent(
    EventModel event, {
    bool isDraft = false,
  }) async {
    return _runOperation(() async {
      final authContext = await _verifyArtistAuth();
      final docRef = _eventsRef.doc();
      final now = _now();
      final artistName = await _resolveArtistName(
        uid: authContext.user.uid,
        userData: authContext.userData,
        fallbackName: event.artistName,
      );

      final resolvedStatus = isDraft
          ? 'Draft Saved'
          : (event.availabilityStatus.trim().isEmpty ||
                  event.availabilityStatus == 'Draft Saved'
              ? 'Tickets Available'
              : event.availabilityStatus);

      final newEvent = event.copyWith(
        eventId: docRef.id,
        artistId: authContext.user.uid,
        artistName: artistName,
        isDraft: isDraft,
        availabilityStatus: resolvedStatus,
        createdAt: now,
        updatedAt: now,
      );

      await docRef.set(newEvent.toFirestore());
      return newEvent;
    });
  }

  @override
  Future<EventModel> updateEvent(EventModel event) async {
    return _runOperation(() async {
      final authContext = await _verifyArtistAuth();
      final eventId = event.eventId.trim();
      if (eventId.isEmpty) {
        throw const ValidationFailure('Event ID is required to update an event.');
      }

      final docRef = _eventsRef.doc(eventId);
      final docSnap = await docRef.get();
      if (!docSnap.exists || docSnap.data() == null) {
        throw const ServerFailure(
          'Event to update was not found.',
          code: 'not-found',
        );
      }

      final existingData = docSnap.data()!;
      assertEventOwnership(
        existingData['artistId']?.toString(),
        authContext.user.uid,
      );

      final existingEvent = EventModel.fromFirestore(docSnap);
      final now = _now();
      final artistName = await _resolveArtistName(
        uid: authContext.user.uid,
        userData: authContext.userData,
        fallbackName: event.artistName.isNotEmpty
            ? event.artistName
            : existingEvent.artistName,
      );

      final updatedEvent = event.copyWith(
        eventId: eventId,
        artistId: authContext.user.uid,
        artistName: artistName,
        createdAt: existingEvent.createdAt ?? now,
        updatedAt: now,
      );

      await docRef.update(updatedEvent.toFirestore());
      return updatedEvent;
    });
  }

  @override
  Future<EventModel> publishDraft(String eventId) async {
    return _runOperation(() async {
      final authContext = await _verifyArtistAuth();
      final trimmedId = eventId.trim();
      if (trimmedId.isEmpty) {
        throw const ValidationFailure('Event ID is required to publish a draft.');
      }

      final docRef = _eventsRef.doc(trimmedId);
      final docSnap = await docRef.get();
      if (!docSnap.exists || docSnap.data() == null) {
        throw const ServerFailure(
          'Draft event not found.',
          code: 'not-found',
        );
      }

      final existing = EventModel.fromFirestore(docSnap);
      assertEventOwnership(existing.artistId, authContext.user.uid);

      final now = _now();
      final publishedEvent = existing.copyWith(
        isDraft: false,
        availabilityStatus: 'Tickets Available',
        updatedAt: now,
      );

      await docRef.update({
        'isDraft': false,
        'availabilityStatus': 'Tickets Available',
        'ticketStatus': 'Tickets Available',
        'updatedAt': Timestamp.fromDate(now),
      });

      return publishedEvent;
    });
  }

  @override
  Future<List<EventModel>> getPublishedEvents() async {
    return _runOperation(() async {
      final results = await Future.wait([
        _eventsRef.where('isDraft', isEqualTo: false).get(),
        getBookmarkedEventIds(),
      ]);

      final snapshot = results[0] as QuerySnapshot<Map<String, dynamic>>;
      final bookmarkedIds = results[1] as Set<String>;

      final events = snapshot.docs
          .map(
            (doc) => EventModel.fromFirestore(
              doc,
              isBookmarked: bookmarkedIds.contains(doc.id),
            ),
          )
          .where((e) => !e.isDraft && !e.isCancelled)
          .toList();

      events.sort((a, b) => a.sortableDate.compareTo(b.sortableDate));
      return events;
    });
  }

  @override
  Future<List<EventModel>> getEventsByArtist({
    String? artistId,
    bool includeDrafts = false,
  }) async {
    return _runOperation(() async {
      final resolvedId = artistId?.trim().isNotEmpty == true
          ? artistId!.trim()
          : _firebaseAuth.currentUser?.uid;

      if (resolvedId == null || resolvedId.isEmpty) {
        throw const AuthFailure('User is not authenticated. Please log in.');
      }

      Query<Map<String, dynamic>> query = _eventsRef.where(
        'artistId',
        isEqualTo: resolvedId,
      );
      if (!includeDrafts) {
        query = query.where('isDraft', isEqualTo: false);
      }

      final snapshot = await query.get();

      final events = snapshot.docs
          .map((doc) => EventModel.fromFirestore(doc))
          .where((e) => includeDrafts || !e.isDraft)
          .toList();

      events.sort((a, b) {
        final aTime = a.createdAt ?? a.sortableDate;
        final bTime = b.createdAt ?? b.sortableDate;
        return bTime.compareTo(aTime);
      });
      return events;
    });
  }

  @override
  Future<EventModel?> getEventById(String eventId) async {
    return _runOperation(() async {
      final trimmedId = eventId.trim();
      if (trimmedId.isEmpty) return null;

      final docSnap = await _eventsRef.doc(trimmedId).get();
      if (!docSnap.exists || docSnap.data() == null) {
        return null;
      }

      final bookmarkedIds = await getBookmarkedEventIds();
      return EventModel.fromFirestore(
        docSnap,
        isBookmarked: bookmarkedIds.contains(docSnap.id),
      );
    });
  }

  @override
  Future<bool> toggleBookmark(String eventId) async {
    return _runOperation(() async {
      final uid = _firebaseAuth.currentUser?.uid;
      if (uid == null || uid.trim().isEmpty) {
        throw const AuthFailure('Please log in to bookmark events.');
      }

      final trimmedId = eventId.trim();
      if (trimmedId.isEmpty) {
        throw const ValidationFailure('Event ID cannot be empty.');
      }

      final bookmarkRef = _firestore
          .collection(usersCollection)
          .doc(uid)
          .collection(bookmarkedEventsSubcollection)
          .doc(trimmedId);

      final existing = await bookmarkRef.get();
      if (existing.exists) {
        await bookmarkRef.delete();
        return false;
      }

      await bookmarkRef.set({
        'eventId': trimmedId,
        'createdAt': FieldValue.serverTimestamp(),
      });
      return true;
    });
  }

  @override
  Future<Set<String>> getBookmarkedEventIds() async {
    return _runOperation(() async {
      final uid = _firebaseAuth.currentUser?.uid;
      if (uid == null || uid.trim().isEmpty) {
        return <String>{};
      }

      final snapshot = await _firestore
          .collection(usersCollection)
          .doc(uid)
          .collection(bookmarkedEventsSubcollection)
          .get();

      return snapshot.docs.map((doc) => doc.id).toSet();
    });
  }

  Future<({User user, Map<String, dynamic> userData})> _verifyArtistAuth() async {
    final user = _firebaseAuth.currentUser;
    if (user == null) {
      throw const AuthFailure('User is not authenticated. Please log in.');
    }

    final userDoc =
        await _firestore.collection(usersCollection).doc(user.uid).get();
    if (!userDoc.exists || userDoc.data() == null) {
      throw const AuthFailure('User profile not found in database.');
    }

    final userData = userDoc.data()!;
    assertArtistRole(userData['role']?.toString());

    return (user: user, userData: userData);
  }

  Future<String> _resolveArtistName({
    required String uid,
    required Map<String, dynamic> userData,
    required String fallbackName,
  }) async {
    final fromUser = _firstNonEmpty([
      userData['displayName'],
      userData['name'],
    ]);
    if (fromUser != null) return fromUser;

    try {
      final profileDoc = await _firestore
          .collection(artistProfilesCollection)
          .doc(uid)
          .get();
      final profileData = profileDoc.data();
      if (profileData != null) {
        final fromProfile = _firstNonEmpty([
          profileData['stageName'],
          profileData['name'],
          profileData['displayName'],
        ]);
        if (fromProfile != null) return fromProfile;
      }
    } catch (_) {
      // Non-fatal: fall back to provided name.
    }

    return fallbackName.trim().isNotEmpty ? fallbackName.trim() : 'Artist';
  }

  @visibleForTesting
  static void assertArtistRole(String? role) {
    final normalized = role?.trim().toLowerCase() ?? '';
    if (normalized != AuthRole.artist.name) {
      throw const AuthFailure('Only artists can create or modify events.');
    }
  }

  @visibleForTesting
  static void assertEventOwnership(
    String? existingArtistId,
    String currentUid,
  ) {
    if (existingArtistId == null || existingArtistId.trim() != currentUid) {
      throw const AuthFailure(
        'Unauthorized: You can only modify your own events.',
      );
    }
  }

  @visibleForTesting
  Future<T> runEventOperation<T>(Future<T> Function() action) {
    return _runOperation(action);
  }

  Future<T> _runOperation<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on Failure {
      rethrow;
    } on SocketException {
      throw const ServerFailure(
        'Network connection failed. Please check your internet and try again.',
        code: 'network-request-failed',
      );
    } on TimeoutException {
      throw const ServerFailure(
        'The request timed out. Please try again.',
        code: 'timeout',
      );
    } on FirebaseException catch (e) {
      throw ServerFailure(
        e.message ?? 'Unable to complete event operation.',
        code: e.code,
      );
    } on FormatException catch (e) {
      throw ServerFailure(
        'Invalid event data format: ${e.message}',
        code: 'data-loss',
      );
    } catch (e) {
      throw ServerFailure('Unexpected event error: $e');
    }
  }

  static String? _firstNonEmpty(List<dynamic> candidates) {
    for (final candidate in candidates) {
      final str = candidate?.toString().trim();
      if (str != null && str.isNotEmpty) {
        return str;
      }
    }
    return null;
  }
}
