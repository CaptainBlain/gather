import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gather/features/bookings/presentation/widgets/booking_ticket.dart';

import '../../helpers/test_app.dart';

void main() {
  testWidgets('booking an event adds it to Bookings', (tester) async {
    final payments = await pumpGatherApp(tester);

    // Nothing booked yet.
    await openTab(tester, 'Bookings');
    expect(find.text('No plans yet'), findsOneWidget);
    await openTab(tester, 'Discover');

    // Open the event and start booking.
    await openEventCard(tester, 'Bouldering social');
    await tester.tap(find.widgetWithText(FilledButton, 'Book a place'));
    await tester.pumpAndSettle();

    // Step 1: choose two tickets.
    expect(find.text('How many places?'), findsOneWidget);
    await tester.tap(find.byTooltip('Add a ticket'));
    await tester.pumpAndSettle();
    expect(find.text('2 tickets  ·  £28'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Continue'));
    await tester.pumpAndSettle();

    // Step 2: review, with the test payment clearly labelled.
    expect(find.text('TEST MODE'), findsOneWidget);
    expect(find.textContaining('no money is taken'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Pay £28 (test)'));
    await tester.pumpAndSettle();

    // Step 3: confirmed.
    expect(find.text("You're going"), findsOneWidget);
    expect(find.text('GTH-1001'), findsOneWidget);
    expect(payments.charges, [2800]);

    await tester.tap(find.text('View my bookings'));
    await tester.pumpAndSettle();

    expect(find.text('Your bookings'), findsOneWidget);
    expect(find.text('Upcoming (1)'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(BookingTicket),
        matching: find.text('Bouldering social'),
      ),
      findsOneWidget,
    );
    expect(find.text('£28'), findsOneWidget);
  });

  testWidgets('a booked event shows a confirmation banner on its page', (
    tester,
  ) async {
    await pumpGatherApp(tester);

    await openEventCard(tester, 'Morning canal run');
    await tester.tap(find.widgetWithText(FilledButton, 'Book a place'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Continue'));
    await tester.pumpAndSettle();
    expect(find.textContaining('nothing to pay'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Confirm booking'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Back to event'));
    await tester.pumpAndSettle();

    expect(
      find.textContaining("You're going. You have 1 ticket"),
      findsOneWidget,
    );
  });
}
