import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/providers/clock_provider.dart';
import 'features/bookings/application/bookings_providers.dart';
import 'features/bookings/data/in_memory_bookings_repository.dart';
import 'features/events/application/events_providers.dart';
import 'features/events/data/demo_seed.dart';
import 'features/events/data/in_memory_events_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // The demo runs entirely on bundled data. Swapping these two overrides for
  // Firestore backed repositories is all a live backend needs.
  const Clock clock = DateTime.now;
  final seed = await DemoSeed.load(rootBundle, today: clock());
  final eventsRepository = InMemoryEventsRepository(seed.events);
  final bookingsRepository = InMemoryBookingsRepository(
    eventsRepository: eventsRepository,
    clock: clock,
    initialBookings: seed.bookings,
  );

  runApp(
    ProviderScope(
      overrides: [
        eventsRepositoryProvider.overrideWithValue(eventsRepository),
        bookingsRepositoryProvider.overrideWithValue(bookingsRepository),
      ],
      child: const GatherApp(),
    ),
  );
}
