import 'package:flutter_test/flutter_test.dart';
import 'package:korochka/data/sales_report.dart';
import 'package:korochka/data/seed_orders.dart';
import 'package:korochka/data/seed_products.dart';
import 'package:korochka/models/order.dart';
import 'package:korochka/theme.dart';
import 'package:korochka/widgets/product_image.dart';
import 'package:korochka/widgets/sales_report_view.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('SalesReportView: note instead of top without completed orders', (
    tester,
  ) async {
    final day = DateTime(2026, 11, 16, 10, 0);
    final orders = [
      for (final order in seedOrders(day))
        order.copyWith(status: OrderStatus.cancelled),
    ];
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(
          body: SalesReportView(
            report: buildSalesReport(orders, day),
            day: day,
            products: seedProducts(),
          ),
        ),
      ),
    );
    expect(find.text('Пока нет выданных заказов'), findsOneWidget);
    expect(find.text('0 ₽'), findsNWidgets(2));
  });

  testWidgets('SalesReportView: zero day', (tester) async {
    final day = DateTime(2026, 11, 16, 10, 0);
    final orders = [
      for (final order in seedOrders(day))
        order.copyWith(status: OrderStatus.cancelled),
    ];
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(
          body: SalesReportView(
            report: buildSalesReport(orders, day),
            day: day,
            products: seedProducts(),
          ),
        ),
      ),
    );
    expect(find.text('0 ₽'), findsNWidgets(2));
    expect(find.text('0'), findsNWidgets(2));
    expect(find.text('5'), findsOneWidget);
    expect(
      find.ancestor(
        of: find.text('Пока нет выданных заказов'),
        matching: find.byType(Card),
      ),
      findsOneWidget,
    );
    expect(find.byType(ProductImage), findsNothing);
  });

  testWidgets('SalesReportView: date of the day', (tester) async {
    final day = DateTime(2026, 11, 16, 10, 0);
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(
          body: SalesReportView(
            report: buildSalesReport(seedOrders(day), day),
            day: day,
            products: seedProducts(),
          ),
        ),
      ),
    );
    expect(find.text('16.11.2026'), findsOneWidget);
    expect(find.text('1 235 ₽'), findsOneWidget);
  });
}
