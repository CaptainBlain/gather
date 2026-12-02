import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gather/app.dart';
import 'package:gather/core/providers/clock_provider.dart';
import 'package:gather/features/bookings/application/bookings_providers.dart';
import 'package:gather/features/bookings/data/in_memory_bookings_repository.dart';
import 'package:gather/features/bookings/domain/booking.dart';
import 'package:gather/features/events/application/events_providers.dart';
import 'package:gather/features/events/data/in_memory_events_repository.dart';
import 'package:gather/features/events/domain/event.dart';
import 'package:gather/features/events/presentation/map_screen.dart';
import 'package:gather/features/events/presentation/widgets/category_filter_bar.dart';
import 'package:gather/features/events/presentation/widgets/event_card.dart';

import 'fakes.dart';
import 'fixtures.dart';

/// Pumps the whole app on a phone sized screen with in memory data, a fixed
/// clock, test fonts and no map tiles.
Future<RecordingPaymentService> pumpGatherApp(
  WidgetTester tester, {
  List<Event>? events,
  List<Booking> bookings = const [],
}) async {
  tester.view
    ..physicalSize = const Size(1170, 2532)
    ..devicePixelRatio = 3;
  addTearDown(tester.view.reset);

  final eventsRepository = InMemoryEventsRepository(events ?? sampleEvents());
  final bookingsRepository = InMemoryBookingsRepository(
    eventsRepository: eventsRepository,
    clock: () => testNow,
    initialBookings: bookings,
  );
  final payments = RecordingPaymentService();

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        clockProvider.overrideWithValue(() => testNow),
        eventsRepositoryProvider.overrideWithValue(eventsRepository),
        bookingsRepositoryProvider.overrideWithValue(bookingsRepository),
        paymentServiceProvider.overrideWithValue(payments),
        mapTilesEnabledProvider.overrideWithValue(false),
      ],
      child: const GatherApp(useGoogleFonts: false),
    ),
  );
  await tester.pumpAndSettle();
  return payments;
}

/// Taps a bottom navigation destination by its label.
Future<void> openTab(WidgetTester tester, String label) async {
  await tester.tap(
    find.descendant(of: find.byType(NavigationBar), matching: find.text(label)),
  );
  await tester.pumpAndSettle();
}

/// Scrolls the main vertical list until [finder] is built and visible.
Future<void> scrollTo(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(
    finder,
    200,
    scrollable: find
        .byWidgetPredicate(
          (widget) =>
              widget is Scrollable &&
              widget.axisDirection == AxisDirection.down,
        )
        .first,
  );
  await tester.pumpAndSettle();
}

/// Scrolls the category chips sideways until [label] is visible, then taps it.
/// Pass [backwards] to scroll towards the start of the list.
Future<void> tapCategory(
  WidgetTester tester,
  String label, {
  bool backwards = false,
}) async {
  final chip = find.widgetWithText(ChoiceChip, label);
  await tester.scrollUntilVisible(
    chip,
    backwards ? -150 : 150,
    scrollable: find.descendant(
      of: find.byType(CategoryFilterBar),
      matching: find.byType(Scrollable),
    ),
  );
  await tester.tap(chip);
  await tester.pumpAndSettle();
}

/// Finds the Discover list card for the event titled [title].
Finder eventCardTitled(String title) =>
    find.ancestor(of: find.text(title), matching: find.byType(EventCard));

/// Scrolls Discover to the list card for [title] and opens it.
Future<void> openEventCard(WidgetTester tester, String title) async {
  await scrollTo(tester, eventCardTitled(title));
  await tester.tap(eventCardTitled(title));
  await tester.pumpAndSettle();
}
