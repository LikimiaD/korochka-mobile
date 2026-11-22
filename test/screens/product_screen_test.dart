import 'package:flutter_test/flutter_test.dart';
import 'package:korochka/data/bakery_store.dart';
import 'package:korochka/screens/catalog_screen.dart';
import 'package:korochka/screens/product_screen.dart';
import 'package:korochka/theme.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late BakeryStore store;

  setUp(() {
    store = BakeryStore(now: DateTime(2026, 11, 16, 10, 0));
  });

  testWidgets('ProductScreen: количество и добавление в корзину', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(body: CatalogScreen(store: store)),
      ),
    );
    await tester.tap(find.text('Выпечка'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('product_5')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('product_5')));
    await tester.pumpAndSettle();
    expect(find.text('В корзину · 120 ₽'), findsOneWidget);
    await tester.ensureVisible(find.byKey(const Key('qty_plus')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('qty_plus')));
    await tester.tap(find.byKey(const Key('qty_plus')));
    await tester.pump();
    expect(find.text('В корзину · 360 ₽'), findsOneWidget);
    await tester.tap(find.byKey(const Key('add_to_cart')));
    await tester.pumpAndSettle();
    expect(store.getCartQuantity(5), 3);
    expect(find.text('Добавлено в корзину'), findsOneWidget);
    expect(find.text('Круассан с миндалём'), findsOneWidget);
  });

  testWidgets('ProductScreen: количество от 1 до 20', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: ProductScreen(store: store, product: store.findProduct(5)!),
      ),
    );
    await tester.ensureVisible(find.byKey(const Key('qty_plus')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('qty_minus')));
    await tester.pump();
    expect(find.text('В корзину · 120 ₽'), findsOneWidget);
    for (var tap = 0; tap < 25; tap++) {
      await tester.tap(find.byKey(const Key('qty_plus')));
    }
    await tester.pump();
    expect(find.text('В корзину · 2 400 ₽'), findsOneWidget);
  });

  testWidgets('ProductScreen: недоступный товар', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: ProductScreen(store: store, product: store.findProduct(3)!),
      ),
    );
    expect(find.text('Нет в наличии'), findsOneWidget);
    expect(find.byKey(const Key('add_to_cart')), findsNothing);
    expect(find.byKey(const Key('qty_plus')), findsNothing);
  });

  testWidgets('ProductScreen: pastry shows the next fresh batch', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: ProductScreen(store: store, product: store.findProduct(5)!),
      ),
    );
    expect(find.text('Свежая партия: сегодня, 11:00'), findsOneWidget);
  });

  testWidgets('ProductScreen: drink has no fresh batch line', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: ProductScreen(store: store, product: store.findProduct(12)!),
      ),
    );
    expect(find.textContaining('Свежая партия'), findsNothing);
  });
}
