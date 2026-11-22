import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:korochka/data/bakery_store.dart';
import 'package:korochka/theme.dart';
import 'package:korochka/widgets/product_image.dart';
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

  testWidgets('ProductImage: photo when the file exists', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: ProductImage(product: store.findProduct(1)!, size: 72),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byType(Image), findsOneWidget);
    expect(find.byIcon(Icons.bakery_dining), findsNothing);
    expect(tester.widget<Image>(find.byType(Image)).color, isNull);
  });

  testWidgets('ProductImage: grey photo when the product is out of stock', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: ProductImage(product: store.findProduct(3)!, size: 72),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    final image = tester.widget<Image>(find.byType(Image));
    expect(image.color, Colors.grey);
    expect(image.colorBlendMode, BlendMode.saturation);
  });

  testWidgets('ProductImage: photo is not cropped in a wide box', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: SizedBox(
          width: double.infinity,
          height: 240,
          child: ProductImage(product: store.findProduct(12)!, size: 240),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final image = tester.widget<Image>(find.byType(Image));
    expect(image.fit, BoxFit.contain);
  });

  testWidgets('ProductImage: bread icon when the photo is missing', (
    tester,
  ) async {
    await tester.pumpWidget(
      DefaultAssetBundle(
        bundle: EmptyAssetBundle(),
        child: MaterialApp(
          theme: buildAppTheme(),
          home: ProductImage(product: store.findProduct(1)!, size: 72),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.bakery_dining), findsOneWidget);
  });

  testWidgets('ProductImage: pastry icon when the photo is missing', (
    tester,
  ) async {
    await tester.pumpWidget(
      DefaultAssetBundle(
        bundle: EmptyAssetBundle(),
        child: MaterialApp(
          theme: buildAppTheme(),
          home: ProductImage(product: store.findProduct(5)!, size: 72),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.breakfast_dining), findsOneWidget);
  });

  testWidgets('ProductImage: cake icon when the photo is missing', (
    tester,
  ) async {
    await tester.pumpWidget(
      DefaultAssetBundle(
        bundle: EmptyAssetBundle(),
        child: MaterialApp(
          theme: buildAppTheme(),
          home: ProductImage(product: store.findProduct(9)!, size: 72),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.cake), findsOneWidget);
  });

  testWidgets('ProductImage: drink icon when the photo is missing', (
    tester,
  ) async {
    await tester.pumpWidget(
      DefaultAssetBundle(
        bundle: EmptyAssetBundle(),
        child: MaterialApp(
          theme: buildAppTheme(),
          home: ProductImage(product: store.findProduct(12)!, size: 72),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byIcon(Icons.local_cafe), findsOneWidget);
  });

  testWidgets('ProductImage: light plate in the dark theme', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(brightness: Brightness.dark),
        home: ProductImage(product: store.findProduct(1)!, size: 72),
      ),
    );
    final plate = tester.widget<Container>(
      find.descendant(
        of: find.byType(ProductImage),
        matching: find.byType(Container),
      ),
    );
    final decoration = plate.decoration as BoxDecoration;
    expect(decoration.color, const Color(0xFFF6EFE6));
  });

  testWidgets('ProductImage: white photo background takes the plate color', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(brightness: Brightness.dark),
        home: ProductImage(product: store.findProduct(1)!, size: 72),
      ),
    );
    final filtered = tester.widget<ColorFiltered>(
      find.descendant(
        of: find.byType(ProductImage),
        matching: find.byType(ColorFiltered),
      ),
    );
    expect(
      filtered.colorFilter,
      const ColorFilter.mode(Color(0xFFF6EFE6), BlendMode.multiply),
    );
  });
}
