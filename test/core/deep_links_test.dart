import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gather/core/routing/deep_links.dart';

import '../helpers/test_app.dart';

/// Delivers [link] to the running app the way iOS and Android do.
Future<void> openLink(WidgetTester tester, String link) async {
  await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
    'flutter/navigation',
    const JSONMethodCodec().encodeMethodCall(
      MethodCall('pushRouteInformation', {'location': link, 'state': null}),
    ),
    (_) {},
  );
  await tester.pumpAndSettle();
}

void main() {
  group('DeepLinks.resolve', () {
    const cases = {
      'gather://event/evt-1': '/events/evt-1',
      'gather://event/evt-1/': '/events/evt-1',
      'gather:///event/evt-1': '/events/evt-1',
      'gather://event/a%2Fb': '/events/a%2Fb',
      'gather://event': '/discover',
      'gather://somewhere/else': '/discover',
      'https://bls-gather-showcase.web.app/events/evt-1': '/events/evt-1',
      'https://bls-gather-showcase.web.app': '/discover',
    };
    for (final MapEntry(key: link, value: location) in cases.entries) {
      test('$link opens $location', () {
        expect(DeepLinks.resolve(Uri.parse(link)), location);
      });
    }

    test('leaves in app locations alone', () {
      expect(DeepLinks.resolve(Uri.parse('/events/evt-1')), isNull);
      expect(DeepLinks.resolve(Uri.parse('/bookings')), isNull);
    });
  });

  testWidgets('a cold start from a link opens the event', (tester) async {
    tester.platformDispatcher.defaultRouteNameTestValue =
        'gather://event/evt-climb';
    addTearDown(tester.platformDispatcher.clearDefaultRouteNameTestValue);
    await pumpGatherApp(tester);

    expect(find.text('Bouldering social'), findsWidgets);
    expect(find.text('About this event'), findsOneWidget);
  });

  testWidgets('a link opens its event, and back goes to Discover', (
    tester,
  ) async {
    await pumpGatherApp(tester);
    await openTab(tester, 'Bookings');

    await openLink(tester, 'gather://event/evt-climb');
    expect(find.text('About this event'), findsOneWidget);

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text('About this event'), findsNothing);
    expect(find.text('Find your people'), findsOneWidget);
  });

  testWidgets('a link to a missing event offers a way back', (tester) async {
    await pumpGatherApp(tester);
    await openLink(
      tester,
      'https://bls-gather-showcase.web.app/events/evt-gone',
    );

    expect(find.text('Event not found'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Browse events'));
    await tester.pumpAndSettle();
    expect(find.text('Find your people'), findsOneWidget);
  });
}
