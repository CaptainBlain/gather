import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_app.dart';

void main() {
  testWidgets('shows the member and toggles interests', (tester) async {
    await pumpGatherApp(tester);
    await openTab(tester, 'Profile');

    expect(find.text('Alex Morgan'), findsOneWidget);
    expect(_interestCount(tester), 3);

    await tester.tap(find.widgetWithText(FilterChip, 'Pottery'));
    await tester.pumpAndSettle();
    expect(_interestCount(tester), 4);
    expect(
      tester
          .widget<FilterChip>(find.widgetWithText(FilterChip, 'Pottery'))
          .selected,
      isTrue,
    );
  });

  testWidgets('switches the app to dark mode', (tester) async {
    await pumpGatherApp(tester);
    await openTab(tester, 'Profile');

    await tester.ensureVisible(find.text('Dark'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();

    final context = tester.element(find.text('Dark'));
    expect(Theme.of(context).brightness, Brightness.dark);
  });
}

/// Reads the number shown on the Interests stat tile.
int _interestCount(WidgetTester tester) {
  final tile = find.ancestor(
    of: find.text('Interests').first,
    matching: find.byType(Column),
  );
  final value = tester
      .widgetList<Text>(
        find.descendant(of: tile.first, matching: find.byType(Text)),
      )
      .first
      .data!;
  return int.parse(value);
}
