import 'dart:ui';

import 'package:korochka/data/bakery_store.dart';
import 'package:korochka/format/datetime.dart';
import 'package:korochka/models/order.dart';
import 'package:korochka/theme.dart';
import 'package:korochka/widgets/glass_icon_button.dart';
import 'package:korochka/widgets/glass_panel.dart';
import 'package:korochka/widgets/glow_background.dart';
import 'package:korochka/widgets/order_items_plate.dart';
import 'package:korochka/widgets/order_tracker.dart';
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
      builder: (context) => BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
        child: AlertDialog(
          title: Text('Отменить заказ №$orderNumber?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Нет'),
            ),
            TextButton(
              style: TextButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.error,
              ),
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Да, отменить'),
            ),
          ],
        ),
      ),
    );
    if (confirmed != true) {
      return;
    }
    final cancelled = store.cancelOrder(orderNumber);
    if (!cancelled && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Этот заказ уже нельзя отменить')),
      );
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
          return Scaffold(
            appBar: AppBar(leading: _buildBackButton(context)),
            body: const Center(child: Text('Заказ не найден')),
          );
        }
        final isCancelled = order.status == OrderStatus.cancelled;
        return Scaffold(
          extendBodyBehindAppBar: true,
          appBar: AppBar(
            leading: _buildBackButton(context),
            title: Text('Заказ №${order.number}'),
            actions: [
              if (byStaff || isCancelled) StatusChip(status: order.status),
              const SizedBox(width: AppSpacing.l),
            ],
          ),
          body: _buildBody(context, order, isCancelled),
          bottomNavigationBar: _buildActions(context, order),
        );
      },
    );
  }

  Widget _buildBackButton(BuildContext context) {
    return Center(
      child: GlassIconButton(
        icon: Icons.arrow_back_ios_new,
        tooltip: 'Назад',
        onPressed: () => Navigator.pop(context),
      ),
    );
  }

  Widget _buildBody(BuildContext context, Order order, bool isCancelled) {
    final details = Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.l),
      child: ListView(
        children: [
          if (!byStaff) _buildTracker(context, order),
          _buildInfo(context, order),
          OrderItemsPlate(order: order),
          const SizedBox(height: AppSpacing.l),
        ],
      ),
    );
    if (isCancelled) {
      return details;
    }
    return GlowBackground(glow: const Alignment(0, -0.6), child: details);
  }

  Widget _buildTracker(BuildContext context, Order order) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.m),
      child: GlassPanel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.m,
          children: [
            OrderTracker(status: order.status),
            Text(order.status.customerNote),
          ],
        ),
      ),
    );
  }

  Widget _buildInfo(BuildContext context, Order order) {
    final text = Theme.of(context).textTheme;
    final pickup = formatPickup(order.pickupTime, store.now);
    final showCode = !order.status.isFinal;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.m),
      child: GlassPanel(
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
            foregroundColor: Theme.of(context).colorScheme.error,
          ),
          onPressed: () => _cancelOrder(context),
          child: const Text('Отменить заказ'),
        ),
    ];
    if (buttons.isEmpty) {
      return null;
    }
    return SafeArea(
      minimum: const EdgeInsets.all(AppSpacing.l),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.s,
        children: buttons,
      ),
    );
  }
}
