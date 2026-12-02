import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gather/core/providers/clock_provider.dart';
import 'package:gather/features/events/application/events_providers.dart';
import 'package:gather/features/events/data/in_memory_events_repository.dart';
import 'package:gather/features/events/domain/event_category.dart';

import '../../helpers/fixtures.dart';

void main() {
  late ProviderContainer container;

  setUp(() async {
    container = ProviderContainer.test(
      overrides: [
        clockProvider.overrideWithValue(() => testNow),
        eventsRepositoryProvider.overrideWithValue(
          InMemoryEventsRepository(sampleEvents()),
        ),
      ],
    );
    container.listen(eventsProvider, (_, _) {});
    await container.read(eventsProvider.future);
  });

  test('upcoming events exclude events that have ended', () {
    expect(
      container.read(upcomingEventsProvider).requireValue.map((e) => e.id),
      ['evt-run', 'evt-climb', 'evt-supper'],
    );
  });

  test('featured events are upcoming and flagged', () {
    expect(
      container.read(featuredEventsProvider).requireValue.map((e) => e.id),
      ['evt-run', 'evt-climb'],
    );
  });

  test('filters by category, and selecting it again clears it', () {
    final filter = container.read(discoverFilterProvider.notifier);

    filter.toggleCategory(EventCategory.climbing);
    expect(
      container.read(filteredEventsProvider).requireValue.map((e) => e.id),
      ['evt-climb'],
    );

    filter.toggleCategory(EventCategory.climbing);
    expect(container.read(filteredEventsProvider).requireValue, hasLength(3));
  });

  test('search matches title, venue and city, ignoring case', () {
    final filter = container.read(discoverFilterProvider.notifier);

    filter.setQuery('BRISTOL');
    expect(
      container.read(filteredEventsProvider).requireValue.map((e) => e.id),
      ['evt-supper'],
    );

    filter.setQuery('nothing like this');
    expect(container.read(filteredEventsProvider).requireValue, isEmpty);

    filter.clear();
    expect(container.read(discoverFilterProvider).isActive, isFalse);
  });

  test('eventProvider finds an event by id', () {
    expect(
      container.read(eventProvider('evt-climb')).requireValue?.title,
      'Bouldering social',
    );
    expect(container.read(eventProvider('missing')).requireValue, isNull);
  });
}
