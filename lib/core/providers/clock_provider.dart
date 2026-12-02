import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Returns the current time. Overridden in tests to pin "now".
typedef Clock = DateTime Function();

final clockProvider = Provider<Clock>((ref) => DateTime.now);
