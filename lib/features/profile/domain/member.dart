import 'package:flutter/foundation.dart';

/// The signed in member. Hard coded until authentication is added.
@immutable
class Member {
  const Member({
    required this.name,
    required this.homeCity,
    required this.memberSince,
  });

  final String name;
  final String homeCity;
  final DateTime memberSince;

  String get initials => name
      .split(' ')
      .where((part) => part.isNotEmpty)
      .take(2)
      .map((part) => part[0].toUpperCase())
      .join();
}
