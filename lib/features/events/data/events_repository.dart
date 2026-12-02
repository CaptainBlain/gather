import '../domain/event.dart';

/// Source of truth for events.
///
/// The app talks only to this interface. `InMemoryEventsRepository` backs the
/// demo and the tests, `FirestoreEventsRepository` reads Cloud Firestore.
/// Events are read only here: places are reserved as part of creating a
/// booking (see `BookingsRepository`), so the two always change together.
abstract interface class EventsRepository {
  /// All events, ordered by start time. Emits again whenever an event changes.
  Stream<List<Event>> watchEvents();

  /// A single event, or `null` if it does not exist.
  Stream<Event?> watchEvent(String id);
}

class EventNotFoundException implements Exception {
  const EventNotFoundException(this.eventId);

  final String eventId;

  @override
  String toString() => 'EventNotFoundException: $eventId';
}

class NotEnoughSpotsException implements Exception {
  const NotEnoughSpotsException({
    required this.requested,
    required this.available,
  });

  final int requested;
  final int available;

  @override
  String toString() =>
      'NotEnoughSpotsException: requested $requested, available $available';
}
