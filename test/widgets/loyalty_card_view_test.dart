import 'package:flutter_test/flutter_test.dart';
import 'package:korochka/data/loyalty.dart';
import 'package:korochka/theme.dart';
import 'package:korochka/widgets/loyalty_card_view.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('LoyaltyCardView: counter, stamps and message', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: const Scaffold(
          body: LoyaltyCardView(card: LoyaltyCard(stamps: 3, giftReady: false)),
        ),
      ),
    );
    expect(find.byKey(const Key('loyalty_card')), findsOneWidget);
    expect(find.text('Карта гостя'), findsOneWidget);
    expect(find.text('3 / 6'), findsOneWidget);
    expect(find.byIcon(Icons.bakery_dining), findsNWidgets(3));
    expect(find.text('Ещё 3 заказа — и круассан в подарок'), findsOneWidget);
  });

  testWidgets('LoyaltyCardView: full card', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: const Scaffold(
          body: LoyaltyCardView(card: LoyaltyCard(stamps: 6, giftReady: true)),
        ),
      ),
    );
    expect(find.text('6 / 6'), findsOneWidget);
    expect(find.byIcon(Icons.bakery_dining), findsNWidgets(6));
    expect(
      find.text(
        'Карта заполнена! Круассан в подарок — покажите этот экран на кассе',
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
