import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'event_category.dart';

/// A community event that members can discover and book.
@immutable
class Event {
  const Event({
    required this.id,
    required this.title,
    required this.category,
    required this.summary,
    required this.description,
    required this.hostName,
    required this.hostBio,
    required this.venueName,
    required this.address,
    required this.city,
    required this.latitude,
    required this.longitude,
    required this.startsAt,
    required this.duration,
    required this.pricePence,
    required this.capacity,
    required this.spotsTaken,
    this.featured = false,
  });

  /// Builds an event from the bundled seed data.
  ///
  /// Seed events store their date as a day offset from [today] plus a local
  /// start time, so the demo always has upcoming events whenever it is run.
  factory Event.fromSeedJson(
    Map<String, Object?> json, {
    required DateTime today,
  }) {
    final time = (json['startTime']! as String).split(':');
    final day = DateTime(
      today.year,
      today.month,
      today.day,
    ).add(Duration(days: json['startsInDays']! as int));
    return Event(
      id: json['id']! as String,
      title: json['title']! as String,
      category: EventCategory.fromKey(json['category']! as String),
      summary: json['summary']! as String,
      description: json['description']! as String,
      hostName: json['hostName']! as String,
      hostBio: json['hostBio']! as String,
      venueName: json['venueName']! as String,
      address: json['address']! as String,
      city: json['city']! as String,
      latitude: (json['latitude']! as num).toDouble(),
      longitude: (json['longitude']! as num).toDouble(),
      startsAt: DateTime(
        day.year,
        day.month,
        day.day,
        int.parse(time[0]),
        int.parse(time[1]),
      ),
      duration: Duration(minutes: json['durationMinutes']! as int),
      pricePence: json['pricePence']! as int,
      capacity: json['capacity']! as int,
      spotsTaken: json['spotsTaken']! as int,
      featured: json['featured'] as bool? ?? false,
    );
  }

  final String id;
  final String title;
  final EventCategory category;

  /// One line teaser shown on cards.
  final String summary;
  final String description;
  final String hostName;
  final String hostBio;
  final String venueName;
  final String address;
  final String city;
  final double latitude;
  final double longitude;
  final DateTime startsAt;
  final Duration duration;

  /// Price per ticket in pence. Zero means the event is free.
  final int pricePence;
  final int capacity;
  final int spotsTaken;
  final bool featured;

  DateTime get endsAt => startsAt.add(duration);
  int get spotsLeft => math.max(0, capacity - spotsTaken);
  bool get isSoldOut => spotsLeft == 0;
  bool get isFree => pricePence == 0;

  /// Share of the capacity already booked, from 0 to 1.
  double get fillRatio => capacity == 0 ? 1 : spotsTaken / capacity;

  bool hasEndedAt(DateTime now) => !endsAt.isAfter(now);

  Event copyWith({int? spotsTaken}) => Event(
    id: id,
    title: title,
    category: category,
    summary: summary,
    description: description,
    hostName: hostName,
    hostBio: hostBio,
    venueName: venueName,
    address: address,
    city: city,
    latitude: latitude,
    longitude: longitude,
    startsAt: startsAt,
    duration: duration,
    pricePence: pricePence,
    capacity: capacity,
    spotsTaken: spotsTaken ?? this.spotsTaken,
    featured: featured,
  );

  @override
  bool operator ==(Object other) =>
      other is Event &&
      other.id == id &&
      other.title == title &&
      other.category == category &&
      other.summary == summary &&
      other.description == description &&
      other.hostName == hostName &&
      other.hostBio == hostBio &&
      other.venueName == venueName &&
      other.address == address &&
      other.city == city &&
      other.latitude == latitude &&
      other.longitude == longitude &&
      other.startsAt == startsAt &&
      other.duration == duration &&
      other.pricePence == pricePence &&
      other.capacity == capacity &&
      other.spotsTaken == spotsTaken &&
      other.featured == featured;

  @override
  int get hashCode => Object.hashAll([
    id,
    title,
    category,
    summary,
    description,
    hostName,
    hostBio,
    venueName,
    address,
    city,
    latitude,
    longitude,
    startsAt,
    duration,
    pricePence,
    capacity,
    spotsTaken,
    featured,
  ]);

  @override
  String toString() => 'Event($id, $title, $startsAt)';
}
