import 'package:flutter_test/flutter_test.dart';
import 'package:korochka/data/bakery_store.dart';
import 'package:korochka/screens/catalog_screen.dart';
import 'package:korochka/theme.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late BakeryStore store;

  setUp(() {
    store = BakeryStore(now: DateTime(2026, 11, 16, 10, 0));
  });

  testWidgets('CatalogScreen: показывает товары и фильтрует по категории', (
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

  testWidgets('CatalogScreen: кнопка «+» добавляет товар в корзину', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(body: CatalogScreen(store: store)),
      ),
    );
    await tester.tap(find.byKey(const Key('add_1')));
    await tester.pumpAndSettle();
    expect(store.getCartQuantity(1), 1);
  });

  testWidgets('CatalogScreen: недоступный товар без кнопки «+»', (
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
}
