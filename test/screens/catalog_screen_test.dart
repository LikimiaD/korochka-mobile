import 'package:flutter_test/flutter_test.dart';
import 'package:korochka/data/bakery_store.dart';
import 'package:korochka/screens/catalog_screen.dart';
import 'package:korochka/screens/product_screen.dart';
import 'package:korochka/theme.dart';
import 'package:korochka/widgets/product_plate.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late BakeryStore store;

  setUp(() {
    store = BakeryStore(now: DateTime(2026, 11, 16, 10, 0));
  });

  testWidgets('CatalogScreen: shows products and filters by category', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(body: CatalogScreen(store: store)),
      ),
    );
    expect(find.text('Багет французский'), findsOneWidget);
    expect(find.text('95 ₽'), findsOneWidget);
    await tester.tap(find.text('Напитки'));
    await tester.pumpAndSettle();
    expect(find.text('Капучино'), findsOneWidget);
    expect(find.text('Багет французский'), findsNothing);
  });

  testWidgets('CatalogScreen: plus button adds the product to the cart', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(body: CatalogScreen(store: store)),
      ),
    );
    await tester.ensureVisible(find.byKey(const Key('add_1')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('add_1')));
    await tester.pumpAndSettle();
    expect(store.getCartQuantity(1), 1);
  });

  testWidgets('CatalogScreen: plus button says when the limit is reached', (
    tester,
  ) async {
    store.addCartItem(store.findProduct(1)!, quantity: 20);
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(body: CatalogScreen(store: store)),
      ),
    );
    await tester.ensureVisible(find.byKey(const Key('add_1')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('add_1')));
    await tester.pump();
    expect(store.getCartQuantity(1), 20);
    expect(find.text('В корзине уже максимум — 20 шт.'), findsOneWidget);
  });

  testWidgets('CatalogScreen: product out of stock has no plus button', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(body: CatalogScreen(store: store)),
      ),
    );
    expect(find.text('Чиабатта'), findsOneWidget);
    expect(find.text('Нет в наличии'), findsOneWidget);
    expect(find.byKey(const Key('add_3')), findsNothing);
  });

  testWidgets('CatalogScreen: open until closing', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(body: CatalogScreen(store: store)),
      ),
    );
    expect(find.text('Корочка'), findsOneWidget);
    expect(find.text('Открыто до 20:00'), findsOneWidget);
  });

  testWidgets('CatalogScreen: closed in the evening', (tester) async {
    final evening = BakeryStore(now: DateTime(2026, 11, 16, 21, 0));
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(body: CatalogScreen(store: evening)),
      ),
    );
    expect(find.text('Откроемся в 8:00'), findsOneWidget);
    expect(find.text('Открыто до 20:00'), findsNothing);
    expect(find.text('11:00:00'), findsOneWidget);
  });

  testWidgets('CatalogScreen: products in a grid', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(body: CatalogScreen(store: store)),
      ),
    );
    expect(find.byType(GridView), findsOneWidget);
    expect(find.byKey(const Key('oven_card')), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(GridView),
        matching: find.byType(ProductPlate),
      ),
      findsNWidgets(14),
    );
  });

  testWidgets('CatalogScreen: oven button opens the product', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(body: CatalogScreen(store: store)),
      ),
    );
    await tester.tap(find.byKey(const Key('oven_open')));
    await tester.pumpAndSettle();
    expect(find.byType(ProductScreen), findsOneWidget);
    expect(find.text('В корзину · 120 ₽'), findsOneWidget);
  });

  testWidgets('CatalogScreen: no overflow at width 320', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final evening = BakeryStore(now: DateTime(2026, 11, 16, 21, 0));
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(body: CatalogScreen(store: evening)),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.drag(find.byType(ListView), const Offset(0, -1500));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('CatalogScreen: rating pill on products with reviews', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(body: CatalogScreen(store: store)),
      ),
    );
    await tester.tap(find.text('Хлеб'));
    await tester.pumpAndSettle();
    final baguette = tester.widget<ProductPlate>(
      find.byKey(const Key('product_1')),
    );
    final ciabatta = tester.widget<ProductPlate>(
      find.byKey(const Key('product_3')),
    );
    expect(baguette.rating, closeTo(4.67, 0.01));
    expect(ciabatta.rating, isNull);
  });
}
