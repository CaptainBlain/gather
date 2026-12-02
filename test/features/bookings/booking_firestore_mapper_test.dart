import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gather/features/bookings/data/booking_firestore_mapper.dart';

void main() {
  test('new bookings carry the fields the security rules expect', () {
    final data = BookingFirestoreMapper.newBooking(
      userId: 'uid-1',
      eventId: 'evt-1',
      tickets: 2,
      totalPence: 2800,
      paymentReference: 'test_pay_0001',
    );

    expect(data.keys, {
      'userId',
      'eventId',
      'tickets',
      'totalPence',
      'paymentReference',
      'createdAt',
    });
    expect(data['createdAt'], isA<FieldValue>());
  });

  test('reads a stored booking', () {
    final createdAt = DateTime(2026, 6, 1, 9);
    final booking = BookingFirestoreMapper.fromFirestore('bkg-1', {
      'userId': 'uid-1',
      'eventId': 'evt-1',
      'tickets': 3,
      'totalPence': 4200,
      'paymentReference': 'test_pay_0002',
      'createdAt': Timestamp.fromDate(createdAt),
    });

    expect(booking.id, 'bkg-1');
    expect(booking.quantity, 3);
    expect(booking.totalPence, 4200);
    expect(booking.createdAt, createdAt);
  });

  test('a booking still waiting for its server time falls back to now', () {
    final booking = BookingFirestoreMapper.fromFirestore('bkg-1', {
      'eventId': 'evt-1',
      'tickets': 1,
      'totalPence': 0,
      'paymentReference': 'free',
      'createdAt': null,
    });
    expect(
      booking.createdAt.difference(DateTime.now()).inSeconds.abs(),
      lessThan(5),
    );
  });
}
