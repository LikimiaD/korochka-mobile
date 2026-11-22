import 'package:flutter_test/flutter_test.dart';
import 'package:korochka/data/bakery_store.dart';
import 'package:korochka/models/order.dart';
import 'package:korochka/screens/order_details_screen.dart';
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
    store.placeOrder(
      pickupTime: DateTime(2026, 11, 16, 14, 30),
      paymentMethod: PaymentMethod.card,
      comment: 'Без пакета',
    );
  });

  testWidgets('OrderDetailsScreen: customer cancels a new order', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: OrderDetailsScreen(
          store: store,
          orderNumber: 106,
          byStaff: false,
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('cancel_order')));
    await tester.pumpAndSettle();
    expect(find.text('Отменить заказ №106?'), findsOneWidget);
    await tester.tap(find.text('Да, отменить'));
    await tester.pumpAndSettle();
    expect(store.findOrder(106)!.status, OrderStatus.cancelled);
    expect(find.text('Отменён'), findsOneWidget);
    expect(find.byKey(const Key('cancel_order')), findsNothing);
  });

  testWidgets('OrderDetailsScreen: declining the dialog keeps the order', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: OrderDetailsScreen(
          store: store,
          orderNumber: 106,
          byStaff: false,
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('cancel_order')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Нет'));
    await tester.pumpAndSettle();
    expect(store.findOrder(106)!.status, OrderStatus.created);
  });

  testWidgets('OrderDetailsScreen: customer cannot cancel a started order', (
    tester,
  ) async {
    store.advanceOrderStatus(106);
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: OrderDetailsScreen(
          store: store,
          orderNumber: 106,
          byStaff: false,
        ),
      ),
    );
    expect(find.text('Готовится'), findsOneWidget);
    expect(find.byKey(const Key('cancel_order')), findsNothing);
  });

  testWidgets('OrderDetailsScreen: staff sees the customer, not the note', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: OrderDetailsScreen(store: store, orderNumber: 106, byStaff: true),
      ),
    );
    expect(find.text('Покупатель: Лики, +79001234567'), findsOneWidget);
    expect(
      find.text('Получили ваш заказ, скоро возьмём в работу'),
      findsNothing,
    );
  });

  testWidgets('OrderDetailsScreen: no overflow at width 320', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: OrderDetailsScreen(store: store, orderNumber: 106, byStaff: true),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('OrderDetailsScreen: staff advances the order to completed', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: OrderDetailsScreen(store: store, orderNumber: 105, byStaff: true),
      ),
    );
    expect(find.text('Взять в работу'), findsOneWidget);
    await tester.tap(find.byKey(const Key('advance_status')));
    await tester.pumpAndSettle();
    expect(find.text('Готовится'), findsOneWidget);
    await tester.tap(find.byKey(const Key('advance_status')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('advance_status')));
    await tester.pumpAndSettle();
    expect(store.findOrder(105)!.status, OrderStatus.completed);
    expect(find.byKey(const Key('advance_status')), findsNothing);
    expect(find.byKey(const Key('cancel_order')), findsNothing);
  });

  testWidgets('OrderDetailsScreen: staff cancels a ready order', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: OrderDetailsScreen(store: store, orderNumber: 104, byStaff: true),
      ),
    );
    await tester.tap(find.byKey(const Key('cancel_order')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Да, отменить'));
    await tester.pumpAndSettle();
    expect(store.findOrder(104)!.status, OrderStatus.cancelled);
  });

  testWidgets('OrderDetailsScreen: customer has no next step button', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: OrderDetailsScreen(
          store: store,
          orderNumber: 106,
          byStaff: false,
        ),
      ),
    );
    expect(find.byKey(const Key('advance_status')), findsNothing);
  });

  testWidgets('OrderDetailsScreen: customer repeats the order', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: OrderDetailsScreen(
          store: store,
          orderNumber: 106,
          byStaff: false,
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('repeat_order')));
    await tester.pumpAndSettle();
    expect(store.cartCount, 3);
    expect(find.text('Заказ добавлен в корзину'), findsOneWidget);
  });

  testWidgets('OrderDetailsScreen: partial repeat is reported', (tester) async {
    store.setProductAvailability(5, false);
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: OrderDetailsScreen(
          store: store,
          orderNumber: 106,
          byStaff: false,
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('repeat_order')));
    await tester.pumpAndSettle();
    expect(
      find.text('Добавлено частично: некоторых товаров нет в наличии'),
      findsOneWidget,
    );
  });

  testWidgets('OrderDetailsScreen: nothing available keeps the cart empty', (
    tester,
  ) async {
    store.setProductAvailability(5, false);
    store.setProductAvailability(12, false);
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: OrderDetailsScreen(
          store: store,
          orderNumber: 106,
          byStaff: false,
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('repeat_order')));
    await tester.pumpAndSettle();
    expect(store.cart, isEmpty);
    expect(find.text('Этих товаров сейчас нет в наличии'), findsOneWidget);
  });

  testWidgets('OrderDetailsScreen: staff has no repeat button', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: OrderDetailsScreen(store: store, orderNumber: 106, byStaff: true),
      ),
    );
    expect(find.byKey(const Key('repeat_order')), findsNothing);
  });

  testWidgets('OrderDetailsScreen: repeat stays after the order is cancelled', (
    tester,
  ) async {
    store.cancelOrder(106, byStaff: false);
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: OrderDetailsScreen(
          store: store,
          orderNumber: 106,
          byStaff: false,
        ),
      ),
    );
    expect(find.byKey(const Key('repeat_order')), findsOneWidget);
    expect(find.byKey(const Key('cancel_order')), findsNothing);
  });
}
