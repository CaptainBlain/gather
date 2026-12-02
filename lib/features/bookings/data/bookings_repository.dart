import '../../events/domain/event.dart';
import '../domain/booking.dart';

/// Stores the signed in member's bookings.
///
/// Creating a booking also reserves the places on the event, atomically: the
/// in memory version updates both together, and the Firestore version writes
/// the booking and the event's place count in one transaction.
abstract interface class BookingsRepository {
  /// All bookings, newest first. Emits again whenever one is added.
  Stream<List<Booking>> watchBookings();

  /// Reserves places on [event] and records the booking.
  ///
  /// Throws `EventNotFoundException` or `NotEnoughSpotsException`.
  Future<Booking> createBooking({
    required Event event,
    required int quantity,
    required String paymentReference,
  });
}
