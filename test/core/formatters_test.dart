import 'package:flutter_test/flutter_test.dart';
import 'package:gather/core/utils/formatters.dart';

void main() {
  test('formatPrice', () {
    expect(formatPrice(0), 'Free');
    expect(formatPrice(1200), '£12');
    expect(formatPrice(1250), '£12.50');
    expect(formatPrice(405), '£4.05');
  });

  test('formatSpotsLeft', () {
    expect(formatSpotsLeft(0), 'Sold out');
    expect(formatSpotsLeft(1), '1 spot left');
    expect(formatSpotsLeft(12), '12 spots left');
  });

  test('date and time formats', () {
    final date = DateTime(2026, 12, 12, 19, 30);
    expect(formatDay(date), 'Sat 12 Dec');
    expect(formatTime(date), '19:30');
    expect(
      formatTimeRange(date, date.add(const Duration(hours: 2))),
      '19:30 to 21:30',
    );
  });
}
