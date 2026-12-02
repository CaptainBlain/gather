import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gather/features/bookings/presentation/widgets/booking_ticket.dart';

import '../../helpers/fixtures.dart';
import '../../helpers/test_app.dart';

void main() {
  testWidgets('shows an empty state with a way back to Discover', (
    tester,
  ) async {
    await pumpGatherApp(tester);
    await openTab(tester, 'Bookings');

    expect(find.text('No plans yet'), findsOneWidget);
    await tester.tap(find.text('Discover events'));
    await tester.pumpAndSettle();
    expect(find.text('Find your people'), findsOneWidget);
  });

  testWidgets('lists past bookings under the Past tab', (tester) async {
    await pumpGatherApp(tester, bookings: [buildBooking()]);
    await openTab(tester, 'Bookings');

    expect(find.text('Past (1)'), findsOneWidget);
    await tester.tap(find.widgetWithText(Tab, 'Past (1)'));
    await tester.pumpAndSettle();

    expect(find.byType(BookingTicket), findsOneWidget);
    expect(find.text('Summer picnic'), findsOneWidget);
    expect(find.text('Attended'), findsOneWidget);
  });
}
