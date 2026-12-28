import '../../data/models/event_model.dart';

/// Abstract domain repository interface for Events (US38, US18, US19, US21).
abstract class EventRepository {
  /// Creates and persists an event (published or draft) owned by the
  /// currently authenticated artist.
  Future<EventModel> createEvent(EventModel event, {bool isDraft = false});

  /// Updates an existing event owned by the currently authenticated artist.
  Future<EventModel> updateEvent(EventModel event);

  /// Publishes an existing draft event owned by the currently authenticated artist.
  Future<EventModel> publishDraft(String eventId);

  /// Retrieves all published events for discovery and upcoming listings.
  Future<List<EventModel>> getPublishedEvents();

  /// Retrieves events created by the given artist, or the currently
  /// authenticated artist when [artistId] is omitted.
  ///
  /// Excludes drafts by default unless [includeDrafts] is `true`.
  Future<List<EventModel>> getEventsByArtist({
    String? artistId,
    bool includeDrafts = false,
  });

  /// Retrieves a single event by its [eventId], or `null` if not found.
  Future<EventModel?> getEventById(String eventId);

  /// Toggles the bookmark state of [eventId] for the authenticated user and
  /// returns the new bookmark state (`true` if bookmarked).
  Future<bool> toggleBookmark(String eventId);

  /// Retrieves the set of event IDs bookmarked by the authenticated user.
  Future<Set<String>> getBookmarkedEventIds();
}
