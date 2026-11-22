import 'package:flutter_test/flutter_test.dart';
import 'package:korochka/data/bakery_store.dart';
import 'package:korochka/models/order.dart';
import 'package:korochka/screens/checkout_screen.dart';
import 'package:korochka/screens/customer_home.dart';
import 'package:korochka/theme.dart';
import 'package:material_ui/material_ui.dart';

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
  });

  testWidgets('CheckoutScreen: shows recipient and first slot', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: CheckoutScreen(store: store),
      ),
    );
    expect(find.text('Оформление заказа'), findsOneWidget);
    expect(find.text('Получатель: Лики, +79001234567'), findsOneWidget);
    expect(find.text('сегодня, 10:30'), findsWidgets);
    expect(find.text('Итого: 420 ₽'), findsOneWidget);
    expect(find.byKey(const Key('name_field')), findsNothing);
    expect(find.byKey(const Key('phone_field')), findsNothing);
  });

  testWidgets('CheckoutScreen: confirmation creates order and opens orders', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: CustomerHome(store: store),
      ),
    );
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Корзина'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('checkout_button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirm_order')));
    await tester.pumpAndSettle();
    expect(find.text('Спасибо, Лики!'), findsOneWidget);
    expect(
      find.text(
        'Заказ №106 принят. Ждём вас сегодня, 10:30. '
        'К оплате при получении: 420 ₽.',
      ),
      findsOneWidget,
    );
    expect(store.orders.length, 6);
    expect(store.cart, isEmpty);
    await tester.tap(find.text('К моим заказам'));
    await tester.pumpAndSettle();
    expect(find.text('Оформление заказа'), findsNothing);
    expect(find.widgetWithText(AppBar, 'Мои заказы'), findsOneWidget);
  });

  testWidgets('CheckoutScreen: slot, payment and comment go to the order', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: CheckoutScreen(store: store),
      ),
    );
    await tester.tap(find.byKey(const Key('slot_field')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('сегодня, 11:00 · тёплым из печи').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Наличными'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('comment_field')),
      ' Без пакета ',
    );
    await tester.tap(find.byKey(const Key('confirm_order')));
    await tester.pumpAndSettle();
    final order = store.findOrder(106)!;
    expect(order.pickupTime, DateTime(2026, 11, 16, 11, 0));
    expect(order.paymentMethod, PaymentMethod.cash);
    expect(order.comment, 'Без пакета');
  });

  testWidgets('CheckoutScreen: warm slots are marked', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: CheckoutScreen(store: store),
      ),
    );
    expect(
      find.text('Отмечены слоты, когда выпечка только из печи'),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const Key('slot_field')));
    await tester.pumpAndSettle();
    expect(find.text('сегодня, 11:00 · тёплым из печи'), findsWidgets);
    expect(find.text('сегодня, 12:00 · тёплым из печи'), findsNothing);
  });

  testWidgets('CheckoutScreen: no overflow at width 320', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: CheckoutScreen(store: store),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.tap(find.byKey(const Key('slot_field')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('сегодня, 11:00 · тёплым из печи').last);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('CheckoutScreen: no marks for a cart of drinks', (tester) async {
    store.removeCartItem(5);
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: CheckoutScreen(store: store),
      ),
    );
    expect(
      find.text('Отмечены слоты, когда выпечка только из печи'),
      findsNothing,
    );
  });
}
