import 'package:cloud_firestore/cloud_firestore.dart';

import '../domain/booking.dart';

/// Converts between [Booking] and its Firestore document in `bookings/{id}`.
///
/// The document also carries `userId`, the owner the security rules check.
abstract final class BookingFirestoreMapper {
  static Booking fromFirestore(String id, Map<String, Object?> data) {
    // A just written booking has no server time yet; fall back to now.
    final createdAt = data['createdAt'] as Timestamp?;
    return Booking(
      id: id,
      eventId: data['eventId']! as String,
      quantity: data['tickets']! as int,
      totalPence: data['totalPence']! as int,
      paymentReference: data['paymentReference']! as String,
      createdAt: createdAt?.toDate() ?? DateTime.now(),
    );
  }

  /// The fields written when a booking is created. `createdAt` is set by the
  /// server so it can be trusted by the security rules.
  static Map<String, Object?> newBooking({
    required String userId,
    required String eventId,
    required int tickets,
    required int totalPence,
    required String paymentReference,
  }) => {
    'userId': userId,
    'eventId': eventId,
    'tickets': tickets,
    'totalPence': totalPence,
    'paymentReference': paymentReference,
    'createdAt': FieldValue.serverTimestamp(),
  };
}
