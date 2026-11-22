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
}
