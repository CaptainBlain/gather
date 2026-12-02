import 'package:flutter/services.dart';
import 'package:flutter_riverpod/misc.dart';

import 'core/providers/clock_provider.dart';
import 'features/bookings/application/bookings_providers.dart';
import 'features/bookings/data/in_memory_bookings_repository.dart';
import 'features/events/application/events_providers.dart';
import 'features/events/data/demo_seed.dart';
import 'features/events/data/in_memory_events_repository.dart';

/// Loads the bundled demo data and returns the provider overrides that wire
/// the in memory repositories into the app.
///
/// Swapping these overrides for Firestore backed repositories is all a live
/// backend needs.
Future<List<Override>> demoOverrides({
  required AssetBundle bundle,
  Clock clock = DateTime.now,
}) async {
  final seed = await DemoSeed.load(bundle, today: clock());
  final eventsRepository = InMemoryEventsRepository(seed.events);
  final bookingsRepository = InMemoryBookingsRepository(
    eventsRepository: eventsRepository,
    clock: clock,
    initialBookings: seed.bookings,
  );
  return [
    clockProvider.overrideWithValue(clock),
    eventsRepositoryProvider.overrideWithValue(eventsRepository),
    bookingsRepositoryProvider.overrideWithValue(bookingsRepository),
  ];
}
