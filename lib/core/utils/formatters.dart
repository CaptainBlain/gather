import 'package:intl/intl.dart';

/// Formats a price held in pence, for example `Free`, `£12` or `£12.50`.
String formatPrice(int pence) {
  if (pence == 0) return 'Free';
  final pounds = pence ~/ 100;
  final remainder = pence % 100;
  return remainder == 0
      ? '£$pounds'
      : '£$pounds.${remainder.toString().padLeft(2, '0')}';
}

/// `Sat 14 Dec`
String formatDay(DateTime date) => DateFormat('EEE d MMM').format(date);

/// `Saturday 14 December`
String formatLongDay(DateTime date) => DateFormat('EEEE d MMMM').format(date);

/// `19:30`
String formatTime(DateTime date) => DateFormat('HH:mm').format(date);

/// `Sat 14 Dec, 19:30`
String formatDayAndTime(DateTime date) =>
    '${formatDay(date)}, ${formatTime(date)}';

/// `19:30 to 22:00`
String formatTimeRange(DateTime start, DateTime end) =>
    '${formatTime(start)} to ${formatTime(end)}';

/// `Sold out`, `1 spot left` or `12 spots left`
String formatSpotsLeft(int spots) => switch (spots) {
  0 => 'Sold out',
  1 => '1 spot left',
  _ => '$spots spots left',
};

/// `1 ticket` or `3 tickets`
String formatTickets(int count) => count == 1 ? '1 ticket' : '$count tickets';
