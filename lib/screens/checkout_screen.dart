import 'package:korochka/data/bake_schedule.dart';
import 'package:korochka/data/bakery_store.dart';
import 'package:korochka/data/pickup_slots.dart';
import 'package:korochka/format/datetime.dart';
import 'package:korochka/format/price.dart';
import 'package:korochka/models/order.dart';
import 'package:korochka/theme.dart';
import 'package:material_ui/material_ui.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key, required this.store});

  final BakeryStore store;

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  DateTime? _chosenSlot;
  PaymentMethod _paymentMethod = PaymentMethod.card;
  String _comment = '';

  DateTime _findSelectedSlot(List<DateTime> slots) {
    final chosenSlot = _chosenSlot;
    if (chosenSlot != null && slots.contains(chosenSlot)) {
      return chosenSlot;
    }
    return slots.first;
  }

  Future<void> _confirmOrder() async {
    final store = widget.store;
    final order = store.placeOrder(
      pickupTime: _findSelectedSlot(listPickupSlots(store.now)),
      paymentMethod: _paymentMethod,
      comment: _comment,
    );
    if (order == null) {
      return;
    }
    final pickup = formatPickup(order.pickupTime, store.now);
    final total = formatPrice(order.total);
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text('Спасибо, ${order.customerName}!'),
        content: Text(
          'Заказ №${order.number} принят. Ждём вас $pickup. '
          'К оплате при получении: $total.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('К моим заказам'),
          ),
        ],
      ),
    );
    if (!mounted) {
      return;
    }
    Navigator.pop(context, order);
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final account = store.currentAccount;
    if (account == null) {
      return const Scaffold();
    }
    final slots = listPickupSlots(store.now);
    return Scaffold(
      appBar: AppBar(title: const Text('Оформление заказа')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.l),
        children: [
          Text('Получатель: ${account.name}, ${account.phone}'),
          const SizedBox(height: AppSpacing.xl),
          _buildSlotField(slots),
          if (slots.any((slot) => isWarmSlot(slot, store.cart)))
            const Padding(
              padding: EdgeInsets.only(top: AppSpacing.xs),
              child: Text(
                'Отмечены слоты, когда выпечка только из печи',
                style: AppTextStyles.caption,
              ),
            ),
          const SizedBox(height: AppSpacing.xl),
          const Text('Оплата при получении', style: AppTextStyles.caption),
          const SizedBox(height: AppSpacing.s),
          _buildPaymentSwitch(),
          const SizedBox(height: AppSpacing.xl),
          TextField(
            key: const Key('comment_field'),
            maxLength: 200,
            decoration: const InputDecoration(
              labelText: 'Комментарий (необязательно)',
            ),
            onChanged: (value) => _comment = value,
          ),
        ],
      ),
      bottomNavigationBar: _buildSummary(),
    );
  }

  String _formatSlot(DateTime slot) {
    final label = formatPickup(slot, widget.store.now);
    if (isWarmSlot(slot, widget.store.cart)) {
      return '$label · тёплым из печи';
    }
    return label;
  }

  Widget _buildSlotField(List<DateTime> slots) {
    return DropdownButtonFormField<DateTime>(
      key: const Key('slot_field'),
      isExpanded: true,
      initialValue: _findSelectedSlot(slots),
      decoration: const InputDecoration(labelText: 'Время самовывоза'),
      items: [
        for (final slot in slots)
          DropdownMenuItem(value: slot, child: Text(_formatSlot(slot))),
      ],
      onChanged: (slot) {
        setState(() {
          _chosenSlot = slot;
        });
      },
    );
  }

  Widget _buildPaymentSwitch() {
    return SegmentedButton(
      segments: [
        for (final method in PaymentMethod.values)
          ButtonSegment(value: method, label: Text(method.shortTitle)),
      ],
      selected: {_paymentMethod},
      onSelectionChanged: (selection) {
        setState(() {
          _paymentMethod = selection.first;
        });
      },
    );
  }

  Widget _buildSummary() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.l),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Итого: ${formatPrice(widget.store.cartTotal)}',
              style: AppTextStyles.price,
            ),
            const SizedBox(height: AppSpacing.m),
            FilledButton(
              key: const Key('confirm_order'),
              onPressed: _confirmOrder,
              child: const Text('Подтвердить заказ'),
            ),
          ],
        ),
      ),
    );
  }
}
