import 'package:flutter_test/flutter_test.dart';
import 'package:korochka/data/passwords.dart';
import 'package:korochka/data/seed_accounts.dart';

void main() {
  test('seedAccounts: administrator', () {
    final accounts = seedAccounts();
    expect(accounts.length, 3);
    expect(accounts[0].name, 'Администратор');
    expect(accounts[0].phone, '+79990000000');
    expect(
      hashPassword('admin', accounts[0].passwordSalt),
      accounts[0].passwordHash,
    );
    expect(accounts[0].isStaff, isTrue);
  });

  test('seedAccounts: two customers', () {
    final accounts = seedAccounts();
    expect(accounts[1].name, 'Анна');
    expect(accounts[1].phone, '+79001112233');
    expect(
      hashPassword('anna', accounts[1].passwordSalt),
      accounts[1].passwordHash,
    );
    expect(accounts[1].isStaff, isFalse);
    expect(accounts[2].name, 'Олег');
    expect(accounts[2].phone, '+79004445566');
    expect(
      hashPassword('oleg', accounts[2].passwordSalt),
      accounts[2].passwordHash,
    );
    expect(accounts[2].isStaff, isFalse);
  });

  test('seedAccounts: passwords are not stored as plain text', () {
    final accounts = seedAccounts();
    expect(accounts[0].passwordHash, isNot('admin'));
    expect(accounts[1].passwordHash, isNot('anna'));
    expect(accounts[2].passwordHash, isNot('oleg'));
  });
}
