import 'package:korochka/models/account.dart';

const String adminPassword = String.fromEnvironment('ADMIN_PASSWORD');
const String annaPassword = String.fromEnvironment('ANNA_PASSWORD');
const String olegPassword = String.fromEnvironment('OLEG_PASSWORD');

List<Account> seedAccounts() {
  final accounts = [
    Account(
      name: 'Администратор',
      phone: '+79990000000',
      password: adminPassword,
      isStaff: true,
    ),
    Account(name: 'Анна', phone: '+79001112233', password: annaPassword),
    Account(name: 'Олег', phone: '+79004445566', password: olegPassword),
  ];
  return accounts.where((account) => account.password.isNotEmpty).toList();
}
