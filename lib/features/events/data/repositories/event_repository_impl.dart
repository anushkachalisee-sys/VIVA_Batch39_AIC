import '../../../../core/errors/failures.dart';
import '../../domain/repositories/event_repository.dart';
import '../datasources/event_remote_datasource.dart';
import '../models/event_model.dart';

/// Repository implementation for [EventRepository] backed by [EventRemoteDataSource].
class EventRepositoryImpl implements EventRepository {
  final EventRemoteDataSource remoteDataSource;

  EventRepositoryImpl({required this.remoteDataSource});

  @override
  Future<EventModel> createEvent(EventModel event, {bool isDraft = false}) async {
    try {
      return await remoteDataSource.createEvent(event, isDraft: isDraft);
    } on Failure {
      rethrow;
    } catch (e) {
      throw ServerFailure('Failed to create event: $e');
    }
  }

  @override
  Future<EventModel> updateEvent(EventModel event) async {
    try {
      return await remoteDataSource.updateEvent(event);
    } on Failure {
      rethrow;
    } catch (e) {
      throw ServerFailure('Failed to update event: $e');
    }
  }

  @override
  Future<EventModel> publishDraft(String eventId) async {
    try {
      return await remoteDataSource.publishDraft(eventId);
    } on Failure {
      rethrow;
    } catch (e) {
      throw ServerFailure('Failed to publish draft event: $e');
    }
  }

  @override
  Future<List<EventModel>> getPublishedEvents() async {
    try {
      return await remoteDataSource.getPublishedEvents();
    } on Failure {
      rethrow;
    } catch (e) {
      throw ServerFailure('Failed to load events: $e');
    }
  }

  @override
  Future<List<EventModel>> getEventsByArtist({
    String? artistId,
    bool includeDrafts = false,
  }) async {
    try {
      return await remoteDataSource.getEventsByArtist(
        artistId: artistId,
        includeDrafts: includeDrafts,
      );
    } on Failure {
      rethrow;
    } catch (e) {
      throw ServerFailure('Failed to load artist events: $e');
    }
  }

  @override
  Future<EventModel?> getEventById(String eventId) async {
    try {
      return await remoteDataSource.getEventById(eventId);
    } on Failure {
      rethrow;
    } catch (e) {
      throw ServerFailure('Failed to load event details: $e');
    }
  }

  @override
  Future<bool> toggleBookmark(String eventId) async {
    try {
      return await remoteDataSource.toggleBookmark(eventId);
    } on Failure {
      rethrow;
    } catch (e) {
      throw ServerFailure('Failed to update bookmark: $e');
    }
  }

  @override
  Future<Set<String>> getBookmarkedEventIds() async {
    try {
      return await remoteDataSource.getBookmarkedEventIds();
    } on Failure {
      rethrow;
    } catch (e) {
      throw ServerFailure('Failed to load bookmarked events: $e');
    }
  }
}
