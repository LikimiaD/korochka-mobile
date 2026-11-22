import 'package:flutter_test/flutter_test.dart';
import 'package:korochka/data/bakery_store.dart';
import 'package:korochka/models/order.dart';

void main() {
  late BakeryStore store;

  setUp(() {
    store = BakeryStore(now: DateTime(2026, 11, 16, 10, 0));
    store.registerAccount(
      name: 'Лики',
      phone: '89001234567',
      password: '1234',
    );
    store.addCartItem(store.findProduct(5)!, quantity: 2);
    store.addCartItem(store.findProduct(12)!);
    store.placeOrder(
      pickupTime: DateTime(2026, 11, 16, 14, 30),
      paymentMethod: PaymentMethod.card,
      comment: 'Без пакета',
    );
  });

  test('repeatOrder', () {
    expect(store.cart, isEmpty);
    expect(store.repeatOrder(106), 2);
    expect(store.getCartQuantity(5), 2);
    expect(store.getCartQuantity(12), 1);
    expect(store.cartTotal, 420);
  });

  test('repeatOrder: unavailable products are skipped', () {
    store.setProductAvailability(5, false);
    expect(store.repeatOrder(106), 1);
    expect(store.getCartQuantity(5), 0);
    expect(store.getCartQuantity(12), 1);
  });

  test('repeatOrder: quantity adds to the cart and stops at 20', () {
    store.addCartItem(store.findProduct(5)!, quantity: 19);
    store.repeatOrder(106);
    expect(store.getCartQuantity(5), 20);
  });

  test('repeatOrder: unknown order adds nothing', () {
    expect(store.repeatOrder(999), 0);
    expect(store.cart, isEmpty);
  });
}
