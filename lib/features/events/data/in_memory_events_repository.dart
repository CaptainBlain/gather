import 'dart:async';

import '../domain/event.dart';
import 'events_repository.dart';

/// Keeps events in memory. Used for the demo build and in tests.
class InMemoryEventsRepository implements EventsRepository {
  InMemoryEventsRepository(Iterable<Event> events)
    : _events = {for (final event in events) event.id: event};

  final Map<String, Event> _events;
  final StreamController<void> _changes = StreamController<void>.broadcast();

  List<Event> get _sorted =>
      _events.values.toList()..sort((a, b) => a.startsAt.compareTo(b.startsAt));

  @override
  Stream<List<Event>> watchEvents() => _watch(() => _sorted);

  @override
  Stream<Event?> watchEvent(String id) => _watch(() => _events[id]);

  /// Holds [quantity] places on an event. Called by
  /// `InMemoryBookingsRepository` when a booking is made.
  ///
  /// Throws [EventNotFoundException] or [NotEnoughSpotsException].
  Future<void> reserveSpots({
    required String eventId,
    required int quantity,
  }) async {
    if (quantity < 1) {
      throw ArgumentError.value(quantity, 'quantity', 'must be at least 1');
    }
    final event = _events[eventId];
    if (event == null) throw EventNotFoundException(eventId);
    if (event.spotsLeft < quantity) {
      throw NotEnoughSpotsException(
        requested: quantity,
        available: event.spotsLeft,
      );
    }
    _events[eventId] = event.copyWith(spotsTaken: event.spotsTaken + quantity);
    _changes.add(null);
  }

  /// Emits the current value straight away, then again after every change.
  Stream<T> _watch<T>(T Function() read) {
    StreamSubscription<void>? subscription;
    late final StreamController<T> controller;
    controller = StreamController<T>(
      onListen: () {
        controller.add(read());
        subscription = _changes.stream.listen((_) => controller.add(read()));
      },
      onCancel: () => subscription?.cancel(),
    );
    return controller.stream;
  }

  Future<void> dispose() => _changes.close();
}
