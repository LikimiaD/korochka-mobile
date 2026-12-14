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

  testWidgets('GlassBackButton: closes the screen', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (context) => Scaffold(
                    appBar: AppBar(leading: const GlassBackButton()),
                    body: const Text('Второй экран'),
                  ),
                ),
              ),
              child: const Text('Открыть'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Открыть'));
    await tester.pumpAndSettle();
    expect(find.text('Второй экран'), findsOneWidget);
    expect(find.byIcon(Icons.arrow_back_ios_new), findsOneWidget);
    await tester.tap(find.byTooltip('Назад'));
    await tester.pumpAndSettle();
    expect(find.text('Второй экран'), findsNothing);
    expect(find.text('Открыть'), findsOneWidget);
  });
}
