import 'package:korochka/data/passwords.dart';
import 'package:korochka/models/account.dart';

const String adminPassword = String.fromEnvironment('ADMIN_PASSWORD');
const String annaPassword = String.fromEnvironment('ANNA_PASSWORD');
const String olegPassword = String.fromEnvironment('OLEG_PASSWORD');

List<Account> seedAccounts() {
  return [
    if (adminPassword.isNotEmpty)
      _createAccount(
        name: 'Администратор',
        phone: '+79990000000',
        password: adminPassword,
        isStaff: true,
      ),
    if (annaPassword.isNotEmpty)
      _createAccount(
        name: 'Анна',
        phone: '+79001112233',
        password: annaPassword,
      ),
    if (olegPassword.isNotEmpty)
      _createAccount(
        name: 'Олег',
        phone: '+79004445566',
        password: olegPassword,
      ),
  ];
}

Account _createAccount({
  required String name,
  required String phone,
  required String password,
  bool isStaff = false,
}) {
  final salt = createPasswordSalt();
  return Account(
    name: name,
    phone: phone,
    passwordHash: hashPassword(password, salt),
    passwordSalt: salt,
    isStaff: isStaff,
  );
}
