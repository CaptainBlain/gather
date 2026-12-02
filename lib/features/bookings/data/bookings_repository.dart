import '../../events/domain/event.dart';
import '../domain/booking.dart';

/// Stores the signed in member's bookings.
///
/// Swappable for a Firestore implementation that writes the booking and
/// decrements the event's spots in a single transaction.
abstract interface class BookingsRepository {
  /// All bookings, newest first. Emits again whenever one is added.
  Stream<List<Booking>> watchBookings();

  /// Reserves places on [event] and records the booking.
  Future<Booking> createBooking({
    required Event event,
    required int quantity,
    required String paymentReference,
  });
}
