import 'package:gather/features/bookings/data/payment_service.dart';

/// Records charges instead of simulating latency.
class RecordingPaymentService implements PaymentService {
  final charges = <int>[];

  @override
  Future<String> charge({
    required int amountPence,
    required String description,
  }) async {
    charges.add(amountPence);
    return 'test_pay_${charges.length}';
  }
}
