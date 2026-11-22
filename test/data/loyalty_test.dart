import 'package:flutter_test/flutter_test.dart';
import 'package:korochka/data/bakery_store.dart';
import 'package:korochka/data/loyalty.dart';
import 'package:korochka/models/order.dart';

void main() {
  late BakeryStore store;
  late List<Order> completedOrders;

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
    completedOrders = [
      for (var number = 201; number <= 212; number++)
        Order(
          number: number,
          items: const [],
          customerName: 'Лики',
          customerPhone: '+79001234567',
          pickupTime: DateTime(2026, 11, 16, 10, 0),
          paymentMethod: PaymentMethod.cash,
          createdAt: DateTime(2026, 11, 16, 10, 0),
          status: OrderStatus.completed,
        ),
    ];
  });

  test('buildLoyaltyCard: stamp appears only after the order is completed', () {
    expect(buildLoyaltyCard(store.myOrders).stamps, 0);
    store.advanceOrderStatus(106);
    store.advanceOrderStatus(106);
    expect(buildLoyaltyCard(store.myOrders).stamps, 0);
    store.advanceOrderStatus(106);
    final card = buildLoyaltyCard(store.myOrders);
    expect(card.stamps, 1);
    expect(card.giftReady, isFalse);
  });

  test('buildLoyaltyCard: cancelled order gives no stamp', () {
    store.cancelOrder(106, byStaff: false);
    expect(buildLoyaltyCard(store.myOrders).stamps, 0);
  });

  test('buildLoyaltyCard: no orders', () {
    expect(buildLoyaltyCard([]).stamps, 0);
    expect(buildLoyaltyCard([]).giftReady, isFalse);
  });

  test('buildLoyaltyCard: sixth order fills the card', () {
    expect(buildLoyaltyCard(completedOrders.sublist(0, 5)).stamps, 5);
    expect(buildLoyaltyCard(completedOrders.sublist(0, 6)).stamps, 6);
    expect(buildLoyaltyCard(completedOrders.sublist(0, 6)).giftReady, isTrue);
  });

  test('buildLoyaltyCard: seventh order starts a new card', () {
    expect(buildLoyaltyCard(completedOrders.sublist(0, 7)).stamps, 1);
    expect(buildLoyaltyCard(completedOrders.sublist(0, 7)).giftReady, isFalse);
    expect(buildLoyaltyCard(completedOrders).giftReady, isTrue);
  });

  test('buildLoyaltyMessage: no stamps', () {
    expect(
      buildLoyaltyMessage(const LoyaltyCard(stamps: 0, giftReady: false)),
      'Первый штамп — за первый полученный заказ',
    );
  });

  test('buildLoyaltyMessage: orders left until the gift', () {
    expect(
      buildLoyaltyMessage(const LoyaltyCard(stamps: 1, giftReady: false)),
      'Ещё 5 заказов — и круассан в подарок',
    );
    expect(
      buildLoyaltyMessage(const LoyaltyCard(stamps: 3, giftReady: false)),
      'Ещё 3 заказа — и круассан в подарок',
    );
    expect(
      buildLoyaltyMessage(const LoyaltyCard(stamps: 5, giftReady: false)),
      'Ещё 1 заказ — и круассан в подарок',
    );
  });

  test('buildLoyaltyMessage: full card', () {
    expect(
      buildLoyaltyMessage(const LoyaltyCard(stamps: 6, giftReady: true)),
      'Карта заполнена! Круассан в подарок — покажите этот экран на кассе',
    );
  });
}
