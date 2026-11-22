import 'package:korochka/data/bakery_store.dart';
import 'package:korochka/data/sales_report.dart';
import 'package:korochka/format/datetime.dart';
import 'package:korochka/format/price.dart';
import 'package:korochka/theme.dart';
import 'package:material_ui/material_ui.dart';

class ReportScreen extends StatelessWidget {
  const ReportScreen({super.key, required this.store});

  final BakeryStore store;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, child) {
        final report = buildSalesReport(store.orders, store.now);
        return ListView(
          padding: const EdgeInsets.all(AppSpacing.l),
          children: [
            Text(formatDate(store.now), style: AppTextStyles.caption),
            const SizedBox(height: AppSpacing.m),
            Row(
              children: [
                _buildCard('Выручка', formatPrice(report.revenue)),
                _buildCard('Средний чек', formatPrice(report.averageCheck)),
              ],
            ),
            Row(
              children: [
                _buildCard('Заказов', '${report.ordersCount}'),
                _buildCard('Выдано', '${report.completedCount}'),
                _buildCard('Отменено', '${report.cancelledCount}'),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),
            const Text('Топ-5 товаров', style: AppTextStyles.sectionTitle),
            const SizedBox(height: AppSpacing.s),
            ..._buildTopProducts(report.topProducts),
          ],
        );
      },
    );
  }

  Widget _buildCard(String title, String value) {
    return Expanded(
      child: Card.outlined(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.m),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppTextStyles.caption),
              const SizedBox(height: AppSpacing.xs),
              Text(value, style: AppTextStyles.sectionTitle),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildTopProducts(List<TopProduct> topProducts) {
    if (topProducts.isEmpty) {
      return [
        const Text('Пока нет выданных заказов', style: AppTextStyles.caption),
      ];
    }
    return [
      for (var index = 0; index < topProducts.length; index++)
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.s),
          child: Row(
            children: [
              Expanded(child: Text('${index + 1}. ${topProducts[index].name}')),
              Text('${topProducts[index].quantity} шт.'),
            ],
          ),
        ),
    ];
  }
}
