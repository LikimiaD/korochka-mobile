import 'package:flutter_test/flutter_test.dart';
import 'package:korochka/data/bakery_store.dart';
import 'package:korochka/screens/stock_screen.dart';
import 'package:korochka/theme.dart';
import 'package:korochka/widgets/product_image.dart';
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
    expect(
      find.descendant(
        of: find.byKey(const Key('stock_switch_1')),
        matching: find.text('Багет французский'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('stock_switch_1')),
        matching: find.text('95 ₽'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('stock_switch_3')),
        matching: find.text('Чиабатта'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('stock_switch_3')),
        matching: find.text('130 ₽'),
      ),
      findsOneWidget,
    );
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
    await tester.drag(find.byType(ListView), const Offset(0, -1500));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('StockScreen: photo in every row', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(body: StockScreen(store: store)),
      ),
    );
    final rows = find.byType(SwitchListTile).evaluate().length;
    expect(rows, greaterThan(0));
    expect(find.byType(ProductImage), findsNWidgets(rows));
    expect(tester.getSize(find.byType(ProductImage).first), const Size(40, 40));
    expect(
      find.ancestor(
        of: find.byKey(const Key('stock_switch_1')),
        matching: find.byType(Card),
      ),
      findsOneWidget,
    );
  });
}
