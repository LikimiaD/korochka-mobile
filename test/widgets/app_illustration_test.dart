import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:korochka/theme.dart';
import 'package:korochka/widgets/app_illustration.dart';
import 'package:material_ui/material_ui.dart';

class EmptyAssetBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) {
    return Future.error('Asset $key is missing');
  }
}

void main() {
  testWidgets('AppIllustration: picture when the file exists', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: const Scaffold(
          body: AppIllustration(
            name: 'empty_cart',
            fallbackIcon: Icons.shopping_bag_outlined,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byType(Image), findsOneWidget);
    expect(find.byIcon(Icons.shopping_bag_outlined), findsNothing);
  });

  testWidgets('AppIllustration: fallback icon when the file is missing', (
    tester,
  ) async {
    await tester.pumpWidget(
      DefaultAssetBundle(
        bundle: EmptyAssetBundle(),
        child: MaterialApp(
          theme: buildAppTheme(),
          home: const Scaffold(
            body: AppIllustration(
              name: 'empty_cart',
              fallbackIcon: Icons.shopping_bag_outlined,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byIcon(Icons.shopping_bag_outlined), findsOneWidget);
  });

  testWidgets('AppIllustration: fallback icon in the dark theme', (
    tester,
  ) async {
    await tester.pumpWidget(
      DefaultAssetBundle(
        bundle: EmptyAssetBundle(),
        child: MaterialApp(
          theme: buildAppTheme(brightness: Brightness.dark),
          home: const Scaffold(
            body: AppIllustration(
              name: 'glass_bag',
              fallbackIcon: Icons.shopping_bag_outlined,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final icon = tester.widget<Icon>(find.byIcon(Icons.shopping_bag_outlined));
    expect(icon.color, const Color(0xFFA39C94));
  });
}
