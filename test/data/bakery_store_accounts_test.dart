import 'package:flutter_test/flutter_test.dart';
import 'package:korochka/data/bakery_store.dart';

void main() {
  late BakeryStore store;

  setUp(() {
    store = BakeryStore();
  });

  test('currentAccount: nobody is logged in at first', () {
    expect(store.currentAccount, isNull);
  });

  test('registerAccount', () {
    final registered = store.registerAccount(
      name: '  Лики ',
      phone: '8 (900) 123-45-67',
      password: '1234',
    );
    expect(registered, isTrue);
    expect(store.currentAccount!.name, 'Лики');
    expect(store.currentAccount!.phone, '+79001234567');
    expect(store.currentAccount!.isStaff, isFalse);
  });

  test('registerAccount: phone is already taken', () {
    store.registerAccount(
      name: 'Лики',
      phone: '89001234567',
      password: '1234',
    );
    store.logoutAccount();
    final registered = store.registerAccount(
      name: 'Другой',
      phone: '+7 900 123 45 67',
      password: '5678',
    );
    expect(registered, isFalse);
    expect(store.currentAccount, isNull);
    expect(
      store.registerAccount(
        name: 'Вор',
        phone: '+79990000000',
        password: '1234',
      ),
      isFalse,
    );
  });

  test('registerAccount: invalid name, phone or password', () {
    expect(
      store.registerAccount(name: 'А', phone: '89001234567', password: '1234'),
      isFalse,
    );
    expect(
      store.registerAccount(name: 'Лики', phone: '123', password: '1234'),
      isFalse,
    );
    expect(
      store.registerAccount(
        name: 'Лики',
        phone: '89001234567',
        password: '12',
      ),
      isFalse,
    );
    expect(store.currentAccount, isNull);
  });

  test('loginAccount: administrator from the demo data', () {
    expect(
      store.loginAccount(phone: '+79990000000', password: 'admin'),
      isTrue,
    );
    expect(store.currentAccount!.name, 'Администратор');
    expect(store.currentAccount!.isStaff, isTrue);
  });

  test('loginAccount: phone in any format', () {
    store.registerAccount(
      name: 'Лики',
      phone: '89001234567',
      password: '1234',
    );
    store.logoutAccount();
    expect(
      store.loginAccount(phone: '+7 900 123 45 67', password: '1234'),
      isTrue,
    );
    expect(store.currentAccount!.name, 'Лики');
  });

  test('loginAccount: wrong password or phone', () {
    store.registerAccount(
      name: 'Лики',
      phone: '89001234567',
      password: '1234',
    );
    store.logoutAccount();
    expect(store.loginAccount(phone: '89001234567', password: 'нет'), isFalse);
    expect(store.loginAccount(phone: '89009999999', password: '1234'), isFalse);
    expect(store.currentAccount, isNull);
  });

  test('logoutAccount', () {
    store.registerAccount(
      name: 'Лики',
      phone: '89001234567',
      password: '1234',
    );
    store.addCartItem(store.findProduct(5)!);
    store.logoutAccount();
    expect(store.currentAccount, isNull);
    expect(store.cart, isEmpty);
  });

  test('registerAccount and logoutAccount notify listeners', () {
    var calls = 0;
    store.addListener(() => calls++);
    store.registerAccount(
      name: 'Лики',
      phone: '89001234567',
      password: '1234',
    );
    expect(calls, greaterThan(0));
    calls = 0;
    store.logoutAccount();
    expect(calls, greaterThan(0));
  });
}
