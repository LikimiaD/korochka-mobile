import 'package:flutter_test/flutter_test.dart';
import 'package:korochka/models/order.dart';
import 'package:korochka/theme.dart';
import 'package:korochka/theme_colors.dart';
import 'package:korochka/widgets/status_chip.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('StatusChip: title in status color', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: const Scaffold(body: StatusChip(status: OrderStatus.ready)),
      ),
    );
    final title = tester.widget<Text>(find.text('Готов к выдаче'));
    expect(title.style!.color, AppColors.statusReady);
  });

  testWidgets('StatusChip: light pill in the dark theme', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(brightness: Brightness.dark),
        home: const Scaffold(body: StatusChip(status: OrderStatus.created)),
      ),
    );
    final pill = tester.widget<Container>(
      find.descendant(
        of: find.byType(StatusChip),
        matching: find.byType(Container),
      ),
    );
    final decoration = pill.decoration as ShapeDecoration;
    expect(decoration.color!.a, 1);
    expect(decoration.color!.computeLuminance(), greaterThan(0.6));
    final title = tester.widget<Text>(find.text('Новый'));
    expect(title.style!.color, AppColors.statusCreated);
  });
}
