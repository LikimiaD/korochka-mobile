import 'package:flutter_test/flutter_test.dart';
import 'package:korochka/models/order.dart';
import 'package:korochka/theme.dart';
import 'package:korochka/widgets/order_capsule.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late Order order;

  setUp(() {
    order = Order(
      number: 106,
      items: const [
        OrderItem(
          productId: 5,
          productName: 'Круассан классический',
          price: 120,
          quantity: 2,
        ),
      ],
      customerName: 'Лики',
      customerPhone: '+79001234567',
      pickupTime: DateTime(2026, 11, 16, 14, 30),
      paymentMethod: PaymentMethod.card,
      createdAt: DateTime(2026, 11, 16, 10, 0),
      status: OrderStatus.inProgress,
    );
  });

  testWidgets('OrderCapsule: number, status and time', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(
          body: OrderCapsule(order: order, onTap: () => taps++),
        ),
      ),
    );
    expect(find.text('Заказ №106 готовится'), findsOneWidget);
    expect(find.text('к 14:30'), findsOneWidget);
    await tester.tap(find.byKey(const Key('order_capsule')));
    expect(taps, 1);
  });

  testWidgets('OrderCapsule: no overflow at width 320', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    order = order.copyWith(status: OrderStatus.ready);
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(AppSpacing.l),
            child: OrderCapsule(order: order, onTap: () {}),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('к 14:30'), findsOneWidget);
  });
}
