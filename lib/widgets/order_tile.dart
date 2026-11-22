import 'package:korochka/format/datetime.dart';
import 'package:korochka/format/price.dart';
import 'package:korochka/models/order.dart';
import 'package:korochka/theme.dart';
import 'package:korochka/widgets/status_chip.dart';
import 'package:material_ui/material_ui.dart';

class OrderTile extends StatelessWidget {
  const OrderTile({
    super.key,
    required this.order,
    required this.now,
    required this.showCustomer,
    required this.onTap,
  });

  final Order order;
  final DateTime now;
  final bool showCustomer;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      key: Key('order_${order.number}'),
      margin: const EdgeInsets.only(bottom: AppSpacing.s),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.l),
          child: Row(
            spacing: AppSpacing.s,
            children: [
              Expanded(child: _buildDetails(context)),
              StatusChip(status: order.status),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetails(BuildContext context) {
    final text = Theme.of(context).textTheme;
    var title = 'Заказ №${order.number}';
    if (showCustomer) {
      title = '$title · ${order.customerName}';
    }
    final pickup = formatPickup(order.pickupTime, now);
    final total = formatPrice(order.total);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: text.titleMedium),
        Text('$pickup · $total', style: text.bodySmall),
      ],
    );
  }
}
