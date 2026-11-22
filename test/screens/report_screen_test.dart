import 'package:flutter_test/flutter_test.dart';
import 'package:korochka/data/bakery_store.dart';
import 'package:korochka/models/order.dart';
import 'package:korochka/screens/report_screen.dart';
import 'package:korochka/theme.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late BakeryStore store;

  setUp(() {
    store = BakeryStore(now: DateTime(2026, 11, 16, 10, 0));
  });

  testWidgets('ReportScreen: numbers for seed data', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(body: ReportScreen(store: store)),
      ),
    );
    expect(find.text('16.11.2026'), findsOneWidget);
    expect(find.text('1 235 ₽'), findsOneWidget);
    expect(find.text('412 ₽'), findsOneWidget);
    expect(find.text('Топ-5 товаров'), findsOneWidget);
    expect(find.textContaining('Круассан классический'), findsOneWidget);
  });

  testWidgets('ReportScreen: card titles and top quantity', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(body: ReportScreen(store: store)),
      ),
    );
    expect(find.text('Выручка'), findsOneWidget);
    expect(find.text('Средний чек'), findsOneWidget);
    expect(find.text('Заказов'), findsOneWidget);
    expect(find.text('Выдано'), findsOneWidget);
    expect(find.text('Отменено'), findsOneWidget);
    expect(find.text('1. Круассан классический'), findsOneWidget);
    expect(find.text('2 шт.'), findsNWidgets(2));
  });

  testWidgets('ReportScreen: updates after an order is completed', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(body: ReportScreen(store: store)),
      ),
    );
    store.advanceOrderStatus(104);
    await tester.pump();
    expect(find.text('1 675 ₽'), findsOneWidget);
    expect(find.text('419 ₽'), findsOneWidget);
  });

  testWidgets('ReportScreen: note instead of top without completed orders', (
    tester,
  ) async {
    store.findOrder(101)!.status = OrderStatus.cancelled;
    store.findOrder(102)!.status = OrderStatus.cancelled;
    store.findOrder(103)!.status = OrderStatus.cancelled;
    store.findOrder(104)!.status = OrderStatus.cancelled;
    store.findOrder(105)!.status = OrderStatus.cancelled;
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(body: ReportScreen(store: store)),
      ),
    );
    expect(find.text('Пока нет выданных заказов'), findsOneWidget);
    expect(find.text('0 ₽'), findsNWidgets(2));
  });

  testWidgets('ReportScreen: no overflow at width 320', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(body: ReportScreen(store: store)),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
