// Walks discover, booking, bookings and the map at a human pace so the host
// can record the README demo video. Run it with tool/capture_demo_video.sh.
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

/// Set by tool/capture_demo_video.sh. The test writes `start` into this
/// folder when the first screen is ready and `stop` when the walk is over;
/// the host starts and stops `simctl io recordVideo` in response and writes
/// `recording` once the recorder is running.
const _recordDir = String.fromEnvironment('RECORD_DIR');

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  // Draw every frame as it happens, so animations are smooth on video.
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  /// Lets the viewer take in the screen before the next step.
  Future<void> linger(WidgetTester tester, [int ms = 1200]) async {
    await tester.pumpAndSettle();
    await Future<void>.delayed(Duration(milliseconds: ms));
    await tester.pumpAndSettle();
  }

  Future<void> tapAndLinger(
    WidgetTester tester,
    Finder finder, [
    int ms = 1200,
  ]) async {
    await tester.tap(finder);
    await linger(tester, ms);
  }

  /// A slow drag, so scrolling reads as a person's gesture on video.
  Future<void> slowDrag(
    WidgetTester tester,
    Finder finder,
    Offset offset,
  ) async {
    await tester.timedDrag(finder, offset, const Duration(milliseconds: 700));
    await linger(tester, 800);
  }

  /// Writes [name] for the host. After `start`, waits until the recorder
  /// confirms it is running, so the opening screen is on the video.
  Future<void> signal(String name) async {
    if (_recordDir.isEmpty) return;
    File('$_recordDir/$name').writeAsStringSync('');
    if (name != 'start') return;
    final recording = File('$_recordDir/recording');
    final deadline = DateTime.now().add(const Duration(seconds: 30));
    while (!recording.existsSync()) {
      if (DateTime.now().isAfter(deadline)) {
        fail('Timed out waiting for the host to start recording');
      }
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
  }

  testWidgets('demo walk-through', (tester) async {
    final overrides = await demoOverrides(bundle: rootBundle);
    await tester.pumpWidget(
      ProviderScope(overrides: overrides, child: const GatherApp()),
    );
    ProviderScope.containerOf(
      tester.element(find.byType(GatherApp)),
    ).read(themeModeProvider.notifier).set(ThemeMode.light);
    await GoogleFonts.pendingFonts();
    await linger(tester, 1000);

    await signal('start');

    // Discover: filter by category, browse, then swipe the featured carousel.
    await linger(tester, 1500);
    await tapAndLinger(tester, find.widgetWithText(ChoiceChip, 'Supper club'));
    await tapAndLinger(tester, find.widgetWithText(ChoiceChip, 'All'), 600);
    await slowDrag(
      tester,
      find.byType(CustomScrollView).first,
      const Offset(0, -320),
    );
    await slowDrag(
      tester,
      find.byType(CustomScrollView).first,
      const Offset(0, 320),
    );
    await slowDrag(tester, find.byType(PageView), const Offset(-300, 0));

    // Event detail for the paid supper club, which shows every booking step.
    await tapAndLinger(
      tester,
      find.descendant(
        of: find.byType(FeaturedCarousel),
        matching: find.text('Autumn harvest supper'),
      ),
      1600,
    );
    await slowDrag(
      tester,
      find.byType(CustomScrollView).last,
      const Offset(0, -260),
    );

    // Booking: two tickets, test payment, confirmation.
    await tapAndLinger(
      tester,
      find.widgetWithText(FilledButton, 'Book a place'),
    );
    await tapAndLinger(tester, find.byTooltip('Add a ticket'));
    await tapAndLinger(tester, find.widgetWithText(FilledButton, 'Continue'));
    await slowDrag(tester, find.byType(ListView).last, const Offset(0, -240));
    await tapAndLinger(tester, find.textContaining('(test)'), 2400);

    // Bookings, with the new ticket upcoming.
    await tapAndLinger(tester, find.text('View my bookings'), 1800);

    // Map: glide to London and open a pin.
    await tapAndLinger(
      tester,
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Map'),
      ),
    );
    await tapAndLinger(tester, find.widgetWithText(ChoiceChip, 'London'), 3000);
    await tapAndLinger(
      tester,
      find.byWidgetPredicate(
        (widget) =>
            widget is EventMarker && widget.event.venueName == 'Victoria Park',
      ),
      2500,
    );
    expect(find.byType(EventCard), findsOneWidget);

    await signal('stop');
  });
}
