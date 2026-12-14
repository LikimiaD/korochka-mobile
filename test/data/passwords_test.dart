import 'package:flutter_test/flutter_test.dart';
import 'package:korochka/data/passwords.dart';

void main() {
  test('hashPassword: same password and salt give the same hash', () {
    expect(hashPassword('anna', 'salt'), hashPassword('anna', 'salt'));
  });

  test('hashPassword: other salt gives other hash', () {
    expect(hashPassword('anna', 'salt'), isNot(hashPassword('anna', 'pepper')));
  });

  test('hashPassword: other password gives other hash', () {
    expect(hashPassword('anna', 'salt'), isNot(hashPassword('oleg', 'salt')));
  });

  test('hashPassword: hex string of sha-256', () {
    final hash = hashPassword('anna', 'salt');
    expect(hash.length, 64);
    expect(hash, isNot(contains('anna')));
  });

  test('createPasswordSalt: new salt every time', () {
    expect(createPasswordSalt(), isNot(createPasswordSalt()));
  });
}
