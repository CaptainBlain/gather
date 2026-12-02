import 'dart:convert';

import 'package:flutter/services.dart';

import '../../bookings/domain/booking.dart';
import '../domain/event.dart';

/// Demo content bundled with the app in `assets/data/events.json`.
class DemoSeed {
  const DemoSeed({required this.events, required this.bookings});

  /// Parses the seed file. Event dates are resolved relative to [today].
  factory DemoSeed.fromJson(
    Map<String, Object?> json, {
    required DateTime today,
  }) {
    final events = (json['events']! as List<Object?>)
        .cast<Map<String, Object?>>()
        .map((item) => Event.fromSeedJson(item, today: today))
        .toList();
    final byId = {for (final event in events) event.id: event};

    final bookings = <Booking>[];
    for (final item
        in (json['bookings'] as List<Object?>? ?? const [])
            .cast<Map<String, Object?>>()) {
      final event = byId[item['eventId']! as String];
      if (event == null) continue;
      final quantity = item['quantity']! as int;
      bookings.add(
        Booking(
          id: item['id']! as String,
          eventId: event.id,
          quantity: quantity,
          totalPence: event.pricePence * quantity,
          paymentReference: item['paymentReference']! as String,
          createdAt: event.startsAt.subtract(const Duration(days: 7)),
        ),
      );
    }
    return DemoSeed(events: events, bookings: bookings);
  }

  static const assetPath = 'assets/data/events.json';

  static Future<DemoSeed> load(
    AssetBundle bundle, {
    required DateTime today,
  }) async {
    final raw = await bundle.loadString(assetPath);
    return DemoSeed.fromJson(
      jsonDecode(raw) as Map<String, Object?>,
      today: today,
    );
  }

  final List<Event> events;
  final List<Booking> bookings;
}
