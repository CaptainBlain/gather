import '../domain/event.dart';

/// Source of truth for events.
///
/// The app talks only to this interface. The in memory version backs the demo
/// and the tests; a Firestore version can implement the same contract later
/// (streams map naturally onto snapshot listeners, and [reserveSpots] onto a
/// transaction).
abstract interface class EventsRepository {
  /// All events, ordered by start time. Emits again whenever an event changes.
  Stream<List<Event>> watchEvents();

  /// A single event, or `null` if it does not exist.
  Stream<Event?> watchEvent(String id);

  /// Holds [quantity] places on an event.
  ///
  /// Throws [EventNotFoundException] or [NotEnoughSpotsException].
  Future<void> reserveSpots({required String eventId, required int quantity});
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
