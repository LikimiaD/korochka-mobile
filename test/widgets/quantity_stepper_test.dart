import 'package:flutter_test/flutter_test.dart';
import 'package:korochka/theme.dart';
import 'package:korochka/widgets/quantity_stepper.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('QuantityStepper', (tester) async {
    var minusTaps = 0;
    var plusTaps = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(
          body: QuantityStepper(
            quantity: 7,
            onMinus: () => minusTaps++,
            onPlus: () => plusTaps++,
            minusKey: const Key('minus'),
            plusKey: const Key('plus'),
          ),
        ),
      ),
    );
    expect(find.text('7'), findsOneWidget);
    await tester.tap(find.byKey(const Key('minus')));
    await tester.tap(find.byKey(const Key('plus')));
    await tester.tap(find.byKey(const Key('plus')));
    expect(minusTaps, 1);
    expect(plusTaps, 2);
  });
}
