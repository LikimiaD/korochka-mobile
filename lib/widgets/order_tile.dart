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
    var title = 'Заказ №${order.number}';
    if (showCustomer) {
      title = '$title · ${order.customerName}';
    }
    final pickup = formatPickup(order.pickupTime, now);
    final total = formatPrice(order.total);
    return Card.outlined(
      key: Key('order_${order.number}'),
      margin: const EdgeInsets.only(bottom: AppSpacing.s),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.m),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title),
                    Text('$pickup · $total', style: AppTextStyles.caption),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.s),
              StatusChip(status: order.status),
            ],
          ),
        ),
      ),
    );
  }
}
