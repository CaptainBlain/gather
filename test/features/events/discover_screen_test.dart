import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gather/features/events/presentation/widgets/event_card.dart';

import '../../helpers/test_app.dart';

void main() {
  Finder cardTitled(String title) =>
      find.descendant(of: find.byType(EventCard), matching: find.text(title));

  testWidgets('shows featured events and the upcoming list', (tester) async {
    await pumpGatherApp(tester);

    expect(find.text('Find your people'), findsOneWidget);
    expect(find.text('Featured this week'), findsOneWidget);
    expect(find.text('3 events'), findsOneWidget);
    expect(cardTitled('Morning canal run'), findsOneWidget);
    await scrollTo(tester, cardTitled('Harvest supper'));
    expect(cardTitled('Bouldering social'), findsOneWidget);
    expect(
      find.text('Summer picnic'),
      findsNothing,
      reason: 'past events are hidden',
    );
  });

  testWidgets('filters the list by category', (tester) async {
    await pumpGatherApp(tester);

    await tapCategory(tester, 'Climbing');

    expect(find.text('Results'), findsOneWidget);
    expect(find.text('Featured this week'), findsNothing);
    expect(cardTitled('Bouldering social'), findsOneWidget);
    expect(cardTitled('Morning canal run'), findsNothing);
    expect(cardTitled('Harvest supper'), findsNothing);

    await tapCategory(tester, 'All', backwards: true);
    expect(find.text('3 events'), findsOneWidget);
  });

  testWidgets('search with no matches shows an empty state that resets', (
    tester,
  ) async {
    await pumpGatherApp(tester);

    await tester.enterText(find.byType(TextField), 'opera');
    await tester.pumpAndSettle();
    expect(find.text('Nothing matches yet'), findsOneWidget);

    await tester.tap(find.text('Clear filters'));
    await tester.pumpAndSettle();
    expect(find.text('3 events'), findsOneWidget);
  });

  testWidgets('meets tap target and labelling guidelines', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpGatherApp(tester);

    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    handle.dispose();
  });
}
