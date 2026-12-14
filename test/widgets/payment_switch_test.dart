import 'package:flutter_test/flutter_test.dart';
import 'package:korochka/models/order.dart';
import 'package:korochka/theme.dart';
import 'package:korochka/widgets/payment_switch.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('PaymentSwitch: both methods', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(
          body: PaymentSwitch(selected: PaymentMethod.card, onChanged: (_) {}),
        ),
      ),
    );
    expect(find.text('Картой'), findsOneWidget);
    expect(find.text('Наличными'), findsOneWidget);
  });

  testWidgets('PaymentSwitch: tap reports the method', (tester) async {
    PaymentMethod? chosen;
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(
          body: PaymentSwitch(
            selected: PaymentMethod.card,
            onChanged: (method) => chosen = method,
          ),
        ),
      ),
    );
    await tester.tap(find.text('Наличными'));
    expect(chosen, PaymentMethod.cash);
  });
}
