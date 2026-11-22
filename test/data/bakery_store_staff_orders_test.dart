import 'package:flutter_test/flutter_test.dart';
import 'package:korochka/data/bakery_store.dart';
import 'package:korochka/models/order.dart';

void main() {
  late BakeryStore store;

  setUp(() {
    store = BakeryStore(now: DateTime(2026, 11, 16, 10, 0));
  });

  test('listStaffOrders: active', () {
    final orders = store.listStaffOrders(StaffOrdersFilter.active);
    expect(orders.length, 2);
    expect(orders[0].number, 104);
    expect(orders[1].number, 105);
  });

  test('listStaffOrders: done', () {
    final orders = store.listStaffOrders(StaffOrdersFilter.done);
    expect(orders.length, 3);
    expect(orders[0].number, 101);
    expect(orders[1].number, 102);
    expect(orders[2].number, 103);
  });

  test('listStaffOrders: all', () {
    final orders = store.listStaffOrders(StaffOrdersFilter.all);
    expect(orders.length, 5);
    expect(orders[0].number, 101);
    expect(orders[1].number, 102);
    expect(orders[2].number, 103);
    expect(orders[3].number, 104);
    expect(orders[4].number, 105);
  });

  test('listStaffOrders: sorted by pickup time, not by number', () {
    store.registerAccount(
      name: 'Лики',
      phone: '89001234567',
      password: '1234',
    );
    store.addCartItem(store.findProduct(5)!);
    store.placeOrder(
      pickupTime: DateTime(2026, 11, 16, 11, 30),
      paymentMethod: PaymentMethod.card,
    );
    final orders = store.listStaffOrders(StaffOrdersFilter.active);
    expect(orders.length, 3);
    expect(orders[0].number, 106);
    expect(orders[1].number, 104);
    expect(orders[2].number, 105);
  });

  test('StaffOrdersFilter: titles', () {
    expect(StaffOrdersFilter.active.title, 'Активные');
    expect(StaffOrdersFilter.done.title, 'Завершённые');
    expect(StaffOrdersFilter.all.title, 'Все');
  });
}
