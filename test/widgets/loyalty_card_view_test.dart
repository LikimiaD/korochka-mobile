import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:korochka/data/loyalty.dart';
import 'package:korochka/theme.dart';
import 'package:korochka/widgets/glass_panel.dart';
import 'package:korochka/widgets/loyalty_card_view.dart';
import 'package:material_ui/material_ui.dart';

class EmptyAssetBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) {
    return Future.error('Asset $key is missing');
  }
}

void main() {
  testWidgets('LoyaltyCardView: counter, stamps and message', (tester) async {
    await tester.pumpWidget(
      DefaultAssetBundle(
        bundle: EmptyAssetBundle(),
        child: MaterialApp(
          theme: buildAppTheme(),
          home: const Scaffold(
            body: LoyaltyCardView(
              card: LoyaltyCard(stamps: 3, giftReady: false),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('loyalty_card')), findsOneWidget);
    expect(find.text('Карта гостя'), findsOneWidget);
    expect(find.text('3 / 6'), findsOneWidget);
    expect(find.byIcon(Icons.bakery_dining), findsNWidgets(3));
    expect(find.text('Ещё 3 заказа — и круассан в подарок'), findsOneWidget);
  });

  testWidgets('LoyaltyCardView: full card', (tester) async {
    await tester.pumpWidget(
      DefaultAssetBundle(
        bundle: EmptyAssetBundle(),
        child: MaterialApp(
          theme: buildAppTheme(),
          home: const Scaffold(
            body: LoyaltyCardView(
              card: LoyaltyCard(stamps: 6, giftReady: true),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('6 / 6'), findsOneWidget);
    expect(find.byIcon(Icons.bakery_dining), findsNWidgets(6));
    expect(
      find.text(
        'Карта заполнена! Круассан в подарок — покажите этот экран на кассе',
      ),
      findsOneWidget,
    );
  });

  testWidgets('LoyaltyCardView: glass tokens on a glass card', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: const Scaffold(
          body: LoyaltyCardView(card: LoyaltyCard(stamps: 3, giftReady: false)),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byType(Image), findsNWidgets(3));
    final token = tester.widget<Image>(find.byType(Image).first);
    final picture = token.image as AssetImage;
    expect(picture.assetName, 'assets/images/glass_token.png');
    expect(
      find.ancestor(
        of: find.text('Карта гостя'),
        matching: find.byType(GlassPanel),
      ),
      findsOneWidget,
    );
  });

  testWidgets('LoyaltyCardView: no overflow at width 320', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: const Scaffold(
          body: Padding(
            padding: EdgeInsets.all(AppSpacing.l),
            child: LoyaltyCardView(
              card: LoyaltyCard(stamps: 6, giftReady: true),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
