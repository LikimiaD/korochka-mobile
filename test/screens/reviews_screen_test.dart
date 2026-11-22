import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:korochka/data/bakery_store.dart';
import 'package:korochka/models/order.dart';
import 'package:korochka/screens/review_form_sheet.dart';
import 'package:korochka/screens/reviews_screen.dart';
import 'package:korochka/theme.dart';
import 'package:korochka/widgets/review_plate.dart';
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
  });

  testWidgets('ReviewsScreen: summary and list', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: ReviewsScreen(store: store, product: store.findProduct(5)!),
      ),
    );
    expect(find.widgetWithText(AppBar, 'Отзывы'), findsOneWidget);
    expect(find.text('Круассан классический'), findsOneWidget);
    expect(find.text('4,7'), findsOneWidget);
    expect(find.text('3 отзыва'), findsOneWidget);
    expect(find.byType(ReviewPlate), findsNWidgets(3));
    expect(find.text('Мария'), findsOneWidget);
    expect(find.text('Олег'), findsOneWidget);
    expect(find.text('Анна'), findsOneWidget);

    final bars = tester.widgetList<LinearProgressIndicator>(
      find.byType(LinearProgressIndicator),
    );
    final shares = [for (final bar in bars) bar.value];
    expect(shares.length, 5);
    expect(shares[0], closeTo(2 / 3, 0.001));
    expect(shares[1], closeTo(1 / 3, 0.001));
    expect(shares[2], 0);
    expect(shares[3], 0);
    expect(shares[4], 0);
  });

  testWidgets('ReviewsScreen: locked', (tester) async {
    store.registerAccount(
      name: 'Лики',
      phone: '89001234567',
      password: '1234',
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: ReviewsScreen(store: store, product: store.findProduct(5)!),
      ),
    );
    expect(find.byKey(const Key('add_review')), findsNothing);
    expect(
      find.text('Отзыв можно оставить после получения заказа с этим товаром'),
      findsOneWidget,
    );
    expect(find.byIcon(Icons.lock_outline), findsOneWidget);
  });

  testWidgets('ReviewsScreen: empty', (tester) async {
    await tester.pumpWidget(
      DefaultAssetBundle(
        bundle: EmptyAssetBundle(),
        child: MaterialApp(
          theme: buildAppTheme(),
          home: ReviewsScreen(store: store, product: store.findProduct(3)!),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Чиабатта'), findsOneWidget);
    expect(find.text('Отзывов пока нет'), findsOneWidget);
    expect(find.text('Станьте первым после заказа'), findsOneWidget);
    expect(find.byIcon(Icons.star_outline), findsOneWidget);
    expect(find.byType(ReviewPlate), findsNothing);
    expect(find.byType(LinearProgressIndicator), findsNothing);
  });

  testWidgets('ReviewsScreen: button opens the form', (tester) async {
    store.registerAccount(
      name: 'Лики',
      phone: '89001234567',
      password: '1234',
    );
    store.addCartItem(store.findProduct(5)!);
    final order = store.placeOrder(
      pickupTime: DateTime(2026, 11, 16, 12, 0),
      paymentMethod: PaymentMethod.cash,
    )!;
    store.advanceOrderStatus(order.number);
    store.advanceOrderStatus(order.number);
    store.advanceOrderStatus(order.number);
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: ReviewsScreen(store: store, product: store.findProduct(5)!),
      ),
    );
    expect(find.text('Оставить отзыв'), findsOneWidget);
    expect(find.byIcon(Icons.lock_outline), findsNothing);

    await tester.tap(find.byKey(const Key('add_review')));
    await tester.pumpAndSettle();
    expect(find.byType(ReviewFormSheet), findsOneWidget);
    expect(find.text('Ваш отзыв'), findsOneWidget);
  });

  testWidgets('ReviewsScreen: own review hides the button and the lock', (
    tester,
  ) async {
    store.registerAccount(
      name: 'Лики',
      phone: '89001234567',
      password: '1234',
    );
    store.addCartItem(store.findProduct(5)!);
    final order = store.placeOrder(
      pickupTime: DateTime(2026, 11, 16, 12, 0),
      paymentMethod: PaymentMethod.cash,
    )!;
    store.advanceOrderStatus(order.number);
    store.advanceOrderStatus(order.number);
    store.advanceOrderStatus(order.number);
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: ReviewsScreen(store: store, product: store.findProduct(5)!),
      ),
    );
    expect(find.byKey(const Key('add_review')), findsOneWidget);

    store.addReview(productId: 5, rating: 4, text: 'Очень вкусно');
    await tester.pump();
    expect(find.text('4 отзыва'), findsOneWidget);
    expect(find.text('Лики'), findsOneWidget);
    expect(find.byKey(const Key('add_review')), findsNothing);
    expect(find.byIcon(Icons.lock_outline), findsNothing);
  });

  testWidgets('ReviewsScreen: no overflow at width 320', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    store.registerAccount(
      name: 'Лики',
      phone: '89001234567',
      password: '1234',
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: ReviewsScreen(store: store, product: store.findProduct(5)!),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('3 отзыва'), findsOneWidget);
    expect(find.byIcon(Icons.lock_outline), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.drag(find.byType(ListView), const Offset(0, -600));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('ReviewsScreen: empty state at width 320', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: ReviewsScreen(store: store, product: store.findProduct(3)!),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Отзывов пока нет'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
