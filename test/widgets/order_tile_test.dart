import 'package:flutter_test/flutter_test.dart';
import 'package:korochka/data/bakery_store.dart';
import 'package:korochka/theme.dart';
import 'package:korochka/widgets/order_tile.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late BakeryStore store;

  setUp(() {
    store = BakeryStore(now: DateTime(2026, 11, 16, 10, 0));
  });

  testWidgets('OrderTile: title, pickup, total and status', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(
          body: OrderTile(
            order: store.findOrder(105)!,
            now: store.now,
            showCustomer: false,
            onTap: () => taps++,
          ),
        ),
      ),
    );
    expect(find.text('Заказ №105'), findsOneWidget);
    expect(find.text('сегодня, 13:30 · 330 ₽'), findsOneWidget);
    expect(find.text('Новый'), findsOneWidget);
    await tester.tap(find.byKey(const Key('order_105')));
    expect(taps, 1);
  });

  testWidgets('OrderTile: title with customer name', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(
          body: OrderTile(
            order: store.findOrder(105)!,
            now: store.now,
            showCustomer: true,
            onTap: () {},
          ),
        ),
      ),
    );
    expect(find.text('Заказ №105 · Елена'), findsOneWidget);
  });

  testWidgets('OrderTile: no overflow at width 320', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(
          body: OrderTile(
            order: store.findOrder(104)!,
            now: store.now,
            showCustomer: true,
            onTap: () {},
          ),
        ),
      ),
    );
    expect(find.text('Готов к выдаче'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('OrderTile: title and pickup on one line each at width 320', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(
          body: OrderTile(
            order: store.findOrder(104)!,
            now: store.now,
            showCustomer: true,
            onTap: () {},
          ),
        ),
      ),
    );
    final title = tester.getSize(find.text('Заказ №104 · Олег'));
    final pickup = tester.getSize(find.text('сегодня, 12:00 · 440 ₽'));
    expect(title.height, lessThan(30));
    expect(pickup.height, lessThan(20));
    expect(tester.takeException(), isNull);
  });
}
