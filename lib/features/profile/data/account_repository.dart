import 'dart:async';

import '../domain/account.dart';

/// Manages the member's account.
abstract interface class AccountRepository {
  /// The current account. Emits again when it changes.
  Stream<Account> watchAccount();

  /// Turns the guest account into an email account, keeping the same user
  /// and therefore the same bookings.
  ///
  /// Throws [AccountException] with a message for the member.
  Future<void> createAccount({required String email, required String password});
}

/// Used with the in memory backend: accounts live only for the session.
class InMemoryAccountRepository implements AccountRepository {
  InMemoryAccountRepository({Account initial = const Account.guest()})
    : _account = initial;

  Account _account;
  final _changes = StreamController<Account>.broadcast();

  @override
  Stream<Account> watchAccount() {
    StreamSubscription<Account>? subscription;
    late final StreamController<Account> controller;
    controller = StreamController<Account>(
      onListen: () {
        controller.add(_account);
        subscription = _changes.stream.listen(controller.add);
      },
      onCancel: () => subscription?.cancel(),
    );
    return controller.stream;
  }

  @override
  Future<void> createAccount({
    required String email,
    required String password,
  }) async {
    if (!_account.isGuest) {
      throw const AccountException('You already have an account.');
    }
    _account = Account.registered(email.trim());
    _changes.add(_account);
  }

  Future<void> dispose() => _changes.close();
}
