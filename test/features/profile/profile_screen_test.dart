import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gather/features/profile/application/profile_providers.dart';
import 'package:gather/features/profile/presentation/profile_screen.dart';

import '../../helpers/test_app.dart';

void main() {
  testWidgets('shows the member and toggles interests', (tester) async {
    await pumpGatherApp(tester);
    await openTab(tester, 'Profile');

    expect(find.text('Alex Morgan'), findsOneWidget);
    expect(_interestCount(tester), 3);

    await _scrollProfileTo(tester, find.widgetWithText(FilterChip, 'Pottery'));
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

  testWidgets('a guest creates an account from Profile', (tester) async {
    await pumpGatherApp(tester);
    await openTab(tester, 'Profile');

    expect(find.text('You are browsing as a guest'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Create an account'));
    await tester.pumpAndSettle();

    // Validation runs before anything is sent.
    await tester.tap(find.widgetWithText(FilledButton, 'Create account'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Enter an email address'), findsOneWidget);
    expect(find.text('Use at least 8 characters'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email'),
      'sam@example.com',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      'long-enough',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Create account'));
    await tester.pumpAndSettle();

    expect(find.text('sam@example.com'), findsOneWidget);
    expect(find.text('Signed in'), findsOneWidget);
    expect(find.text('You are browsing as a guest'), findsNothing);
  });

  testWidgets('switches the app to dark mode', (tester) async {
    await pumpGatherApp(tester);
    await openTab(tester, 'Profile');

    await _scrollProfileTo(tester, find.text('Dark'));
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();

    final context = tester.element(find.text('Dark'));
    expect(Theme.of(context).brightness, Brightness.dark);
  });
}

/// The member's selected interests, read from the app's providers.
int _interestCount(WidgetTester tester) => ProviderScope.containerOf(
  tester.element(find.byType(ProfileScreen)),
).read(interestsProvider).length;

/// Scrolls the Profile list until [finder] is built and visible.
Future<void> _scrollProfileTo(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(
    finder,
    200,
    scrollable: find
        .descendant(
          of: find.byType(ProfileScreen),
          matching: find.byType(Scrollable),
        )
        .first,
  );
  await tester.pumpAndSettle();
}
