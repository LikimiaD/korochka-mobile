import 'package:flutter_test/flutter_test.dart';
import 'package:korochka/models/review.dart';
import 'package:korochka/theme.dart';
import 'package:korochka/widgets/rating_stars.dart';
import 'package:korochka/widgets/review_plate.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('ReviewPlate: author, stars, date and text', (tester) async {
    final review = Review(
      productId: 5,
      authorName: 'Мария',
      authorPhone: '+79003334455',
      rating: 4,
      text: 'Беру каждое утро.',
      createdAt: DateTime(2026, 11, 15, 10, 0),
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(
          body: ListView(children: [ReviewPlate(review: review)]),
        ),
      ),
    );
    expect(find.text('М'), findsOneWidget);
    expect(find.text('Мария'), findsOneWidget);
    expect(find.text('15.11.2026'), findsOneWidget);
    expect(find.text('Беру каждое утро.'), findsOneWidget);
    expect(tester.widget<RatingStars>(find.byType(RatingStars)).rating, 4);
  });

  testWidgets('ReviewPlate: long text wraps', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final longText = 'Вкусно! ' * 38;
    expect(longText.length, greaterThan(300));
    final review = Review(
      productId: 5,
      authorName: 'Александра-Виктория',
      authorPhone: '+79003334455',
      rating: 5,
      text: longText,
      createdAt: DateTime(2026, 11, 15, 10, 0),
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(
          body: ListView(children: [ReviewPlate(review: review)]),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.text(longText)).height, greaterThan(100));
  });
}
