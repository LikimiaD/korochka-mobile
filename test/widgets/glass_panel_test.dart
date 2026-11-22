import 'package:flutter_test/flutter_test.dart';
import 'package:korochka/theme.dart';
import 'package:korochka/widgets/glass_panel.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('GlassPanel: child over blur', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: const Scaffold(body: GlassPanel(child: Text('Итого: 420 ₽'))),
      ),
    );
    expect(find.text('Итого: 420 ₽'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(GlassPanel),
        matching: find.byType(BackdropFilter),
      ),
      findsOneWidget,
    );
    final clip = tester.widget<ClipRRect>(
      find.descendant(
        of: find.byType(GlassPanel),
        matching: find.byType(ClipRRect),
      ),
    );
    expect(clip.borderRadius, BorderRadius.circular(28));
  });

  testWidgets('GlassPanel: custom radius', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: const Scaffold(
          body: GlassPanel(radius: 40, child: Text('Каталог')),
        ),
      ),
    );
    final clip = tester.widget<ClipRRect>(
      find.descendant(
        of: find.byType(GlassPanel),
        matching: find.byType(ClipRRect),
      ),
    );
    expect(clip.borderRadius, BorderRadius.circular(40));
  });
}
