import 'package:flutter_test/flutter_test.dart';
import 'package:korochka/data/bakery_store.dart';
import 'package:korochka/models/product.dart';
import 'package:korochka/theme.dart';
import 'package:korochka/widgets/oven_card.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late BakeryStore store;

  setUp(() {
    store = BakeryStore(now: DateTime(2026, 11, 16, 10, 47, 20));
  });

  testWidgets('OvenCard: timer, product and button', (tester) async {
    Product? opened;
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(
          body: OvenCard(store: store, onOpen: (product) => opened = product),
        ),
      ),
    );
    expect(find.byKey(const Key('oven_card')), findsOneWidget);
    expect(find.text('Из печи через'), findsOneWidget);
    expect(find.text('12:40'), findsOneWidget);
    expect(find.text('Круассан классический'), findsOneWidget);
    expect(find.text('Взять тёплым'), findsOneWidget);
    await tester.tap(find.byKey(const Key('oven_open')));
    expect(opened!.id, 5);
  });

  testWidgets('OvenCard: nothing when no batch is coming', (tester) async {
    for (final product in store.listProducts(ProductCategory.bread)) {
      store.setProductAvailability(product.id, false);
    }
    for (final product in store.listProducts(ProductCategory.pastry)) {
      store.setProductAvailability(product.id, false);
    }
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(
          body: OvenCard(store: store, onOpen: (product) {}),
        ),
      ),
    );
    expect(find.byKey(const Key('oven_card')), findsNothing);
    expect(find.text('Из печи через'), findsNothing);
  });

  testWidgets('OvenCard: no errors after it is removed', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(
          body: OvenCard(store: store, onOpen: (product) {}),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: const Scaffold(body: SizedBox()),
      ),
    );
    await tester.pump(const Duration(seconds: 2));
    expect(tester.takeException(), isNull);
    expect(find.byKey(const Key('oven_card')), findsNothing);
  });

  testWidgets('OvenCard: no overflow at width 320', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(AppSpacing.l),
            child: OvenCard(store: store, onOpen: (product) {}),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
