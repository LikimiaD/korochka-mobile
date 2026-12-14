import 'package:korochka/data/bakery_store.dart';
import 'package:korochka/data/sales_report.dart';
import 'package:korochka/widgets/sales_report_view.dart';
import 'package:material_ui/material_ui.dart';

class ReportScreen extends StatelessWidget {
  const ReportScreen({super.key, required this.store});

  final BakeryStore store;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, child) => SalesReportView(
        report: buildSalesReport(store.orders, store.now),
        day: store.now,
        products: store.listProducts(null),
      ),
    );
  }
}
