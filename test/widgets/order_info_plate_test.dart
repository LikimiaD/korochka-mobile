import 'package:flutter_test/flutter_test.dart';
import 'package:korochka/models/order.dart';
import 'package:korochka/theme.dart';
import 'package:korochka/widgets/order_info_plate.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('OrderInfoPlate: customer sees the pickup code', (tester) async {
    final order = Order(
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
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(
          body: OrderInfoPlate(
            order: order,
            now: DateTime(2026, 11, 16, 10, 0),
            byStaff: false,
          ),
        ),
      ),
    );
    expect(find.text('Код выдачи'), findsOneWidget);
    expect(find.text('422'), findsOneWidget);
    expect(find.text('Получение: сегодня, 14:30'), findsOneWidget);
    expect(find.text('Оплата: Картой при получении'), findsOneWidget);
    expect(find.textContaining('Покупатель'), findsNothing);
  });

  testWidgets('OrderInfoPlate: staff sees the customer', (tester) async {
    final order = Order(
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
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(
          body: OrderInfoPlate(
            order: order,
            now: DateTime(2026, 11, 16, 10, 0),
            byStaff: true,
          ),
        ),
      ),
    );
    expect(find.text('Покупатель: Лики, +79001234567'), findsOneWidget);
    expect(find.text('Код выдачи: 422'), findsOneWidget);
    expect(find.text('Код выдачи'), findsNothing);
  });

  testWidgets('OrderInfoPlate: no code for a finished order', (tester) async {
    final order = Order(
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
      status: OrderStatus.completed,
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(
          body: OrderInfoPlate(
            order: order,
            now: DateTime(2026, 11, 16, 10, 0),
            byStaff: false,
          ),
        ),
      ),
    );
    expect(find.text('Код выдачи'), findsNothing);
    expect(find.text('422'), findsNothing);
  });
}
