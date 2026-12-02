import 'dart:async';

import '../../../core/providers/clock_provider.dart';
import '../../events/data/in_memory_events_repository.dart';
import '../../events/domain/event.dart';
import '../domain/booking.dart';
import 'bookings_repository.dart';

/// Keeps bookings in memory and reserves places on the in memory events.
class InMemoryBookingsRepository implements BookingsRepository {
  InMemoryBookingsRepository({
    required InMemoryEventsRepository eventsRepository,
    required Clock clock,
    Iterable<Booking> initialBookings = const [],
  }) : _eventsRepository = eventsRepository,
       _clock = clock,
       _bookings = [...initialBookings];

  final InMemoryEventsRepository _eventsRepository;
  final Clock _clock;
  final List<Booking> _bookings;
  final StreamController<void> _changes = StreamController<void>.broadcast();
  int _sequence = 1000;

  List<Booking> get _sorted =>
      [..._bookings]..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  @override
  Stream<List<Booking>> watchBookings() {
    StreamSubscription<void>? subscription;
    late final StreamController<List<Booking>> controller;
    controller = StreamController<List<Booking>>(
      onListen: () {
        controller.add(_sorted);
        subscription = _changes.stream.listen((_) => controller.add(_sorted));
      },
      onCancel: () => subscription?.cancel(),
    );
    return controller.stream;
  }

  @override
  Future<Booking> createBooking({
    required Event event,
    required int quantity,
    required String paymentReference,
  }) async {
    await _eventsRepository.reserveSpots(eventId: event.id, quantity: quantity);
    _sequence++;
    final booking = Booking(
      id: 'GTH-$_sequence',
      eventId: event.id,
      quantity: quantity,
      totalPence: event.pricePence * quantity,
      paymentReference: paymentReference,
      createdAt: _clock(),
    );
    _bookings.add(booking);
    _changes.add(null);
    return booking;
  }

  Future<void> dispose() => _changes.close();
}
