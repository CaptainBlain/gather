import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Combines two async values. Errors win over loading, and loading wins over
/// data, so the result only has data once both inputs do.
AsyncValue<R> combineAsync<A, B, R>(
  AsyncValue<A> first,
  AsyncValue<B> second,
  R Function(A a, B b) combine,
) {
  if (first case AsyncError(:final error, :final stackTrace)) {
    return AsyncError(error, stackTrace);
  }
  if (second case AsyncError(:final error, :final stackTrace)) {
    return AsyncError(error, stackTrace);
  }
  if (first case AsyncData(:final value)) {
    final a = value;
    if (second case AsyncData(:final value)) {
      return AsyncData(combine(a, value));
    }
  }
  return const AsyncLoading();
}
