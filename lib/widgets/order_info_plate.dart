import 'package:korochka/format/datetime.dart';
import 'package:korochka/models/order.dart';
import 'package:korochka/theme.dart';
import 'package:korochka/widgets/glass_panel.dart';
import 'package:material_ui/material_ui.dart';

class OrderInfoPlate extends StatelessWidget {
  const OrderInfoPlate({
    super.key,
    required this.order,
    required this.now,
    required this.byStaff,
  });

  final Order order;
  final DateTime now;
  final bool byStaff;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final pickup = formatPickup(order.pickupTime, now);
    final showCode = !order.status.isFinal;
    return GlassPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.xs,
        children: [
          if (showCode && !byStaff) ...[
            Text('Код выдачи', style: text.bodySmall),
            Text('${order.pickupCode}', style: text.displaySmall),
            Text('Назовите на кассе', style: text.bodySmall),
            const Divider(),
          ],
          if (byStaff)
            Text('Покупатель: ${order.customerName}, ${order.customerPhone}'),
          Text('Получение: $pickup'),
          Text('Оплата: ${order.paymentMethod.title}'),
          if (order.comment.isNotEmpty) Text('Комментарий: ${order.comment}'),
          if (showCode && byStaff) Text('Код выдачи: ${order.pickupCode}'),
        ],
      ),
    );
  }
}
