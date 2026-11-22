import 'package:flutter_test/flutter_test.dart';
import 'package:korochka/data/bakery_store.dart';
import 'package:korochka/theme.dart';
import 'package:korochka/widgets/product_image.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late BakeryStore store;

  setUp(() {
    store = BakeryStore(now: DateTime(2026, 11, 16, 10, 0));
  });

  testWidgets('ProductImage: иконка хлеба', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: ProductImage(product: store.findProduct(1)!, size: 72),
      ),
    );
    expect(find.byIcon(Icons.bakery_dining), findsOneWidget);
  });

  testWidgets('ProductImage: иконка выпечки', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: ProductImage(product: store.findProduct(5)!, size: 72),
      ),
    );
    expect(find.byIcon(Icons.breakfast_dining), findsOneWidget);
  });

  testWidgets('ProductImage: иконка тортов и пирожных', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: ProductImage(product: store.findProduct(9)!, size: 72),
      ),
    );
    expect(find.byIcon(Icons.cake), findsOneWidget);
  });

  testWidgets('ProductImage: иконка напитков', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: ProductImage(product: store.findProduct(12)!, size: 72),
      ),
    );
    expect(find.byIcon(Icons.local_cafe), findsOneWidget);
  });
}
