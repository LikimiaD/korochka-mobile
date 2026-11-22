import 'package:korochka/data/bakery_store.dart';
import 'package:korochka/models/order.dart';
import 'package:korochka/screens/order_details_screen.dart';
import 'package:korochka/theme.dart';
import 'package:korochka/widgets/order_tile.dart';
import 'package:material_ui/material_ui.dart';

class MyOrdersScreen extends StatelessWidget {
  const MyOrdersScreen({super.key, required this.store});

  final BakeryStore store;

  void _openOrder(BuildContext context, Order order) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => OrderDetailsScreen(
          store: store,
          orderNumber: order.number,
          byStaff: false,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, child) {
        final orders = store.myOrders;
        if (orders.isEmpty) {
          return _buildEmptyList();
        }
        return ListView(
          padding: const EdgeInsets.all(AppSpacing.l),
          children: [
            for (final order in orders)
              OrderTile(
                order: order,
                now: store.now,
                showCustomer: false,
                onTap: () => _openOrder(context, order),
              ),
          ],
        );
      },
    );
  }

  Widget _buildEmptyList() {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.receipt_long_outlined,
            size: 64,
            color: AppColors.textMuted,
          ),
          SizedBox(height: AppSpacing.l),
          Text('У вас пока нет заказов', style: AppTextStyles.sectionTitle),
        ],
      ),
    );
  }
}
