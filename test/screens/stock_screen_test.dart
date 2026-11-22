import 'package:flutter_test/flutter_test.dart';
import 'package:korochka/data/bakery_store.dart';
import 'package:korochka/screens/stock_screen.dart';
import 'package:korochka/theme.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late BakeryStore store;

  setUp(() {
    store = BakeryStore(now: DateTime(2026, 11, 16, 10, 0));
  });

  testWidgets('StockScreen: switch removes a product from sale and back', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(body: StockScreen(store: store)),
      ),
    );
    expect(find.text('Хлеб'), findsOneWidget);
    await tester.tap(find.byKey(const Key('stock_switch_1')));
    await tester.pumpAndSettle();
    expect(store.findProduct(1)!.isAvailable, isFalse);
    await tester.tap(find.byKey(const Key('stock_switch_3')));
    await tester.pumpAndSettle();
    expect(store.findProduct(3)!.isAvailable, isTrue);
  });

  testWidgets('StockScreen: product name with price', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(body: StockScreen(store: store)),
      ),
    );
    expect(find.text('Багет французский · 95 ₽'), findsOneWidget);
    expect(find.text('Чиабатта · 130 ₽'), findsOneWidget);
  });

  testWidgets('StockScreen: no overflow at width 320', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(body: StockScreen(store: store)),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
