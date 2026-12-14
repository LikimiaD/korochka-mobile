import 'package:flutter_test/flutter_test.dart';
import 'package:korochka/data/bakery_store.dart';
import 'package:korochka/models/order.dart';
import 'package:korochka/screens/catalog_screen.dart';
import 'package:korochka/screens/product_screen.dart';
import 'package:korochka/screens/reviews_screen.dart';
import 'package:korochka/screens/story_screen.dart';
import 'package:korochka/theme.dart';
import 'package:korochka/widgets/glass_icon_button.dart';
import 'package:korochka/widgets/glass_panel.dart';
import 'package:korochka/widgets/glow_background.dart';
import 'package:korochka/widgets/review_plate.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late BakeryStore store;

  setUp(() {
    store = BakeryStore(now: DateTime(2026, 11, 16, 10, 0));
  });

  testWidgets('ProductScreen: quantity and adding to the cart', (tester) async {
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

  testWidgets('ProductScreen: quantity from 1 to 20', (tester) async {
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

  testWidgets('ProductScreen: product out of stock', (tester) async {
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

  testWidgets('ProductScreen: stepper and button on a glass bar', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: ProductScreen(store: store, product: store.findProduct(5)!),
      ),
    );
    expect(
      find.ancestor(
        of: find.byKey(const Key('add_to_cart')),
        matching: find.byType(GlassPanel),
      ),
      findsOneWidget,
    );
    expect(
      find.ancestor(
        of: find.byKey(const Key('qty_plus')),
        matching: find.byType(GlassPanel),
      ),
      findsOneWidget,
    );
    expect(find.byType(GlowBackground), findsOneWidget);
  });

  testWidgets('ProductScreen: no quantity label', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: ProductScreen(store: store, product: store.findProduct(5)!),
      ),
    );
    expect(find.text('Количество'), findsNothing);
    expect(find.text('Круассан классический'), findsOneWidget);
    expect(find.text('80 г'), findsOneWidget);
    expect(find.text('120 ₽'), findsOneWidget);
    expect(find.text('Слоёный круассан на сливочном масле.'), findsOneWidget);
  });

  testWidgets('ProductScreen: back button closes the screen', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(body: CatalogScreen(store: store)),
      ),
    );
    await tester.tap(find.byKey(const Key('oven_open')));
    await tester.pumpAndSettle();
    expect(find.byType(ProductScreen), findsOneWidget);
    await tester.tap(find.byType(GlassIconButton));
    await tester.pumpAndSettle();
    expect(find.byType(ProductScreen), findsNothing);
  });

  testWidgets('ProductScreen: no overflow at width 320', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: ProductScreen(store: store, product: store.findProduct(11)!),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Чизкейк классический'), findsOneWidget);
    expect(tester.takeException(), isNull);
    for (var tap = 0; tap < 19; tap++) {
      await tester.tap(find.byKey(const Key('qty_plus')));
    }
    await tester.pumpAndSettle();
    expect(find.text('В корзину · 5 200 ₽'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('ProductScreen: rating and reviews link', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: ProductScreen(store: store, product: store.findProduct(5)!),
      ),
    );
    expect(find.text('4,7'), findsOneWidget);
    expect(find.text('3 отзыва'), findsOneWidget);
    expect(find.text('80 г'), findsOneWidget);

    await tester.tap(find.byKey(const Key('open_reviews')));
    await tester.pumpAndSettle();
    expect(find.byType(ReviewsScreen), findsOneWidget);
    await tester.tap(find.byTooltip('Назад'));
    await tester.pumpAndSettle();
    expect(find.byType(ReviewsScreen), findsNothing);

    await tester.drag(find.byType(ListView), const Offset(0, -400));
    await tester.pump();
    expect(find.text('Отзывы'), findsOneWidget);
    expect(find.byType(ReviewPlate), findsNWidgets(2));
    expect(find.text('Мария'), findsOneWidget);
    expect(find.text('Олег'), findsOneWidget);
    expect(find.text('Анна'), findsNothing);
    expect(find.text('Отзывов пока нет'), findsNothing);

    await tester.tap(find.byKey(const Key('all_reviews')));
    await tester.pumpAndSettle();
    expect(find.byType(ReviewsScreen), findsOneWidget);
  });

  testWidgets('ProductScreen: no reviews yet', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: ProductScreen(store: store, product: store.findProduct(3)!),
      ),
    );
    expect(find.text('300 г'), findsOneWidget);
    expect(find.byKey(const Key('open_reviews')), findsNothing);
    expect(find.byIcon(Icons.star), findsNothing);

    await tester.drag(find.byType(ListView), const Offset(0, -400));
    await tester.pump();
    expect(find.text('Отзывы'), findsOneWidget);
    expect(find.text('Отзывов пока нет'), findsOneWidget);
    expect(find.byType(ReviewPlate), findsNothing);
    expect(find.byKey(const Key('all_reviews')), findsOneWidget);
  });

  testWidgets('ProductScreen: new review appears after return', (tester) async {
    store.registerAccount(name: 'Лики', phone: '89001234567', password: '1234');
    store.addCartItem(store.findProduct(5)!);
    final order = (store.placeOrder(
      pickupTime: DateTime(2026, 11, 16, 12, 0),
      paymentMethod: PaymentMethod.cash,
    ) as OrderPlaced).order;
    store.advanceOrderStatus(order.number);
    store.advanceOrderStatus(order.number);
    store.advanceOrderStatus(order.number);
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: ProductScreen(store: store, product: store.findProduct(5)!),
      ),
    );
    expect(find.text('3 отзыва'), findsOneWidget);

    store.addReview(productId: 5, rating: 2, text: 'Так себе');
    await tester.pump();
    expect(find.text('4 отзыва'), findsOneWidget);
    expect(find.text('4,0'), findsOneWidget);
  });

  testWidgets('ProductScreen: rating row and reviews at width 320', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: ProductScreen(store: store, product: store.findProduct(5)!),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('3 отзыва'), findsOneWidget);
    await tester.drag(find.byType(ListView), const Offset(0, -600));
    await tester.pumpAndSettle();
    expect(find.byType(ReviewPlate), findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });

  testWidgets('ProductScreen: stories button and dots', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: ProductScreen(store: store, product: store.findProduct(5)!),
      ),
    );
    expect(find.byKey(const Key('open_stories')), findsOneWidget);
    expect(find.text('Истории гостей'), findsOneWidget);
    expect(find.byKey(const Key('dot_0')), findsOneWidget);
    expect(find.byKey(const Key('dot_1')), findsOneWidget);
    expect(find.byKey(const Key('dot_2')), findsOneWidget);
    expect(find.byKey(const Key('dot_3')), findsOneWidget);
    expect(find.byKey(const Key('dot_4')), findsNothing);
  });

  testWidgets('ProductScreen: no stories', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: ProductScreen(store: store, product: store.findProduct(1)!),
      ),
    );
    expect(find.text('Багет французский'), findsOneWidget);
    expect(find.byKey(const Key('open_stories')), findsNothing);
    expect(find.byKey(const Key('dot_0')), findsNothing);
    expect(find.byType(PageView), findsNothing);
  });

  testWidgets('ProductScreen: stories button opens the first story', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: ProductScreen(store: store, product: store.findProduct(5)!),
      ),
    );
    await tester.tap(find.byKey(const Key('open_stories')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(StoryScreen), findsOneWidget);
    expect(find.text('Мой завтрак по пятницам'), findsOneWidget);
  });

  testWidgets('ProductScreen: story page opens that story', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: ProductScreen(store: store, product: store.findProduct(5)!),
      ),
    );
    final accent = buildAppTheme().colorScheme.tertiary;
    expect(tester.widget<Icon>(find.byKey(const Key('dot_0'))).color, accent);

    await tester.drag(find.byType(PageView), const Offset(-500, 0));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(PageView), const Offset(-500, 0));
    await tester.pumpAndSettle();
    expect(tester.widget<Icon>(find.byKey(const Key('dot_2'))).color, accent);
    expect(
      tester.widget<Icon>(find.byKey(const Key('dot_0'))).color,
      isNot(accent),
    );

    await tester.tap(find.byType(PageView));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(StoryScreen), findsOneWidget);
    expect(find.text('Взял два, один не доехал'), findsOneWidget);
  });

  testWidgets('ProductScreen: stories at width 320', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: ProductScreen(store: store, product: store.findProduct(5)!),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('open_stories')), findsOneWidget);
    expect(tester.takeException(), isNull);
    final label = tester.widget<Text>(find.text('Истории гостей'));
    expect(label.overflow, isNull);
    final button = tester.getSize(find.byKey(const Key('open_stories')));
    expect(button.width, lessThanOrEqualTo(256));
  });

  testWidgets('ProductScreen: add button label on one line at width 320', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: ProductScreen(store: store, product: store.findProduct(5)!),
      ),
    );
    await tester.pumpAndSettle();
    final label = tester.getSize(find.text('В корзину · 120 ₽'));
    expect(label.height, lessThan(24));
    expect(tester.takeException(), isNull);
  });

  testWidgets('ProductScreen: says when the cart already has the limit', (
    tester,
  ) async {
    store.addCartItem(store.findProduct(5)!, quantity: 20);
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
    await tester.tap(find.byKey(const Key('add_to_cart')));
    await tester.pumpAndSettle();
    expect(store.getCartQuantity(5), 20);
    expect(find.text('В корзине уже максимум — 20 шт.'), findsOneWidget);
    expect(find.text('Добавлено в корзину'), findsNothing);
  });
}
