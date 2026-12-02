import 'package:flutter_test/flutter_test.dart';
import 'package:gather/features/profile/data/account_repository.dart';
import 'package:gather/features/profile/domain/account.dart';

void main() {
  test('a guest can create an account once', () async {
    final repository = InMemoryAccountRepository();
    addTearDown(repository.dispose);

    final emissions = repository.watchAccount().take(2).toList();
    await repository.createAccount(
      email: ' sam@example.com ',
      password: 'secret123',
    );

    expect(await emissions, [
      const Account.guest(),
      const Account.registered('sam@example.com'),
    ]);
    expect(
      () => repository.createAccount(
        email: 'b@example.com',
        password: 'secret123',
      ),
      throwsA(isA<AccountException>()),
    );
  });
}
