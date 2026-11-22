import 'dart:ui';

import 'package:korochka/format/datetime.dart';
import 'package:korochka/format/price.dart';
import 'package:korochka/models/order.dart';
import 'package:korochka/widgets/app_illustration.dart';
import 'package:material_ui/material_ui.dart';

class OrderPlacedDialog extends StatelessWidget {
  const OrderPlacedDialog({super.key, required this.order, required this.now});

  final Order order;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final pickup = formatPickup(order.pickupTime, now);
    final total = formatPrice(order.total);
    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
      child: AlertDialog(
        icon: const AppIllustration(
          name: 'glass_croissant',
          fallbackIcon: Icons.bakery_dining,
          size: 96,
        ),
        title: Text('Спасибо, ${order.customerName}!'),
        content: Text(
          'Заказ №${order.number} принят. Ждём вас $pickup. '
          'К оплате при получении: $total.',
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('К моим заказам'),
          ),
        ],
      ),
    );
  }
}
