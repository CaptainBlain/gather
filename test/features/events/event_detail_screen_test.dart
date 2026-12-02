import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_app.dart';

void main() {
  testWidgets('shows the event information and a booking button', (
    tester,
  ) async {
    await pumpGatherApp(tester);
    await openEventCard(tester, 'Bouldering social');

    expect(find.text('About this event'), findsOneWidget);
    expect(find.text('Your host'), findsOneWidget);
    expect(find.text('Sam Host'), findsOneWidget);
    expect(find.text('£14 per person'), findsOneWidget);
    expect(find.text('15 spots left'), findsOneWidget);

    final book = find.widgetWithText(FilledButton, 'Book a place');
    expect(tester.widget<FilledButton>(book).onPressed, isNotNull);
  });

  testWidgets('sold out events cannot be booked', (tester) async {
    await pumpGatherApp(tester);
    await openEventCard(tester, 'Harvest supper');

    final button = find.widgetWithText(FilledButton, 'Sold out');
    expect(button, findsOneWidget);
    expect(tester.widget<FilledButton>(button).onPressed, isNull);
  });

  testWidgets('back returns to Discover', (tester) async {
    await pumpGatherApp(tester);
    await openEventCard(tester, 'Bouldering social');

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text('About this event'), findsNothing);
    expect(eventCardTitled('Bouldering social'), findsOneWidget);
  });
}
