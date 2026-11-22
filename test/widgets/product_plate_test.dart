import 'package:flutter_test/flutter_test.dart';
import 'package:korochka/data/bakery_store.dart';
import 'package:korochka/theme.dart';
import 'package:korochka/widgets/product_plate.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late BakeryStore store;

  setUp(() {
    store = BakeryStore(now: DateTime(2026, 11, 16, 10, 0));
  });

  testWidgets('ProductPlate: name, weight, price and add button', (
    tester,
  ) async {
    var taps = 0;
    var adds = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(
          body: SizedBox(
            width: 173,
            height: 248,
            child: ProductPlate(
              product: store.findProduct(1)!,
              onTap: () => taps++,
              onAdd: () => adds++,
            ),
          ),
        ),
      ),
    );
    expect(find.text('Багет французский'), findsOneWidget);
    expect(find.text('250 г'), findsOneWidget);
    expect(find.text('95 ₽'), findsOneWidget);
    await tester.tap(find.byKey(const Key('add_1')));
    expect(adds, 1);
    expect(taps, 0);
    await tester.tap(find.text('250 г'));
    expect(taps, 1);
  });

  testWidgets('ProductPlate: out of stock', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(
          body: SizedBox(
            width: 173,
            height: 248,
            child: ProductPlate(
              product: store.findProduct(3)!,
              onTap: () {},
              onAdd: () {},
            ),
          ),
        ),
      ),
    );
    expect(find.text('Чиабатта'), findsOneWidget);
    expect(find.text('Нет в наличии'), findsOneWidget);
    expect(find.text('130 ₽'), findsNothing);
    expect(find.byKey(const Key('add_3')), findsNothing);
  });

  testWidgets('ProductPlate: long name takes two lines without overflow', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(
          body: SizedBox(
            width: 138,
            height: 248,
            child: ProductPlate(
              product: store.findProduct(11)!,
              onTap: () {},
              onAdd: () {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    final name = tester.widget<Text>(find.text('Чизкейк классический'));
    expect(name.maxLines, 2);
    expect(find.text('260 ₽'), findsOneWidget);
  });

  testWidgets('ProductPlate: rating pill', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(
          body: SizedBox(
            width: 138,
            height: 248,
            child: ProductPlate(
              product: store.findProduct(5)!,
              rating: store.getProductRating(5),
              onTap: () {},
              onAdd: () {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('4,7'), findsOneWidget);
    expect(find.byIcon(Icons.star), findsOneWidget);

    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(
          body: SizedBox(
            width: 138,
            height: 248,
            child: ProductPlate(
              product: store.findProduct(3)!,
              rating: store.getProductRating(3),
              onTap: () {},
              onAdd: () {},
            ),
          ),
        ),
      ),
    );
    expect(find.byIcon(Icons.star), findsNothing);
  });

  testWidgets('ProductPlate: no rating pill when out of stock', (tester) async {
    store.setProductAvailability(5, false);
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(
          body: SizedBox(
            width: 173,
            height: 248,
            child: ProductPlate(
              product: store.findProduct(5)!,
              rating: store.getProductRating(5),
              onTap: () {},
              onAdd: () {},
            ),
          ),
        ),
      ),
    );
    expect(find.text('Нет в наличии'), findsOneWidget);
    expect(find.text('4,7'), findsNothing);
    expect(find.byIcon(Icons.star), findsNothing);
  });
}
