import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:korochka/theme.dart';
import 'package:korochka/widgets/app_illustration.dart';
import 'package:korochka/widgets/app_logo.dart';
import 'package:material_ui/material_ui.dart';

class EmptyAssetBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) {
    return Future.error('Asset $key is missing');
  }
}

void main() {
  testWidgets(
    'AppLogo: glass croissant icon, title and caption without files',
    (tester) async {
      await tester.pumpWidget(
        DefaultAssetBundle(
          bundle: EmptyAssetBundle(),
          child: MaterialApp(
            theme: buildAppTheme(),
            home: const Scaffold(body: AppLogo()),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Корочка'), findsOneWidget);
      expect(find.text('Свежая выпечка к вашему приходу'), findsOneWidget);
      expect(find.byIcon(Icons.bakery_dining), findsOneWidget);
      final picture = tester.widget<AppIllustration>(
        find.byType(AppIllustration),
      );
      expect(picture.name, 'glass_croissant');
      expect(picture.size, 180);
    },
  );
}
