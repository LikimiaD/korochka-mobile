import 'package:korochka/data/bakery_store.dart';
import 'package:korochka/data/sales_report.dart';
import 'package:korochka/format/datetime.dart';
import 'package:korochka/format/price.dart';
import 'package:korochka/theme.dart';
import 'package:korochka/widgets/glass_panel.dart';
import 'package:korochka/widgets/product_image.dart';
import 'package:material_ui/material_ui.dart';

const double reportPhotoSize = 40;

class ReportScreen extends StatelessWidget {
  const ReportScreen({super.key, required this.store});

  final BakeryStore store;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, child) => _buildReport(context),
    );
  }

  Widget _buildReport(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final report = buildSalesReport(store.orders, store.now);
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.l),
      children: [
        Text(formatDate(store.now), style: text.bodySmall),
        const SizedBox(height: AppSpacing.m),
        _buildRow([
          _buildTile(context, 'Выручка', formatPrice(report.revenue), 3),
          _buildTile(
            context,
            'Средний чек',
            formatPrice(report.averageCheck),
            2,
          ),
        ]),
        const SizedBox(height: AppSpacing.s),
        _buildRow([
          _buildTile(context, 'Заказов', '${report.ordersCount}', 1),
          _buildTile(context, 'Выдано', '${report.completedCount}', 1),
          _buildTile(context, 'Отменено', '${report.cancelledCount}', 1),
        ]),
        const SizedBox(height: AppSpacing.xl),
        Text('Топ-5 товаров', style: text.titleLarge),
        const SizedBox(height: AppSpacing.s),
        _buildTopProducts(context, report.topProducts),
      ],
    );
  }

  Widget _buildRow(List<Widget> tiles) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s,
        children: tiles,
      ),
    );
  }

  Widget _buildTile(
    BuildContext context,
    String title,
    String value,
    int flex,
  ) {
    final text = Theme.of(context).textTheme;
    return Expanded(
      flex: flex,
      child: GlassPanel(
        padding: const EdgeInsets.all(AppSpacing.m),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: text.bodySmall),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(value, style: text.displaySmall, maxLines: 1),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopProducts(BuildContext context, List<TopProduct> topProducts) {
    if (topProducts.isEmpty) {
      return Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.l),
          child: Text(
            'Пока нет выданных заказов',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
      );
    }
    return Card(
      margin: EdgeInsets.zero,
      child: Column(
        children: [
          for (var index = 0; index < topProducts.length; index++)
            _buildTopRow(context, index + 1, topProducts[index]),
        ],
      ),
    );
  }

  Widget _buildTopRow(BuildContext context, int place, TopProduct topProduct) {
    final product = store.findProduct(topProduct.productId);
    Widget? photo;
    if (product != null) {
      photo = ProductImage(product: product, size: reportPhotoSize);
    }
    return ListTile(
      leading: photo,
      title: Text('$place. ${topProduct.name}'),
      trailing: Text(
        '${topProduct.quantity} шт.',
        style: Theme.of(context).textTheme.bodyMedium,
      ),
    );
  }
}
