import 'package:flutter/foundation.dart';

/// A member's confirmed places on an event.
@immutable
class Booking {
  const Booking({
    required this.id,
    required this.eventId,
    required this.quantity,
    required this.totalPence,
    required this.paymentReference,
    required this.createdAt,
  });

  final String id;
  final String eventId;
  final int quantity;
  final int totalPence;

  /// Reference returned by the payment provider. Test references start `test_`.
  final String paymentReference;
  final DateTime createdAt;

  @override
  bool operator ==(Object other) =>
      other is Booking &&
      other.id == id &&
      other.eventId == eventId &&
      other.quantity == quantity &&
      other.totalPence == totalPence &&
      other.paymentReference == paymentReference &&
      other.createdAt == createdAt;

  @override
  int get hashCode => Object.hash(
    id,
    eventId,
    quantity,
    totalPence,
    paymentReference,
    createdAt,
  );

  @override
  String toString() => 'Booking($id, $eventId, x$quantity)';
}
