import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:korochka/data/bakery_store.dart';
import 'package:korochka/screens/staff_orders_screen.dart';
import 'package:korochka/theme.dart';
import 'package:material_ui/material_ui.dart';

class EmptyAssetBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) {
    return Future.error('Asset $key is missing');
  }
}

void main() {
  late BakeryStore store;

  setUp(() {
    store = BakeryStore(now: DateTime(2026, 11, 16, 10, 0));
  });

  testWidgets('StaffOrdersScreen: active orders by default', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(body: StaffOrdersScreen(store: store)),
      ),
    );
    expect(find.text('Заказ №104 · Олег'), findsOneWidget);
    expect(find.text('Заказ №105 · Елена'), findsOneWidget);
    expect(find.byKey(const Key('order_101')), findsNothing);
  });

  testWidgets('StaffOrdersScreen: done filter shows completed orders', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(body: StaffOrdersScreen(store: store)),
      ),
    );
    await tester.tap(find.text('Завершённые'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('order_101')), findsOneWidget);
    expect(find.byKey(const Key('order_105')), findsNothing);
  });

  testWidgets('StaffOrdersScreen: placeholder when the filter is empty', (
    tester,
  ) async {
    store.loginAccount(phone: '+79990000000', password: 'admin');
    store.cancelOrder(104);
    store.cancelOrder(105);
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(body: StaffOrdersScreen(store: store)),
      ),
    );
    expect(find.text('Заказов нет'), findsOneWidget);
  });

  testWidgets('StaffOrdersScreen: opens order details for staff', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(body: StaffOrdersScreen(store: store)),
      ),
    );
    await tester.tap(find.byKey(const Key('order_105')));
    await tester.pumpAndSettle();
    expect(find.text('Покупатель: Елена, +79005556677'), findsOneWidget);
    expect(
      find.text('Получили ваш заказ, скоро возьмём в работу'),
      findsNothing,
    );
    expect(find.text('Взять в работу'), findsOneWidget);
  });

  testWidgets('StaffOrdersScreen: no overflow at width 320', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(body: StaffOrdersScreen(store: store)),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('Завершённые'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('StaffOrdersScreen: receipt icon when the list is empty', (
    tester,
  ) async {
    store.loginAccount(phone: '+79990000000', password: 'admin');
    store.cancelOrder(104);
    store.cancelOrder(105);
    await tester.pumpWidget(
      DefaultAssetBundle(
        bundle: EmptyAssetBundle(),
        child: MaterialApp(
          theme: buildAppTheme(),
          home: Scaffold(body: StaffOrdersScreen(store: store)),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byIcon(Icons.receipt_long_outlined), findsOneWidget);
    expect(find.text('Заказов нет'), findsOneWidget);
  });

  testWidgets('StaffOrdersScreen: empty list at width 320', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    store.loginAccount(phone: '+79990000000', password: 'admin');
    store.cancelOrder(104);
    store.cancelOrder(105);
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(body: StaffOrdersScreen(store: store)),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Заказов нет'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
