import 'package:flutter_test/flutter_test.dart';
import 'package:korochka/theme.dart';
import 'package:korochka/widgets/glass_icon_button.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('GlassIconButton: icon, tooltip and tap', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(
          body: GlassIconButton(
            icon: Icons.logout,
            tooltip: 'Выйти',
            onPressed: () => taps++,
          ),
        ),
      ),
    );
    expect(find.byIcon(Icons.logout), findsOneWidget);
    await tester.tap(find.byTooltip('Выйти'));
    expect(taps, 1);
  });
}
