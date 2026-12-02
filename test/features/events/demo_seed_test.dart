import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:gather/features/events/data/demo_seed.dart';
import 'package:gather/features/events/domain/event_category.dart';

import '../../helpers/fixtures.dart';

void main() {
  late DemoSeed seed;

  setUpAll(() {
    final raw = File(DemoSeed.assetPath).readAsStringSync();
    seed = DemoSeed.fromJson(
      jsonDecode(raw) as Map<String, Object?>,
      today: testNow,
    );
  });

  test('has at least 15 upcoming events across four cities', () {
    final upcoming = seed.events.where((e) => !e.hasEndedAt(testNow)).toList();
    expect(upcoming.length, greaterThanOrEqualTo(15));
    expect(seed.events.map((e) => e.city).toSet(), {
      'London',
      'Manchester',
      'Bristol',
      'Birmingham',
    });
  });

  test('covers every category', () {
    expect(
      seed.events.map((e) => e.category).toSet(),
      EventCategory.values.toSet(),
    );
  });

  test('event ids are unique', () {
    final ids = seed.events.map((e) => e.id).toList();
    expect(ids.toSet().length, ids.length);
  });

  test('resolves dates relative to today', () {
    final run = seed.events.firstWhere((e) => e.id == 'evt-bhm-canal-loop');
    expect(run.startsAt, DateTime(2026, 6, 2, 18, 30));
  });

  test('seeds past bookings with totals from the event price', () {
    expect(seed.bookings, isNotEmpty);
    for (final booking in seed.bookings) {
      final event = seed.events.firstWhere((e) => e.id == booking.eventId);
      expect(event.hasEndedAt(testNow), isTrue);
      expect(booking.totalPence, event.pricePence * booking.quantity);
    }
  });

  test('copy contains no em or en dashes', () {
    final raw = File(DemoSeed.assetPath).readAsStringSync();
    expect(raw.contains('\u2014'), isFalse);
    expect(raw.contains('\u2013'), isFalse);
  });
}
