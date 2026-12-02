import 'package:firebase_auth/firebase_auth.dart';

import '../domain/account.dart';
import 'account_repository.dart';

/// Firebase Auth accounts. Members are signed in anonymously at start up;
/// creating an account links an email and password to that same user, so
/// the user id, and with it every booking, carries over.
class FirebaseAccountRepository implements AccountRepository {
  FirebaseAccountRepository(this._auth);

  final FirebaseAuth _auth;

  @override
  Stream<Account> watchAccount() => _auth.userChanges().map(
    (user) => user?.email == null
        ? const Account.guest()
        : Account.registered(user!.email!),
  );

  @override
  Future<void> createAccount({
    required String email,
    required String password,
  }) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw const AccountException(
        'You are offline or signed out. Please restart the app and try again.',
      );
    }
    try {
      // Linking keeps the same user id, so bookings stay with the member.
      await user.linkWithCredential(
        EmailAuthProvider.credential(email: email.trim(), password: password),
      );
    } on FirebaseAuthException catch (error) {
      throw AccountException(_messageFor(error.code));
    }
  }

  static String _messageFor(String code) => switch (code) {
    'email-already-in-use' || 'credential-already-in-use' =>
      'An account already uses that email address.',
    'invalid-email' => 'That email address does not look right.',
    'weak-password' => 'Please choose a longer password.',
    'provider-already-linked' => 'You already have an account.',
    'operation-not-allowed' => 'Email accounts are not available right now.',
    'network-request-failed' => 'Check your connection and try again.',
    _ => 'Something went wrong. Please try again.',
  };
}
