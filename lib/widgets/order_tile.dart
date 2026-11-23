import 'package:korochka/format/datetime.dart';
import 'package:korochka/format/price.dart';
import 'package:korochka/models/order.dart';
import 'package:korochka/theme.dart';
import 'package:korochka/widgets/order_tracker.dart';
import 'package:korochka/widgets/status_chip.dart';
import 'package:material_ui/material_ui.dart';

class OrderTile extends StatelessWidget {
  const OrderTile({
    super.key,
    required this.order,
    required this.now,
    required this.showCustomer,
    required this.onTap,
    this.showTracker = false,
  });

  final Order order;
  final DateTime now;
  final bool showCustomer;
  final VoidCallback onTap;
  final bool showTracker;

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
          child: Column(
            spacing: AppSpacing.m,
            children: [
              _buildSummary(context),
              if (showTracker)
                OrderTracker(status: order.status, showLabels: false),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummary(BuildContext context) {
    final text = Theme.of(context).textTheme;
    var title = 'Заказ №${order.number}';
    if (showCustomer) {
      title = '$title · ${order.customerName}';
    }
    final pickup = formatPickup(order.pickupTime, now);
    final total = formatPrice(order.total);
    return Row(
      spacing: AppSpacing.s,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(title, style: text.titleMedium),
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text('$pickup · $total', style: text.bodySmall),
              ),
            ],
          ),
        ),
        StatusChip(status: order.status),
      ],
    );
  }
}
