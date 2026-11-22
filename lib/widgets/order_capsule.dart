import 'package:korochka/format/datetime.dart';
import 'package:korochka/models/order.dart';
import 'package:korochka/theme.dart';
import 'package:korochka/widgets/glass_panel.dart';
import 'package:material_ui/material_ui.dart';

class OrderCapsule extends StatelessWidget {
  const OrderCapsule({super.key, required this.order, required this.onTap});

  final Order order;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GestureDetector(
      key: const Key('order_capsule'),
      onTap: onTap,
      child: GlassPanel(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.l,
          vertical: AppSpacing.m,
        ),
        child: Row(
          spacing: AppSpacing.s,
          children: [
            Icon(Icons.circle, size: 10, color: theme.colorScheme.tertiary),
            Expanded(
              child: Text(
                'Заказ №${order.number} ${order.status.capsuleNote}',
                style: theme.textTheme.titleMedium,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Text('к ${formatTime(order.pickupTime)}'),
          ],
        ),
      ),
    );
  }
}
