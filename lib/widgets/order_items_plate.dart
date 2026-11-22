import 'package:korochka/format/price.dart';
import 'package:korochka/models/order.dart';
import 'package:korochka/theme.dart';
import 'package:material_ui/material_ui.dart';

class OrderItemsPlate extends StatelessWidget {
  const OrderItemsPlate({super.key, required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.l),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final item in order.items) _buildItem(text, item),
            const Divider(),
            Text('Итого: ${formatPrice(order.total)}', style: text.titleLarge),
          ],
        ),
      ),
    );
  }

  Widget _buildItem(TextTheme text, OrderItem item) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s),
      child: Row(
        spacing: AppSpacing.s,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.productName, style: text.titleMedium),
                Text(
                  '${item.quantity} × ${formatPrice(item.price)}',
                  style: text.bodySmall,
                ),
              ],
            ),
          ),
          Text(formatPrice(item.total), style: text.titleSmall),
        ],
      ),
    );
  }
}
