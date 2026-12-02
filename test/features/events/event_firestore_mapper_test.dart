import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gather/features/events/data/event_firestore_mapper.dart';

import '../../helpers/fixtures.dart';

void main() {
  test('an event survives a round trip through its Firestore document', () {
    final event = buildEvent(
      id: 'evt-climb',
      city: 'Manchester',
      pricePence: 1400,
      featured: true,
    );

    final data = EventFirestoreMapper.toFirestore(event);
    expect(data['location'], isA<GeoPoint>());
    expect(data['startsAt'], isA<Timestamp>());
    expect(data['category'], 'run_club');

    expect(EventFirestoreMapper.fromFirestore('evt-climb', data), event);
  });

  test('featured defaults to false when missing', () {
    final data = EventFirestoreMapper.toFirestore(buildEvent())
      ..remove('featured');
    expect(EventFirestoreMapper.fromFirestore('evt-1', data).featured, isFalse);
  });
}
