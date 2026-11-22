import 'package:flutter_test/flutter_test.dart';
import 'package:korochka/models/order.dart';
import 'package:korochka/theme.dart';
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
}
