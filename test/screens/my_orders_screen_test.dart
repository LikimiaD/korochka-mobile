import 'package:flutter_test/flutter_test.dart';
import 'package:korochka/data/bakery_store.dart';
import 'package:korochka/models/order.dart';
import 'package:korochka/screens/my_orders_screen.dart';
import 'package:korochka/theme.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late BakeryStore store;

  setUp(() {
    store = BakeryStore(now: DateTime(2026, 11, 16, 10, 0));
  });

  testWidgets('MyOrdersScreen: placeholder when there are no orders', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: MyOrdersScreen(store: store),
      ),
    );
    expect(find.widgetWithText(AppBar, 'Мои заказы'), findsOneWidget);
    expect(find.text('У вас пока нет заказов'), findsOneWidget);
  });

  testWidgets('MyOrdersScreen: shows own order and opens details', (
    tester,
  ) async {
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
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: MyOrdersScreen(store: store),
      ),
    );
    expect(find.text('Заказ №106'), findsOneWidget);
    expect(find.text('сегодня, 14:30 · 420 ₽'), findsOneWidget);
    expect(find.text('Новый'), findsOneWidget);
    expect(find.text('Заказ №105'), findsNothing);
    await tester.tap(find.byKey(const Key('order_106')));
    await tester.pumpAndSettle();
    expect(find.text('Получение: сегодня, 14:30'), findsOneWidget);
    expect(find.text('Оплата: Картой при получении'), findsOneWidget);
    expect(find.text('Комментарий: Без пакета'), findsOneWidget);
    expect(
      find.text('Получили ваш заказ, скоро возьмём в работу'),
      findsOneWidget,
    );
    expect(find.text('2 × 120 ₽'), findsOneWidget);
    expect(find.text('Итого: 420 ₽'), findsOneWidget);
    expect(find.textContaining('Покупатель:'), findsNothing);
    expect(find.byKey(const Key('advance_status')), findsNothing);
  });

  testWidgets('MyOrdersScreen: no loyalty card', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: MyOrdersScreen(store: store),
      ),
    );
    expect(find.byKey(const Key('loyalty_card')), findsNothing);
    expect(find.text('Карта гостя'), findsNothing);
  });

  testWidgets('MyOrdersScreen: no overflow at width 320', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    store.registerAccount(
      name: 'Лики',
      phone: '89001234567',
      password: '1234',
    );
    store.addCartItem(store.findProduct(11)!, quantity: 20);
    store.placeOrder(
      pickupTime: DateTime(2026, 11, 16, 14, 30),
      paymentMethod: PaymentMethod.card,
    );
    store.advanceOrderStatus(106);
    store.advanceOrderStatus(106);
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: MyOrdersScreen(store: store),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Готов к выдаче'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
