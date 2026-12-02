import 'dart:math' as math;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../core/providers/clock_provider.dart';
import '../../events/data/events_repository.dart';
import '../../events/domain/event.dart';
import '../domain/booking.dart';
import 'booking_firestore_mapper.dart';
import 'bookings_repository.dart';

/// Stores the signed in member's bookings in the `bookings` collection.
///
/// A booking and the event's place count are written in one transaction.
/// The security rules accept the place count change only when it matches a
/// booking created by the same user in the same write (see firestore.rules).
class FirestoreBookingsRepository implements BookingsRepository {
  FirestoreBookingsRepository({
    required FirebaseFirestore firestore,
    required FirebaseAuth auth,
    Clock clock = DateTime.now,
  }) : _firestore = firestore,
       _auth = auth,
       _clock = clock;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;
  final Clock _clock;

  CollectionReference<Map<String, Object?>> get _bookings =>
      _firestore.collection('bookings');

  String get _uid {
    final user = _auth.currentUser;
    if (user == null) throw StateError('A signed in user is required');
    return user.uid;
  }

  @override
  Stream<List<Booking>> watchBookings() {
    final user = _auth.currentUser;
    if (user == null) return Stream.value(const []);
    // Sorted on the device, which avoids needing a composite index.
    return _bookings
        .where('userId', isEqualTo: user.uid)
        .snapshots()
        .map(
          (snapshot) => [
            for (final doc in snapshot.docs)
              BookingFirestoreMapper.fromFirestore(doc.id, doc.data()),
          ]..sort((a, b) => b.createdAt.compareTo(a.createdAt)),
        );
  }

  @override
  Future<Booking> createBooking({
    required Event event,
    required int quantity,
    required String paymentReference,
  }) async {
    final uid = _uid;
    final eventRef = _firestore.collection('events').doc(event.id);
    final bookingRef = _bookings.doc();

    final total = await _firestore.runTransaction<int>((transaction) async {
      final snapshot = await transaction.get(eventRef);
      final data = snapshot.data();
      if (data == null) throw EventNotFoundException(event.id);

      final capacity = data['capacity']! as int;
      final taken = data['spotsTaken']! as int;
      final available = math.max(0, capacity - taken);
      if (available < quantity) {
        throw NotEnoughSpotsException(
          requested: quantity,
          available: available,
        );
      }

      final total = (data['pricePence']! as int) * quantity;
      transaction
        ..set(
          bookingRef,
          BookingFirestoreMapper.newBooking(
            userId: uid,
            eventId: event.id,
            tickets: quantity,
            totalPence: total,
            paymentReference: paymentReference,
          ),
        )
        ..update(eventRef, {
          'spotsTaken': taken + quantity,
          'lastBookingId': bookingRef.id,
        });
      return total;
    });

    return Booking(
      id: bookingRef.id,
      eventId: event.id,
      quantity: quantity,
      totalPence: total,
      paymentReference: paymentReference,
      createdAt: _clock(),
    );
  }
}
