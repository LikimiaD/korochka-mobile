import 'package:flutter_test/flutter_test.dart';
import 'package:korochka/theme.dart';
import 'package:korochka/widgets/rating_stars.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('RatingStars', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: const Scaffold(body: RatingStars(rating: 4)),
      ),
    );
    expect(find.byIcon(Icons.star), findsNWidgets(4));
    expect(find.byIcon(Icons.star_border), findsOneWidget);
  });

  testWidgets('RatingStars: size', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: const Scaffold(
          body: Center(child: RatingStars(rating: 5, size: 24)),
        ),
      ),
    );
    expect(tester.getSize(find.byType(RatingStars)), const Size(120, 24));
  });
}
