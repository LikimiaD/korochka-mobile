import 'package:flutter_test/flutter_test.dart';
import 'package:korochka/data/bakery_store.dart';
import 'package:korochka/models/order.dart';
import 'package:korochka/screens/review_form_sheet.dart';
import 'package:korochka/theme.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late BakeryStore store;

  setUp(() {
    store = BakeryStore(now: DateTime(2026, 11, 16, 10, 0));
    store.registerAccount(name: 'Лики', phone: '89001234567', password: '1234');
    store.addCartItem(store.findProduct(5)!);
    final order = (store.placeOrder(
      pickupTime: DateTime(2026, 11, 16, 12, 0),
      paymentMethod: PaymentMethod.cash,
    ) as OrderPlaced).order;
    store.advanceOrderStatus(order.number);
    store.advanceOrderStatus(order.number);
    store.advanceOrderStatus(order.number);
  });

  testWidgets('ReviewFormSheet: errors', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showModalBottomSheet<void>(
                context: context,
                isScrollControlled: true,
                builder: (context) => ReviewFormSheet(
                  store: store,
                  product: store.findProduct(5)!,
                ),
              ),
              child: const Text('Открыть'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Открыть'));
    await tester.pumpAndSettle();
    expect(find.text('Ваш отзыв'), findsOneWidget);
    expect(find.text('Круассан классический'), findsOneWidget);
    expect(find.text('Отзыв'), findsOneWidget);
    expect(find.text('Поставьте оценку'), findsNothing);
    expect(find.text('Напишите пару слов'), findsNothing);

    await tester.tap(find.byKey(const Key('review_submit')));
    await tester.pumpAndSettle();
    expect(find.text('Поставьте оценку'), findsOneWidget);
    expect(find.text('Напишите пару слов'), findsOneWidget);
    expect(find.byType(ReviewFormSheet), findsOneWidget);
    expect(store.listReviews(5).length, 3);

    await tester.tap(find.byKey(const Key('star_4')));
    await tester.pump();
    expect(find.text('Поставьте оценку'), findsNothing);
    expect(find.text('Напишите пару слов'), findsOneWidget);
  });

  testWidgets('ReviewFormSheet: stars fill up to the chosen one', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showModalBottomSheet<void>(
                context: context,
                isScrollControlled: true,
                builder: (context) => ReviewFormSheet(
                  store: store,
                  product: store.findProduct(5)!,
                ),
              ),
              child: const Text('Открыть'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Открыть'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.star_border), findsNWidgets(5));

    await tester.tap(find.byKey(const Key('star_4')));
    await tester.pump();
    expect(find.byIcon(Icons.star), findsNWidgets(4));
    expect(find.byIcon(Icons.star_border), findsOneWidget);
  });

  testWidgets('ReviewFormSheet: submit', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showModalBottomSheet<void>(
                context: context,
                isScrollControlled: true,
                builder: (context) => ReviewFormSheet(
                  store: store,
                  product: store.findProduct(5)!,
                ),
              ),
              child: const Text('Открыть'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Открыть'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('star_4')));
    await tester.enterText(
      find.byKey(const Key('review_field')),
      'Очень вкусно',
    );
    await tester.tap(find.byKey(const Key('review_submit')));
    await tester.pumpAndSettle();
    expect(find.byType(ReviewFormSheet), findsNothing);
    expect(find.text('Спасибо за отзыв'), findsOneWidget);

    final newest = store.listReviews(5).first;
    expect(newest.authorName, 'Лики');
    expect(newest.rating, 4);
    expect(newest.text, 'Очень вкусно');
  });

  testWidgets('ReviewFormSheet: no overflow at width 320', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showModalBottomSheet<void>(
                context: context,
                isScrollControlled: true,
                builder: (context) => ReviewFormSheet(
                  store: store,
                  product: store.findProduct(5)!,
                ),
              ),
              child: const Text('Открыть'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Открыть'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('review_submit')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('review_submit')));
    await tester.pumpAndSettle();
    expect(find.text('Поставьте оценку'), findsOneWidget);
    expect(find.text('Напишите пару слов'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('ReviewFormSheet: no thanks when the review was not saved', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showModalBottomSheet<void>(
                context: context,
                isScrollControlled: true,
                builder: (context) => ReviewFormSheet(
                  store: store,
                  product: store.findProduct(5)!,
                ),
              ),
              child: const Text('Открыть'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Открыть'));
    await tester.pumpAndSettle();
    store.addReview(productId: 5, rating: 5, text: 'Уже оставила');
    await tester.tap(find.byKey(const Key('star_4')));
    await tester.enterText(
      find.byKey(const Key('review_field')),
      'Очень вкусно',
    );
    await tester.tap(find.byKey(const Key('review_submit')));
    await tester.pumpAndSettle();
    expect(find.text('Спасибо за отзыв'), findsNothing);
    expect(find.text('Не удалось сохранить отзыв'), findsOneWidget);
    expect(store.listReviews(5).first.text, 'Уже оставила');
  });
}
