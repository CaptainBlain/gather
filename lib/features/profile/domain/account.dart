import 'package:flutter/foundation.dart';

/// The signed in member's account.
///
/// Members start as anonymous guests so they can book straight away, and can
/// later turn the guest account into an email account without losing their
/// bookings.
@immutable
class Account {
  const Account.guest() : email = null;
  const Account.registered(String this.email);

  /// Set once the member has created an account.
  final String? email;

  bool get isGuest => email == null;

  @override
  bool operator ==(Object other) => other is Account && other.email == email;

  @override
  int get hashCode => email.hashCode;
}

/// A reason creating an account failed, with copy fit to show the member.
class AccountException implements Exception {
  const AccountException(this.message);

  final String message;

  @override
  String toString() => 'AccountException: $message';
}
