import 'package:flutter/material.dart';

/// The kinds of event a member can browse by.
///
/// Each category carries its own icon and a pair of gradient colours, used to
/// generate artwork until real event photography is wired up.
enum EventCategory {
  runClub('run_club', 'Run club', Icons.directions_run_rounded, [
    Color(0xFFF08A4B),
    Color(0xFFC8434F),
  ]),
  supperClub('supper_club', 'Supper club', Icons.restaurant_rounded, [
    Color(0xFFE9B44C),
    Color(0xFFC2571A),
  ]),
  bookClub('book_club', 'Book club', Icons.menu_book_rounded, [
    Color(0xFF6C8EAD),
    Color(0xFF2F4858),
  ]),
  climbing('climbing', 'Climbing', Icons.terrain_rounded, [
    Color(0xFF4F9D8C),
    Color(0xFF1F5F5B),
  ]),
  pottery('pottery', 'Pottery', Icons.coffee_rounded, [
    Color(0xFFD99A6C),
    Color(0xFF8C4A2F),
  ]),
  comedy('comedy', 'Comedy', Icons.mic_rounded, [
    Color(0xFF9A6FB0),
    Color(0xFF4B3069),
  ]),
  family('family', 'Family', Icons.family_restroom_rounded, [
    Color(0xFF8DBF6F),
    Color(0xFF3E7C59),
  ]);

  const EventCategory(this.key, this.label, this.icon, this.gradient);

  /// Stable identifier used in stored data.
  final String key;
  final String label;
  final IconData icon;
  final List<Color> gradient;

  static EventCategory fromKey(String key) => values.firstWhere(
    (category) => category.key == key,
    orElse: () => throw FormatException('Unknown event category: $key'),
  );
}
