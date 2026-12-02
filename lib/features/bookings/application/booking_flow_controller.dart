import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../events/data/events_repository.dart';
import '../../events/domain/event.dart';
import '../domain/booking.dart';
import 'bookings_providers.dart';

enum BookingStep { tickets, review, confirmed }

@immutable
class BookingFlowState {
  const BookingFlowState({
    this.step = BookingStep.tickets,
    this.quantity = 1,
    this.isSubmitting = false,
    this.errorMessage,
    this.booking,
  });

  final BookingStep step;
  final int quantity;
  final bool isSubmitting;
  final String? errorMessage;

  /// Set once the booking is confirmed.
  final Booking? booking;

  BookingFlowState copyWith({
    BookingStep? step,
    int? quantity,
    bool? isSubmitting,
    String? errorMessage,
    bool clearError = false,
    Booking? booking,
  }) => BookingFlowState(
    step: step ?? this.step,
    quantity: quantity ?? this.quantity,
    isSubmitting: isSubmitting ?? this.isSubmitting,
    errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    booking: booking ?? this.booking,
  );
}

/// Drives the booking flow for one event: pick tickets, review and pay,
/// then confirm.
final bookingFlowProvider = NotifierProvider.autoDispose
    .family<BookingFlowController, BookingFlowState, String>(
      BookingFlowController.new,
    );

class BookingFlowController extends Notifier<BookingFlowState> {
  BookingFlowController(this.eventId);

  final String eventId;

  /// Members can book up to this many places at once.
  static const maxTicketsPerBooking = 4;

  static int maxTicketsFor(Event event) =>
      math.min(maxTicketsPerBooking, event.spotsLeft);

  @override
  BookingFlowState build() => const BookingFlowState();

  void setQuantity(int quantity, {required Event event}) {
    final max = maxTicketsFor(event);
    if (max < 1) return;
    state = state.copyWith(quantity: quantity.clamp(1, max), clearError: true);
  }

  void continueToReview() =>
      state = state.copyWith(step: BookingStep.review, clearError: true);

  void backToTickets() =>
      state = state.copyWith(step: BookingStep.tickets, clearError: true);

  /// Takes a test payment (skipped for free events) and records the booking.
  Future<void> confirm(Event event) async {
    if (state.isSubmitting || state.step != BookingStep.review) return;
    state = state.copyWith(isSubmitting: true, clearError: true);

    try {
      final total = event.pricePence * state.quantity;
      final paymentReference = total == 0
          ? 'free'
          : await ref
                .read(paymentServiceProvider)
                .charge(amountPence: total, description: event.title);
      final booking = await ref
          .read(bookingsRepositoryProvider)
          .createBooking(
            event: event,
            quantity: state.quantity,
            paymentReference: paymentReference,
          );
      if (!ref.mounted) return;
      state = state.copyWith(
        step: BookingStep.confirmed,
        isSubmitting: false,
        booking: booking,
      );
    } on NotEnoughSpotsException catch (error) {
      if (!ref.mounted) return;
      state = state.copyWith(
        isSubmitting: false,
        errorMessage: error.available == 0
            ? 'Sorry, this event has just sold out.'
            : 'Only ${error.available} places are left. Please choose fewer tickets.',
      );
    } on Exception {
      if (!ref.mounted) return;
      state = state.copyWith(
        isSubmitting: false,
        errorMessage: 'Something went wrong. Please try again.',
      );
    }
  }
}
