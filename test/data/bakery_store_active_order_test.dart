import 'package:flutter_test/flutter_test.dart';
import 'package:korochka/data/bakery_store.dart';
import 'package:korochka/models/order.dart';

void main() {
  late BakeryStore store;

  setUp(() {
    store = BakeryStore(now: DateTime(2026, 11, 16, 10, 0));
  });

  test('activeOrder: newest unfinished order', () {
    store.registerAccount(name: 'Лики', phone: '89001234567', password: '1234');
    expect(store.activeOrder, isNull);
    store.addCartItem(store.findProduct(5)!);
    final first = (store.placeOrder(
      pickupTime: DateTime(2026, 11, 16, 14, 30),
      paymentMethod: PaymentMethod.card,
    ) as OrderPlaced).order;
    store.addCartItem(store.findProduct(12)!);
    final second = (store.placeOrder(
      pickupTime: DateTime(2026, 11, 16, 15, 0),
      paymentMethod: PaymentMethod.cash,
    ) as OrderPlaced).order;
    expect(store.activeOrder!.number, second.number);

    store.advanceOrderStatus(second.number);
    store.advanceOrderStatus(second.number);
    store.advanceOrderStatus(second.number);
    expect(store.findOrder(second.number)!.status, OrderStatus.completed);
    expect(store.activeOrder!.number, first.number);

    store.cancelOrder(first.number);
    expect(store.activeOrder, isNull);
  });

  test('activeOrder: belongs to the current customer', () {
    store.registerAccount(name: 'Лики', phone: '89001234567', password: '1234');
    store.addCartItem(store.findProduct(5)!);
    store.placeOrder(
      pickupTime: DateTime(2026, 11, 16, 14, 30),
      paymentMethod: PaymentMethod.card,
    );
    expect(store.activeOrder, isNotNull);

    store.logoutAccount();
    expect(store.activeOrder, isNull);
    store.registerAccount(name: 'Анна', phone: '89007654321', password: '1234');
    expect(store.activeOrder, isNull);
  });

  test('activeOrder: null for staff', () {
    store.loginAccount(phone: '+79990000000', password: 'admin');
    expect(store.listStaffOrders(StaffOrdersFilter.active), isNotEmpty);
    expect(store.activeOrder, isNull);
  });
}
