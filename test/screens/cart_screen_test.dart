import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:korochka/data/bakery_store.dart';
import 'package:korochka/screens/cart_screen.dart';
import 'package:korochka/theme.dart';
import 'package:korochka/widgets/app_illustration.dart';
import 'package:korochka/widgets/glass_panel.dart';
import 'package:korochka/widgets/glow_background.dart';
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
    store.registerAccount(
      name: 'Лики',
      phone: '89001234567',
      password: '1234',
    );
    store.addCartItem(store.findProduct(5)!, quantity: 2);
    store.addCartItem(store.findProduct(12)!);
  });

  testWidgets('CartScreen: quantity, removal and total', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(
          body: CartScreen(store: store, onOrderPlaced: () {}),
        ),
      ),
    );
    expect(find.text('Итого: 420 ₽'), findsOneWidget);
    await tester.tap(find.byKey(const Key('cart_plus_5')));
    await tester.pump();
    expect(find.text('Итого: 540 ₽'), findsOneWidget);
    await tester.tap(find.byKey(const Key('cart_remove_12')));
    await tester.pump();
    expect(find.text('Итого: 360 ₽'), findsOneWidget);
    expect(find.text('Капучино'), findsNothing);
  });

  testWidgets('CartScreen: minus removes the last item', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(
          body: CartScreen(store: store, onOrderPlaced: () {}),
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('cart_minus_12')));
    await tester.pump();
    expect(find.text('Капучино'), findsNothing);
    expect(find.text('Итого: 240 ₽'), findsOneWidget);
  });

  testWidgets('CartScreen: empty cart shows placeholder', (tester) async {
    final emptyStore = BakeryStore(now: DateTime(2026, 11, 16, 10, 0));
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(
          body: CartScreen(store: emptyStore, onOrderPlaced: () {}),
        ),
      ),
    );
    expect(find.text('Корзина пуста'), findsOneWidget);
    expect(
      find.text('Загляните в каталог — там свежая выпечка'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('checkout_button')), findsNothing);
  });

  testWidgets('CartScreen: unavailable item blocks checkout', (tester) async {
    store.setProductAvailability(5, false);
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(
          body: CartScreen(store: store, onOrderPlaced: () {}),
        ),
      ),
    );
    expect(find.text('Нет в наличии — удалите из корзины'), findsOneWidget);
    final button = tester.widget<FilledButton>(
      find.byKey(const Key('checkout_button')),
    );
    expect(button.onPressed, isNull);
  });

  testWidgets('CartScreen: no overflow at width 320', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    store.changeCartQuantity(5, 18);
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(
          body: CartScreen(store: store, onOrderPlaced: () {}),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('2 400 ₽'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('CartScreen: total and button on a glass bar', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(
          body: CartScreen(store: store, onOrderPlaced: () {}),
        ),
      ),
    );
    expect(
      find.ancestor(
        of: find.text('Итого: 420 ₽'),
        matching: find.byType(GlassPanel),
      ),
      findsOneWidget,
    );
    expect(
      find.ancestor(
        of: find.byKey(const Key('checkout_button')),
        matching: find.byType(GlassPanel),
      ),
      findsOneWidget,
    );
    expect(find.byType(GlowBackground), findsOneWidget);
  });

  testWidgets('CartScreen: glass bag icon when the cart is empty', (
    tester,
  ) async {
    final emptyStore = BakeryStore(now: DateTime(2026, 11, 16, 10, 0));
    await tester.pumpWidget(
      DefaultAssetBundle(
        bundle: EmptyAssetBundle(),
        child: MaterialApp(
          theme: buildAppTheme(),
          home: Scaffold(
            body: CartScreen(store: emptyStore, onOrderPlaced: () {}),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byIcon(Icons.shopping_bag_outlined), findsOneWidget);
    expect(find.text('Корзина пуста'), findsOneWidget);
    expect(
      find.text('Загляните в каталог — там свежая выпечка'),
      findsOneWidget,
    );
    final picture = tester.widget<AppIllustration>(
      find.byType(AppIllustration),
    );
    expect(picture.name, 'glass_bag');
  });

  testWidgets('CartScreen: no glow when an item is unavailable', (
    tester,
  ) async {
    store.setProductAvailability(5, false);
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(
          body: CartScreen(store: store, onOrderPlaced: () {}),
        ),
      ),
    );
    expect(find.byType(GlowBackground), findsNothing);
    expect(find.text('Нет в наличии — удалите из корзины'), findsOneWidget);
    final button = tester.widget<FilledButton>(
      find.byKey(const Key('checkout_button')),
    );
    expect(button.onPressed, isNull);
  });
}
