import 'package:korochka/models/account.dart';

List<Account> seedAccounts() {
  return [
    Account(
      name: 'Администратор',
      phone: '+79990000000',
      password: 'admin',
      isStaff: true,
    ),
    Account(name: 'Анна', phone: '+79001112233', password: 'anna'),
    Account(name: 'Олег', phone: '+79004445566', password: 'oleg'),
  ];
}
