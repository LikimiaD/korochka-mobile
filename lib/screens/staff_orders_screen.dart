import 'package:korochka/data/bakery_store.dart';
import 'package:korochka/models/order.dart';
import 'package:korochka/screens/order_details_screen.dart';
import 'package:korochka/theme.dart';
import 'package:korochka/widgets/app_illustration.dart';
import 'package:korochka/widgets/order_tile.dart';
import 'package:material_ui/material_ui.dart';

class StaffOrdersScreen extends StatefulWidget {
  const StaffOrdersScreen({super.key, required this.store});

  final BakeryStore store;

  @override
  State<StaffOrdersScreen> createState() => _StaffOrdersScreenState();
}

class _StaffOrdersScreenState extends State<StaffOrdersScreen> {
  StaffOrdersFilter _filter = StaffOrdersFilter.active;

  void _openOrder(Order order) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (context) => OrderDetailsScreen(
          store: widget.store,
          orderNumber: order.number,
          byStaff: true,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, child) {
        final orders = widget.store.listStaffOrders(_filter);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildChips(),
            Expanded(child: _buildOrders(orders)),
          ],
        );
      },
    );
  }

  Widget _buildChips() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.l),
      child: Row(
        children: [
          for (final filter in StaffOrdersFilter.values)
            Padding(
              padding: const EdgeInsets.only(right: AppSpacing.s),
              child: ChoiceChip(
                label: Text(filter.title),
                selected: _filter == filter,
                onSelected: (selected) {
                  setState(() {
                    _filter = filter;
                  });
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildOrders(List<Order> orders) {
    if (orders.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpacing.l,
          children: [
            const AppIllustration(
              name: 'glass_receipt',
              fallbackIcon: Icons.receipt_long_outlined,
            ),
            Text('Заказов нет', style: Theme.of(context).textTheme.titleLarge),
          ],
        ),
      );
    }
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.l),
      children: [
        for (final order in orders)
          OrderTile(
            order: order,
            now: widget.store.now,
            showCustomer: true,
            onTap: () => _openOrder(order),
          ),
      ],
    );
  }
}
