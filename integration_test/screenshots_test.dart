// Walks the main journeys on a real device and captures README screenshots
// in light and dark mode. Run it with tool/capture_screenshots.sh.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gather/app.dart';
import 'package:gather/bootstrap.dart';
import 'package:gather/features/events/presentation/widgets/event_card.dart';
import 'package:gather/features/events/presentation/widgets/event_marker.dart';
import 'package:gather/features/events/presentation/widgets/featured_carousel.dart';
import 'package:gather/features/profile/application/profile_providers.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:integration_test/integration_test.dart';

/// When set (by tool/capture_screenshots.sh), screenshots are taken by the
/// host with `simctl`, so they include the device status bar. The test asks
/// for a shot by writing `<name>.request` into this folder and waits until
/// the host has saved `<name>.png`. Without it, the plugin captures the app
/// window instead.
const _hostShotDir = String.fromEnvironment('SCREENSHOT_DIR');

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  Future<void> settle(
    WidgetTester tester, [
    Duration extra = Duration.zero,
  ]) async {
    await tester.pumpAndSettle();
    if (extra > Duration.zero) {
      await Future<void>.delayed(extra);
      await tester.pumpAndSettle();
    }
  }

  Future<void> capture(WidgetTester tester, String name) async {
    await settle(tester, const Duration(milliseconds: 600));
    if (_hostShotDir.isEmpty) {
      if (Platform.isAndroid) await binding.convertFlutterSurfaceToImage();
      await binding.takeScreenshot(name);
      return;
    }
    final request = File('$_hostShotDir/$name.request')..writeAsStringSync('');
    final png = File('$_hostShotDir/$name.png');
    final deadline = DateTime.now().add(const Duration(seconds: 30));
    while (request.existsSync() || !png.existsSync()) {
      if (DateTime.now().isAfter(deadline)) {
        fail('Timed out waiting for the host to capture $name');
      }
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
  }

  Future<void> tapAndSettle(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await settle(tester);
  }

  Future<void> openTab(WidgetTester tester, String label) => tapAndSettle(
    tester,
    find.descendant(of: find.byType(NavigationBar), matching: find.text(label)),
  );

  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    final suffix = mode == ThemeMode.dark ? '-dark' : '';

    testWidgets('capture screens ($suffix)', (tester) async {
      final overrides = await demoOverrides(bundle: rootBundle);
      await tester.pumpWidget(
        ProviderScope(overrides: overrides, child: const GatherApp()),
      );
      ProviderScope.containerOf(
        tester.element(find.byType(GatherApp)),
      ).read(themeModeProvider.notifier).set(mode);
      await GoogleFonts.pendingFonts();
      await settle(tester, const Duration(seconds: 1));

      // Discover.
      await capture(tester, 'discover$suffix');

      // Featured card into the event detail page. The second featured event
      // is a paid supper club, which shows the full payment step.
      await tester.drag(find.byType(PageView), const Offset(-300, 0));
      await settle(tester);
      await tapAndSettle(
        tester,
        find.descendant(
          of: find.byType(FeaturedCarousel),
          matching: find.text('Autumn harvest supper'),
        ),
      );
      await capture(tester, 'event-detail$suffix');

      // Booking flow.
      await tapAndSettle(
        tester,
        find.widgetWithText(FilledButton, 'Book a place'),
      );
      await tapAndSettle(tester, find.byTooltip('Add a ticket'));
      await capture(tester, 'booking-tickets$suffix');

      await tapAndSettle(tester, find.widgetWithText(FilledButton, 'Continue'));
      await tester.drag(find.byType(ListView).last, const Offset(0, -240));
      await capture(tester, 'booking-payment$suffix');

      await tester.tap(find.textContaining('(test)'));
      await settle(tester, const Duration(milliseconds: 1500));
      await capture(tester, 'booking-success$suffix');

      // Bookings, with the new booking upcoming.
      await tapAndSettle(tester, find.text('View my bookings'));
      await capture(tester, 'bookings$suffix');

      // Map, zoomed to London with a pin selected.
      await openTab(tester, 'Map');
      await tapAndSettle(tester, find.widgetWithText(ChoiceChip, 'London'));
      await settle(tester, const Duration(seconds: 3));
      await tapAndSettle(
        tester,
        find.byWidgetPredicate(
          (widget) =>
              widget is EventMarker &&
              widget.event.venueName == 'Victoria Park',
        ),
      );
      await settle(tester, const Duration(seconds: 2));
      expect(find.byType(EventCard), findsOneWidget);
      await capture(tester, 'map$suffix');

      // Profile.
      await openTab(tester, 'Profile');
      await capture(tester, 'profile$suffix');
    });
  }
}
