import 'package:flutter_test/flutter_test.dart';
import 'package:gather/features/events/data/events_repository.dart';
import 'package:gather/features/events/data/in_memory_events_repository.dart';

import '../../helpers/fixtures.dart';

void main() {
  late InMemoryEventsRepository repository;

  setUp(() {
    repository = InMemoryEventsRepository([
      buildEvent(id: 'later', startsInDays: 5),
      buildEvent(id: 'sooner', startsInDays: 1, capacity: 3, spotsTaken: 1),
    ]);
  });

  tearDown(() => repository.dispose());

  test('watchEvents emits events ordered by start time', () async {
    final events = await repository.watchEvents().first;
    expect(events.map((e) => e.id), ['sooner', 'later']);
  });

  test('watchEvent emits null for an unknown id', () async {
    expect(await repository.watchEvent('missing').first, isNull);
  });

  test('reserveSpots updates the event and notifies watchers', () async {
    final emissions = repository.watchEvent('sooner').take(2).toList();
    await repository.reserveSpots(eventId: 'sooner', quantity: 2);

    final values = await emissions;
    expect(values.first!.spotsLeft, 2);
    expect(values.last!.spotsLeft, 0);
    expect(values.last!.isSoldOut, isTrue);
  });

  test('reserveSpots rejects more places than are left', () {
    expect(
      repository.reserveSpots(eventId: 'sooner', quantity: 3),
      throwsA(
        isA<NotEnoughSpotsException>().having(
          (e) => e.available,
          'available',
          2,
        ),
      ),
    );
  });

  test('reserveSpots rejects unknown events and bad quantities', () {
    expect(
      repository.reserveSpots(eventId: 'missing', quantity: 1),
      throwsA(isA<EventNotFoundException>()),
    );
    expect(
      repository.reserveSpots(eventId: 'sooner', quantity: 0),
      throwsArgumentError,
    );
  });
}
