import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:korochka/data/bakery_store.dart';
import 'package:korochka/screens/story_screen.dart';
import 'package:korochka/theme.dart';
import 'package:korochka/widgets/product_capsule.dart';
import 'package:korochka/widgets/story_shade.dart';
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

  testWidgets('StoryScreen: first story', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: StoryScreen(
          store: store,
          product: store.findProduct(5)!,
          stories: store.listStories(5),
        ),
      ),
    );
    expect(find.text('Мария'), findsOneWidget);
    expect(find.text('М'), findsOneWidget);
    expect(find.text('Мой завтрак по пятницам'), findsOneWidget);
    expect(find.text('Круассан классический'), findsOneWidget);
    expect(find.text('120 ₽'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsNWidgets(3));
  });

  testWidgets('StoryScreen: next story after five seconds', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: StoryScreen(
          store: store,
          product: store.findProduct(5)!,
          stories: store.listStories(5),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 4));
    expect(find.text('Мария'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('Олег'), findsOneWidget);
    expect(find.text('Взял два, один не доехал'), findsOneWidget);
    expect(find.text('Мария'), findsNothing);
  });

  testWidgets('StoryScreen: taps', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: StoryScreen(
          store: store,
          product: store.findProduct(5)!,
          stories: store.listStories(5),
          initialIndex: 1,
        ),
      ),
    );
    expect(find.text('Олег'), findsOneWidget);

    await tester.tapAt(const Offset(600, 300));
    await tester.pump();
    expect(find.text('Анна'), findsOneWidget);

    await tester.tapAt(const Offset(200, 300));
    await tester.pump();
    expect(find.text('Олег'), findsOneWidget);

    await tester.tapAt(const Offset(200, 300));
    await tester.pump();
    expect(find.text('Мария'), findsOneWidget);

    await tester.tapAt(const Offset(200, 300));
    await tester.pump();
    expect(find.text('Мария'), findsOneWidget);
  });

  testWidgets('StoryScreen: closes after the last story', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (context) => StoryScreen(
                    store: store,
                    product: store.findProduct(5)!,
                    stories: store.listStories(5),
                  ),
                ),
              ),
              child: const Text('Открыть'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Открыть'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Мария'), findsOneWidget);

    await tester.pump(const Duration(seconds: 5));
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('Олег'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('Анна'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(StoryScreen), findsNothing);
    expect(find.text('Открыть'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('StoryScreen: add to cart', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: StoryScreen(
          store: store,
          product: store.findProduct(5)!,
          stories: store.listStories(5),
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('story_add')));
    await tester.pump();
    expect(store.cart.length, 1);
    expect(store.getCartQuantity(5), 1);
    expect(find.text('Добавлено в корзину'), findsOneWidget);
    expect(find.text('Мария'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 600));
    final message = tester.getRect(find.byType(SnackBar));
    final capsule = tester.getRect(find.byType(ProductCapsule));
    expect(message.bottom, lessThanOrEqualTo(capsule.top));
  });

  testWidgets('StoryScreen: no add button for a product out of stock', (
    tester,
  ) async {
    store.setProductAvailability(5, false);
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: StoryScreen(
          store: store,
          product: store.findProduct(5)!,
          stories: store.listStories(5),
        ),
      ),
    );
    expect(find.text('Круассан классический'), findsOneWidget);
    expect(find.byKey(const Key('story_add')), findsNothing);
  });

  testWidgets('StoryScreen: no errors after closing', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (context) => StoryScreen(
                    store: store,
                    product: store.findProduct(5)!,
                    stories: store.listStories(5),
                  ),
                ),
              ),
              child: const Text('Открыть'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Открыть'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.byKey(const Key('story_close')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 6));
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.byType(StoryScreen), findsNothing);
    expect(find.text('Открыть'), findsOneWidget);
  });

  testWidgets('StoryScreen: closing at the end of the last story pops once', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (context) => StoryScreen(
                    store: store,
                    product: store.findProduct(5)!,
                    stories: store.listStories(5),
                    initialIndex: 2,
                  ),
                ),
              ),
              child: const Text('Открыть'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Открыть'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 4900));
    expect(find.text('Анна'), findsOneWidget);
    await tester.tap(find.byKey(const Key('story_close')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.byType(StoryScreen), findsNothing);
    expect(find.text('Открыть'), findsOneWidget);
  });

  testWidgets('StoryScreen: camera icon without a file', (tester) async {
    await tester.pumpWidget(
      DefaultAssetBundle(
        bundle: EmptyAssetBundle(),
        child: MaterialApp(
          theme: buildAppTheme(),
          home: StoryScreen(
            store: store,
            product: store.findProduct(5)!,
            stories: store.listStories(5),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.byIcon(Icons.photo_camera_outlined), findsOneWidget);
    expect(find.text('Мария'), findsOneWidget);
  });

  testWidgets('StoryScreen: same colors in the dark theme', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(brightness: Brightness.dark),
        home: StoryScreen(
          store: store,
          product: store.findProduct(5)!,
          stories: store.listStories(5),
        ),
      ),
    );
    expect(tester.widget<Text>(find.text('М')).style!.color, Colors.black);
    expect(tester.widget<Text>(find.text('Мария')).style!.color, Colors.white);
    expect(
      tester.widget<Text>(find.text('Мой завтрак по пятницам')).style!.color,
      Colors.white,
    );
  });

  testWidgets('StoryScreen: opens from the given story', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: StoryScreen(
          store: store,
          product: store.findProduct(5)!,
          stories: store.listStories(5),
          initialIndex: 2,
        ),
      ),
    );
    expect(find.text('Анна'), findsOneWidget);
    expect(find.text('С капучино — идеально'), findsOneWidget);
  });

  testWidgets('StoryScreen: no overflow at width 320', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: StoryScreen(
          store: store,
          product: store.findProduct(5)!,
          stories: store.listStories(5),
          initialIndex: 1,
        ),
      ),
    );
    await tester.pump();
    expect(find.text('Взял два, один не доехал'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('StoryScreen: holding pauses the story', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: StoryScreen(
          store: store,
          product: store.findProduct(5)!,
          stories: store.listStories(5),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 2));
    final gesture = await tester.startGesture(const Offset(600, 300));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 6));
    expect(find.text('Мария'), findsOneWidget);

    await gesture.up();
    await tester.pump();
    expect(find.text('Мария'), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    expect(find.text('Мария'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('Олег'), findsOneWidget);
  });

  testWidgets('StoryScreen: swipe down closes the story', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (context) => StoryScreen(
                    store: store,
                    product: store.findProduct(5)!,
                    stories: store.listStories(5),
                  ),
                ),
              ),
              child: const Text('Открыть'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Открыть'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Мария'), findsOneWidget);

    await tester.fling(find.byType(StoryScreen), const Offset(0, 300), 1000);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(StoryScreen), findsNothing);
    expect(find.text('Открыть'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('StoryScreen: swipe up keeps the story open', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (context) => StoryScreen(
                    store: store,
                    product: store.findProduct(5)!,
                    stories: store.listStories(5),
                  ),
                ),
              ),
              child: const Text('Открыть'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Открыть'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Мария'), findsOneWidget);

    await tester.fling(find.byType(StoryScreen), const Offset(0, -300), 1000);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(StoryScreen), findsOneWidget);
    expect(find.text('Мария'), findsOneWidget);
  });

  testWidgets('StoryScreen: shade over the photo', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: StoryScreen(
          store: store,
          product: store.findProduct(5)!,
          stories: store.listStories(5),
        ),
      ),
    );
    expect(find.byType(StoryShade), findsOneWidget);
  });

  testWidgets('StoryScreen: says when the cart already has the limit', (
    tester,
  ) async {
    store.addCartItem(store.findProduct(5)!, quantity: 20);
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: StoryScreen(
          store: store,
          product: store.findProduct(5)!,
          stories: store.listStories(5),
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('story_add')));
    await tester.pump();
    expect(store.getCartQuantity(5), 20);
    expect(find.text('В корзине уже максимум — 20 шт.'), findsOneWidget);
    expect(find.text('Добавлено в корзину'), findsNothing);
  });
}
