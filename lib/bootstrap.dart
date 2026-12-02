import 'package:flutter/services.dart';
import 'package:flutter_riverpod/misc.dart';

import 'core/firebase/firebase_bootstrap.dart';
import 'core/providers/clock_provider.dart';
import 'features/bookings/application/bookings_providers.dart';
import 'features/bookings/data/in_memory_bookings_repository.dart';
import 'features/events/application/events_providers.dart';
import 'features/events/data/demo_seed.dart';
import 'features/events/data/in_memory_events_repository.dart';

/// Where the app reads and writes its data.
enum Backend {
  /// Bundled demo data held in memory. Needs no setup and no network.
  memory,

  /// Cloud Firestore with anonymous Firebase Auth.
  firebase;

  /// Chosen with `--dart-define=GATHER_BACKEND=memory|firebase`.
  static Backend get selected => Backend.values.byName(
    const String.fromEnvironment('GATHER_BACKEND', defaultValue: 'memory'),
  );
}

/// Provider overrides for the selected [Backend].
Future<List<Override>> appOverrides({required AssetBundle bundle}) =>
    switch (Backend.selected) {
      Backend.memory => demoOverrides(bundle: bundle),
      Backend.firebase => firebaseOverrides(),
    };

/// Loads the bundled demo data and returns the provider overrides that wire
/// the in memory repositories into the app.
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
