/// Takes payment for a booking.
///
/// Only a test implementation exists today. A Stripe implementation in test
/// mode is on the roadmap and will sit behind this same interface.
abstract interface class PaymentService {
  /// Charges [amountPence] and returns the provider's payment reference.
  Future<String> charge({
    required int amountPence,
    required String description,
  });
}

/// Simulates a successful card payment. No money moves and no network call
/// is made.
class TestPaymentService implements PaymentService {
  TestPaymentService({this.latency = const Duration(milliseconds: 900)});

  /// Artificial delay so the processing state is visible in the demo.
  final Duration latency;
  int _count = 0;

  @override
  Future<String> charge({
    required int amountPence,
    required String description,
  }) async {
    if (amountPence <= 0) {
      throw ArgumentError.value(amountPence, 'amountPence', 'must be positive');
    }
    await Future<void>.delayed(latency);
    _count++;
    return 'test_pay_${_count.toString().padLeft(4, '0')}';
  }
}
