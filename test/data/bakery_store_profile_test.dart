import 'package:flutter_test/flutter_test.dart';
import 'package:korochka/data/bakery_store.dart';
import 'package:korochka/models/account.dart';

void main() {
  late BakeryStore store;

  setUp(() {
    store = BakeryStore(now: DateTime(2026, 11, 16, 10, 0));
    store.registerAccount(
      name: 'Лики',
      phone: '89001234567',
      password: '1234',
    );
  });

  test('setAvatar', () {
    expect(store.currentAccount!.avatar, Avatar.croissant);
    var notifications = 0;
    store.addListener(() => notifications++);
    store.setAvatar(Avatar.cup);
    expect(store.currentAccount!.avatar, Avatar.cup);
    expect(notifications, 1);

    store.logoutAccount();
    store.loginAccount(phone: '89001234567', password: '1234');
    expect(store.currentAccount!.avatar, Avatar.cup);

    store.logoutAccount();
    store.registerAccount(name: 'Анна', phone: '89007654321', password: '1234');
    expect(store.currentAccount!.avatar, Avatar.croissant);
  });

  test('setAvatar: nothing without a login', () {
    store.logoutAccount();
    store.setAvatar(Avatar.cake);
    store.loginAccount(phone: '89001234567', password: '1234');
    expect(store.currentAccount!.avatar, Avatar.croissant);
  });

  test('Avatar: picture names', () {
    expect(Avatar.croissant.image, 'avatar_croissant');
    expect(Avatar.baguette.image, 'avatar_baguette');
    expect(Avatar.roll.image, 'avatar_roll');
    expect(Avatar.eclair.image, 'avatar_eclair');
    expect(Avatar.cup.image, 'avatar_cup');
    expect(Avatar.cake.image, 'avatar_cake');
  });

  test('checkPassword', () {
    expect(store.checkPassword('1234'), isTrue);
    expect(store.checkPassword('wrong'), isFalse);
    store.logoutAccount();
    expect(store.checkPassword('1234'), isFalse);
  });

  test('changePassword: wrong current password', () {
    expect(store.changePassword(current: 'wrong', next: '5678'), isFalse);
    store.logoutAccount();
    expect(store.loginAccount(phone: '89001234567', password: '1234'), isTrue);
  });

  test('changePassword: short new password', () {
    expect(store.changePassword(current: '1234', next: '123'), isFalse);
    store.logoutAccount();
    expect(store.loginAccount(phone: '89001234567', password: '1234'), isTrue);
  });

  test('changePassword: success', () {
    expect(store.changePassword(current: '1234', next: '5678'), isTrue);
    store.logoutAccount();
    expect(store.loginAccount(phone: '89001234567', password: '1234'), isFalse);
    expect(store.loginAccount(phone: '89001234567', password: '5678'), isTrue);
  });
}
