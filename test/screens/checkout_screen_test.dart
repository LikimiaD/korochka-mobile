import 'package:flutter_test/flutter_test.dart';
import 'package:korochka/data/bakery_store.dart';
import 'package:korochka/models/order.dart';
import 'package:korochka/screens/checkout_screen.dart';
import 'package:korochka/screens/customer_home.dart';
import 'package:korochka/screens/my_orders_screen.dart';
import 'package:korochka/theme.dart';
import 'package:korochka/widgets/app_illustration.dart';
import 'package:korochka/widgets/glass_panel.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late BakeryStore store;

  setUp(() {
    store = BakeryStore(now: DateTime(2026, 11, 16, 10, 0));
    store.registerAccount(name: 'Лики', phone: '89001234567', password: '1234');
    store.addCartItem(store.findProduct(5)!, quantity: 2);
    store.addCartItem(store.findProduct(12)!);
  });

  testWidgets('CheckoutScreen: shows recipient and total', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: CheckoutScreen(store: store),
      ),
    );
    expect(find.text('Оформление заказа'), findsOneWidget);
    expect(find.text('Получатель: Лики, +79001234567'), findsOneWidget);
    expect(find.text('Время самовывоза'), findsOneWidget);
    expect(find.text('Оплата при получении'), findsOneWidget);
    expect(find.text('Итого: 420 ₽'), findsOneWidget);
    expect(
      find.ancestor(
        of: find.byKey(const Key('confirm_order')),
        matching: find.byType(GlassPanel),
      ),
      findsOneWidget,
    );
    expect(find.byKey(const Key('name_field')), findsNothing);
    expect(find.byKey(const Key('phone_field')), findsNothing);
    expect(find.byKey(const Key('slot_field')), findsNothing);
  });

  testWidgets('CheckoutScreen: first slot is selected', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: CheckoutScreen(store: store),
      ),
    );
    expect(find.text('сегодня, 10:30'), findsOneWidget);
    final first = tester.widget<ChoiceChip>(find.byKey(const Key('slot_1030')));
    expect(first.selected, isTrue);
    final second = tester.widget<ChoiceChip>(
      find.byKey(const Key('slot_1100')),
    );
    expect(second.selected, isFalse);
  });

  testWidgets('CheckoutScreen: selecting a slot', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: CheckoutScreen(store: store),
      ),
    );
    await tester.tap(find.byKey(const Key('slot_1100')));
    await tester.pumpAndSettle();
    expect(find.text('сегодня, 11:00'), findsOneWidget);
    expect(find.text('сегодня, 10:30'), findsNothing);
    await tester.tap(find.byKey(const Key('confirm_order')));
    await tester.pumpAndSettle();
    expect(store.findOrder(106)!.pickupTime, DateTime(2026, 11, 16, 11, 0));
  });

  testWidgets('CheckoutScreen: to my orders', (tester) async {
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
    final picture = tester.widget<AppIllustration>(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(AppIllustration),
      ),
    );
    expect(picture.name, 'glass_croissant');
    expect(store.orders.length, 6);
    expect(store.cart, isEmpty);
    await tester.tap(find.text('К моим заказам'));
    await tester.pumpAndSettle();
    expect(find.text('Оформление заказа'), findsNothing);
    expect(find.byType(MyOrdersScreen), findsOneWidget);
    expect(find.widgetWithText(AppBar, 'Мои заказы'), findsOneWidget);
    expect(find.byKey(const Key('order_106')), findsOneWidget);

    await tester.tap(find.byTooltip('Назад'));
    await tester.pumpAndSettle();
    expect(find.byType(MyOrdersScreen), findsNothing);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Корзина пуста'), findsOneWidget);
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
    await tester.tap(find.byKey(const Key('slot_1100')));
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
    expect(
      find.descendant(
        of: find.byKey(const Key('slot_1100')),
        matching: find.text('тёплым из печи'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('slot_1030')),
        matching: find.text('тёплым из печи'),
      ),
      findsNothing,
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('slot_1200')),
        matching: find.text('тёплым из печи'),
      ),
      findsNothing,
    );
  });

  testWidgets('CheckoutScreen: tomorrow when today is over', (tester) async {
    final evening = BakeryStore(now: DateTime(2026, 11, 16, 20, 30));
    evening.registerAccount(
      name: 'Лики',
      phone: '89001234567',
      password: '1234',
    );
    evening.addCartItem(evening.findProduct(5)!);
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: CheckoutScreen(store: evening),
      ),
    );
    expect(find.text('завтра, 08:00'), findsOneWidget);
    expect(find.byKey(const Key('slot_0800')), findsOneWidget);
    expect(find.textContaining('сегодня'), findsNothing);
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
    await tester.tap(find.byKey(const Key('slot_1100')));
    await tester.pumpAndSettle();
    expect(find.text('сегодня, 11:00'), findsOneWidget);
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
    expect(find.text('тёплым из печи'), findsNothing);
  });

  testWidgets('CheckoutScreen: explains why the order was not placed', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: CheckoutScreen(store: store),
      ),
    );
    store.setProductAvailability(12, false);
    await tester.tap(find.byKey(const Key('confirm_order')));
    await tester.pumpAndSettle();
    expect(store.orders.length, 5);
    expect(find.byType(AlertDialog), findsNothing);
    expect(
      find.text('В корзине есть товары, которых нет в наличии'),
      findsOneWidget,
    );
  });

  testWidgets('CheckoutScreen: asks to sign in when nobody is signed in', (
    tester,
  ) async {
    store.logoutAccount();
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: CheckoutScreen(store: store),
      ),
    );
    expect(find.text('Войдите, чтобы оформить заказ'), findsOneWidget);
    expect(find.byKey(const Key('confirm_order')), findsNothing);
  });
}
