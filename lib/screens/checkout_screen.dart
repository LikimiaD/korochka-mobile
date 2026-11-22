import 'package:korochka/data/bake_schedule.dart';
import 'package:korochka/data/bakery_store.dart';
import 'package:korochka/data/pickup_slots.dart';
import 'package:korochka/format/datetime.dart';
import 'package:korochka/format/price.dart';
import 'package:korochka/models/order.dart';
import 'package:korochka/screens/my_orders_screen.dart';
import 'package:korochka/theme.dart';
import 'package:korochka/widgets/glass_icon_button.dart';
import 'package:korochka/widgets/glass_panel.dart';
import 'package:korochka/widgets/glow_background.dart';
import 'package:korochka/widgets/order_placed_dialog.dart';
import 'package:korochka/widgets/slot_chips.dart';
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
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => OrderPlacedDialog(order: order, now: store.now),
    );
    if (!mounted) {
      return;
    }
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => MyOrdersScreen(store: store)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final account = widget.store.currentAccount;
    if (account == null) {
      return const Scaffold();
    }
    return Scaffold(
      extendBody: true,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        leading: Center(
          child: GlassIconButton(
            icon: Icons.arrow_back_ios_new,
            tooltip: 'Назад',
            onPressed: () => Navigator.pop(context),
          ),
        ),
        title: const FittedBox(
          fit: BoxFit.scaleDown,
          child: Text('Оформление заказа'),
        ),
      ),
      body: GlowBackground(
        glow: const Alignment(0, -0.5),
        child: ListView(children: _buildForm(account.name, account.phone)),
      ),
      bottomNavigationBar: _buildSummary(),
    );
  }

  List<Widget> _buildForm(String name, String phone) {
    final store = widget.store;
    final text = Theme.of(context).textTheme;
    final slots = listPickupSlots(store.now);
    final selected = _findSelectedSlot(slots);
    return [
      _buildBlock(
        GlassPanel(
          child: Text('Получатель: $name, $phone', style: text.titleMedium),
        ),
      ),
      _buildBlock(
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.s,
          children: [
            Text('Время самовывоза', style: text.titleLarge),
            Text(formatPickup(selected, store.now)),
          ],
        ),
      ),
      SlotChips(
        slots: slots,
        selected: selected,
        cart: store.cart,
        onSelected: (slot) => setState(() => _chosenSlot = slot),
      ),
      if (slots.any((slot) => isWarmSlot(slot, store.cart)))
        _buildBlock(
          Text(
            'Отмечены слоты, когда выпечка только из печи',
            style: text.bodySmall,
          ),
        ),
      const SizedBox(height: AppSpacing.s),
      _buildBlock(Text('Оплата при получении', style: text.titleLarge)),
      _buildBlock(_buildPaymentSwitch()),
      _buildBlock(
        TextField(
          key: const Key('comment_field'),
          maxLength: 200,
          maxLines: 3,
          decoration: const InputDecoration(
            hintText: 'Комментарий (необязательно)',
          ),
          onChanged: (value) => _comment = value,
        ),
      ),
    ];
  }

  Widget _buildBlock(Widget child) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.l,
        0,
        AppSpacing.l,
        AppSpacing.m,
      ),
      child: child,
    );
  }

  Widget _buildPaymentSwitch() {
    return SegmentedButton(
      showSelectedIcon: false,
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
      minimum: const EdgeInsets.fromLTRB(
        AppSpacing.l,
        0,
        AppSpacing.l,
        AppSpacing.s,
      ),
      child: GlassPanel(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.m,
          children: [
            Text(
              'Итого: ${formatPrice(widget.store.cartTotal)}',
              style: Theme.of(context).textTheme.titleLarge,
            ),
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
