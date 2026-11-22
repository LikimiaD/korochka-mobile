import 'package:korochka/data/bakery_store.dart';
import 'package:korochka/format/datetime.dart';
import 'package:korochka/format/price.dart';
import 'package:korochka/models/order.dart';
import 'package:korochka/theme.dart';
import 'package:korochka/widgets/status_chip.dart';
import 'package:material_ui/material_ui.dart';

class OrderDetailsScreen extends StatelessWidget {
  const OrderDetailsScreen({
    super.key,
    required this.store,
    required this.orderNumber,
    required this.byStaff,
  });

  final BakeryStore store;
  final int orderNumber;
  final bool byStaff;

  Future<void> _cancelOrder(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Отменить заказ №$orderNumber?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Нет'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Да, отменить'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      store.cancelOrder(orderNumber, byStaff: byStaff);
    }
  }

  void _repeatOrder(BuildContext context, Order order) {
    final addedCount = store.repeatOrder(order.number);
    var message = 'Заказ добавлен в корзину';
    if (addedCount == 0) {
      message = 'Этих товаров сейчас нет в наличии';
    } else if (addedCount < order.items.length) {
      message = 'Добавлено частично: некоторых товаров нет в наличии';
    }
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, child) {
        final order = store.findOrder(orderNumber);
        if (order == null) {
          return const Scaffold();
        }
        return Scaffold(
          appBar: AppBar(title: Text('Заказ №${order.number}')),
          body: ListView(
            padding: const EdgeInsets.all(AppSpacing.l),
            children: [
              ..._buildInfo(order),
              const Divider(height: AppSpacing.xl),
              for (final item in order.items) _buildItem(item),
              const Divider(height: AppSpacing.xl),
              Text(
                'Итого: ${formatPrice(order.total)}',
                style: AppTextStyles.price,
              ),
            ],
          ),
          bottomNavigationBar: _buildActions(context, order),
        );
      },
    );
  }

  List<Widget> _buildInfo(Order order) {
    final pickup = formatPickup(order.pickupTime, store.now);
    return [
      Align(
        alignment: Alignment.centerLeft,
        child: StatusChip(status: order.status),
      ),
      const SizedBox(height: AppSpacing.s),
      if (!byStaff)
        Text(order.status.customerNote, style: AppTextStyles.caption),
      if (byStaff)
        Text('Покупатель: ${order.customerName}, ${order.customerPhone}'),
      const SizedBox(height: AppSpacing.s),
      Text('Получение: $pickup'),
      Text('Оплата: ${order.paymentMethod.title}'),
      if (order.comment.isNotEmpty) Text('Комментарий: ${order.comment}'),
    ];
  }

  Widget _buildItem(OrderItem item) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(item.productName),
          Row(
            children: [
              Expanded(
                child: Text(
                  '${item.quantity} × ${formatPrice(item.price)}',
                  style: AppTextStyles.caption,
                ),
              ),
              Text(formatPrice(item.total)),
            ],
          ),
        ],
      ),
    );
  }

  Widget? _buildActions(BuildContext context, Order order) {
    final actionTitle = order.status.actionTitle;
    final buttons = [
      if (byStaff && actionTitle != null)
        FilledButton(
          key: const Key('advance_status'),
          onPressed: () => store.advanceOrderStatus(orderNumber),
          child: Text(actionTitle),
        ),
      if (!byStaff)
        OutlinedButton(
          key: const Key('repeat_order'),
          onPressed: () => _repeatOrder(context, order),
          child: const Text('Повторить заказ'),
        ),
      if (order.status.canBeCancelled(byStaff: byStaff))
        OutlinedButton(
          key: const Key('cancel_order'),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.error,
            side: const BorderSide(color: AppColors.error),
          ),
          onPressed: () => _cancelOrder(context),
          child: const Text('Отменить заказ'),
        ),
    ];
    if (buttons.isEmpty) {
      return null;
    }
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.l),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpacing.s,
          children: buttons,
        ),
      ),
    );
  }
}
