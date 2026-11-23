import 'package:flutter_test/flutter_test.dart';
import 'package:korochka/widgets/story_shade.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('StoryShade: dark at the top and bottom, clear in the middle', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: StoryShade()));
    final box = tester.widget<DecoratedBox>(
      find.descendant(
        of: find.byType(StoryShade),
        matching: find.byType(DecoratedBox),
      ),
    );
    final decoration = box.decoration as BoxDecoration;
    final gradient = decoration.gradient as LinearGradient;
    expect(gradient.begin, Alignment.topCenter);
    expect(gradient.end, Alignment.bottomCenter);
    expect(gradient.colors.first, Colors.black54);
    expect(gradient.colors[1], Colors.transparent);
    expect(gradient.colors[2], Colors.transparent);
    expect(gradient.colors.last, Colors.black54);
  });
}
