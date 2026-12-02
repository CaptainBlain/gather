import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';

import '../../../core/providers/clock_provider.dart';
import '../../../core/utils/async_value_x.dart';
import '../../events/application/events_providers.dart';
import '../../events/domain/event.dart';
import '../data/bookings_repository.dart';
import '../data/payment_service.dart';
import '../domain/booking.dart';

/// Provided at start up (see `main.dart`) and overridden in tests.
final bookingsRepositoryProvider = Provider<BookingsRepository>(
  (ref) =>
      throw UnimplementedError('bookingsRepositoryProvider must be overridden'),
);

final paymentServiceProvider = Provider<PaymentService>(
  (ref) => TestPaymentService(),
);

final bookingsProvider = StreamProvider<List<Booking>>(
  (ref) => ref.watch(bookingsRepositoryProvider).watchBookings(),
);

/// A booking joined with the event it is for.
@immutable
class BookedEvent {
  const BookedEvent({required this.booking, required this.event});

  final Booking booking;
  final Event event;
}

/// Every booking with its event. Bookings for unknown events are skipped.
final bookedEventsProvider = Provider<AsyncValue<List<BookedEvent>>>((ref) {
  return combineAsync(ref.watch(bookingsProvider), ref.watch(eventsProvider), (
    bookings,
    events,
  ) {
    final byId = {for (final event in events) event.id: event};
    return [
      for (final booking in bookings)
        if (byId[booking.eventId] case final event?)
          BookedEvent(booking: booking, event: event),
    ];
  });
});

/// Bookings for events that have not finished, soonest first.
final upcomingBookingsProvider = Provider<AsyncValue<List<BookedEvent>>>((ref) {
  final now = ref.watch(clockProvider)();
  return ref
      .watch(bookedEventsProvider)
      .whenData(
        (items) =>
            items.where((item) => !item.event.hasEndedAt(now)).toList()
              ..sort((a, b) => a.event.startsAt.compareTo(b.event.startsAt)),
      );
});

/// Bookings for events that have finished, most recent first.
final pastBookingsProvider = Provider<AsyncValue<List<BookedEvent>>>((ref) {
  final now = ref.watch(clockProvider)();
  return ref
      .watch(bookedEventsProvider)
      .whenData(
        (items) =>
            items.where((item) => item.event.hasEndedAt(now)).toList()
              ..sort((a, b) => b.event.startsAt.compareTo(a.event.startsAt)),
      );
});

/// Total tickets the member holds for one event.
ProviderListenable<int> ticketsForEventProvider(String eventId) =>
    bookingsProvider.select(
      (bookings) => (bookings.value ?? const <Booking>[])
          .where((booking) => booking.eventId == eventId)
          .fold(0, (total, booking) => total + booking.quantity),
    );
