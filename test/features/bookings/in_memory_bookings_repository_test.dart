import 'package:flutter_test/flutter_test.dart';
import 'package:gather/features/bookings/data/in_memory_bookings_repository.dart';
import 'package:gather/features/events/data/events_repository.dart';
import 'package:gather/features/events/data/in_memory_events_repository.dart';

import '../../helpers/fixtures.dart';

void main() {
  late InMemoryEventsRepository events;
  late InMemoryBookingsRepository bookings;
  final event = buildEvent(
    id: 'evt',
    capacity: 4,
    spotsTaken: 1,
    pricePence: 1500,
  );

  setUp(() {
    events = InMemoryEventsRepository([event]);
    bookings = InMemoryBookingsRepository(
      eventsRepository: events,
      clock: () => testNow,
      initialBookings: [buildBooking(id: 'old', eventId: 'evt', quantity: 1)],
    );
  });

  tearDown(() async {
    await bookings.dispose();
    await events.dispose();
  });

  test('starts with the initial bookings', () async {
    expect((await bookings.watchBookings().first).map((b) => b.id), ['old']);
  });

  test('createBooking records the booking and reserves places', () async {
    final booking = await bookings.createBooking(
      event: event,
      quantity: 2,
      paymentReference: 'test_pay_1',
    );

    expect(booking.totalPence, 3000);
    expect(booking.createdAt, testNow);
    final all = await bookings.watchBookings().first;
    expect(all.first, booking, reason: 'newest booking comes first');
    expect((await events.watchEvent('evt').first)!.spotsLeft, 1);
  });

  test('createBooking fails without saving when places run out', () async {
    await expectLater(
      bookings.createBooking(event: event, quantity: 4, paymentReference: 'x'),
      throwsA(isA<NotEnoughSpotsException>()),
    );
    expect(await bookings.watchBookings().first, hasLength(1));
  });
}
