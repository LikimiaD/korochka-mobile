import 'package:flutter_test/flutter_test.dart';
import 'package:korochka/data/seed_accounts.dart';

void main() {
  test('seedAccounts: administrator', () {
    final accounts = seedAccounts();
    expect(accounts.length, 3);
    expect(accounts[0].name, 'Администратор');
    expect(accounts[0].phone, '+79990000000');
    expect(accounts[0].password, 'admin');
    expect(accounts[0].isStaff, isTrue);
  });

  test('seedAccounts: two customers', () {
    final accounts = seedAccounts();
    expect(accounts[1].name, 'Анна');
    expect(accounts[1].phone, '+79001112233');
    expect(accounts[1].password, 'anna');
    expect(accounts[1].isStaff, isFalse);
    expect(accounts[2].name, 'Олег');
    expect(accounts[2].phone, '+79004445566');
    expect(accounts[2].password, 'oleg');
    expect(accounts[2].isStaff, isFalse);
  });
}
