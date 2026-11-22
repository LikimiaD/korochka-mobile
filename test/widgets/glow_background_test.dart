import 'package:flutter_test/flutter_test.dart';
import 'package:korochka/theme.dart';
import 'package:korochka/widgets/glow_background.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('GlowBackground: glow at the given place', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: const Scaffold(
          body: GlowBackground(
            glow: Alignment.topCenter,
            child: Text('Корочка'),
          ),
        ),
      ),
    );
    expect(find.text('Корочка'), findsOneWidget);
    final box = tester.widget<DecoratedBox>(
      find.descendant(
        of: find.byType(GlowBackground),
        matching: find.byType(DecoratedBox),
      ),
    );
    final decoration = box.decoration as BoxDecoration;
    final gradient = decoration.gradient as RadialGradient;
    expect(gradient.center, Alignment.topCenter);
    expect(gradient.colors.last, const Color(0xFFEEF1F6));
  });

  testWidgets('GlowBackground: dim glow in the dark theme', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(brightness: Brightness.dark),
        home: const Scaffold(
          body: GlowBackground(
            glow: Alignment.topCenter,
            child: Text('Корочка'),
          ),
        ),
      ),
    );
    final box = tester.widget<DecoratedBox>(
      find.descendant(
        of: find.byType(GlowBackground),
        matching: find.byType(DecoratedBox),
      ),
    );
    final decoration = box.decoration as BoxDecoration;
    final gradient = decoration.gradient as RadialGradient;
    expect(gradient.colors.last, const Color(0xFF14100D));
    for (final color in gradient.colors) {
      expect(color.computeLuminance(), lessThan(0.2));
    }
  });
}
