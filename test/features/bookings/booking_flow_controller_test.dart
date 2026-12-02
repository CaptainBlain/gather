import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gather/core/providers/clock_provider.dart';
import 'package:gather/features/bookings/application/booking_flow_controller.dart';
import 'package:gather/features/bookings/application/bookings_providers.dart';
import 'package:gather/features/bookings/data/in_memory_bookings_repository.dart';
import 'package:gather/features/events/application/events_providers.dart';
import 'package:gather/features/events/data/in_memory_events_repository.dart';
import 'package:gather/features/events/domain/event.dart';

import '../../helpers/fakes.dart';
import '../../helpers/fixtures.dart';

void main() {
  late ProviderContainer container;
  late RecordingPaymentService payments;
  late InMemoryEventsRepository eventsRepository;

  final paid = buildEvent(
    id: 'paid',
    pricePence: 1500,
    capacity: 10,
    spotsTaken: 7,
  );
  final free = buildEvent(id: 'free', pricePence: 0);

  setUp(() async {
    payments = RecordingPaymentService();
    eventsRepository = InMemoryEventsRepository([paid, free]);
    container = ProviderContainer.test(
      overrides: [
        clockProvider.overrideWithValue(() => testNow),
        eventsRepositoryProvider.overrideWithValue(eventsRepository),
        bookingsRepositoryProvider.overrideWithValue(
          InMemoryBookingsRepository(
            eventsRepository: eventsRepository,
            clock: () => testNow,
          ),
        ),
        paymentServiceProvider.overrideWithValue(payments),
      ],
    );
    container
      ..listen(eventsProvider, (_, _) {})
      ..listen(bookingsProvider, (_, _) {});
    await container.read(eventsProvider.future);
    await container.read(bookingsProvider.future);
  });

  BookingFlowController controllerFor(Event event) {
    container.listen(bookingFlowProvider(event.id), (_, _) {});
    return container.read(bookingFlowProvider(event.id).notifier);
  }

  BookingFlowState stateFor(Event event) =>
      container.read(bookingFlowProvider(event.id));

  test('quantity is limited by the per booking cap and spots left', () {
    final controller = controllerFor(paid);

    controller.setQuantity(10, event: paid);
    expect(stateFor(paid).quantity, 3, reason: 'only 3 spots are left');

    controller.setQuantity(0, event: paid);
    expect(stateFor(paid).quantity, 1);

    expect(BookingFlowController.maxTicketsFor(free), 4);
  });

  test('confirm takes a test payment and books the places', () async {
    final controller = controllerFor(paid)
      ..setQuantity(2, event: paid)
      ..continueToReview();

    await controller.confirm(paid);

    final state = stateFor(paid);
    expect(state.step, BookingStep.confirmed);
    expect(state.booking!.quantity, 2);
    expect(state.booking!.paymentReference, 'test_pay_1');
    expect(payments.charges, [3000]);

    await Future<void>.delayed(Duration.zero);
    expect(container.read(upcomingBookingsProvider).requireValue, hasLength(1));
    expect(container.read(ticketsForEventProvider('paid')), 2);
    expect(container.read(eventProvider('paid')).requireValue!.spotsLeft, 1);
  });

  test('free events skip the payment step', () async {
    final controller = controllerFor(free)..continueToReview();
    await controller.confirm(free);

    expect(stateFor(free).step, BookingStep.confirmed);
    expect(stateFor(free).booking!.totalPence, 0);
    expect(payments.charges, isEmpty);
  });

  test('shows a friendly error when places run out mid booking', () async {
    final controller = controllerFor(paid)
      ..setQuantity(3, event: paid)
      ..continueToReview();
    // Someone else books two places first.
    await eventsRepository.reserveSpots(eventId: 'paid', quantity: 2);

    await controller.confirm(paid);

    final state = stateFor(paid);
    expect(state.step, BookingStep.review);
    expect(state.isSubmitting, isFalse);
    expect(state.errorMessage, contains('Only 1 places are left'));
  });

  test('confirm does nothing before the review step', () async {
    await controllerFor(paid).confirm(paid);
    expect(stateFor(paid).step, BookingStep.tickets);
    expect(payments.charges, isEmpty);
  });
}
