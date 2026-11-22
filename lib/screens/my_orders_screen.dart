import 'package:korochka/data/bakery_store.dart';
import 'package:korochka/data/loyalty.dart';
import 'package:korochka/models/order.dart';
import 'package:korochka/screens/order_details_screen.dart';
import 'package:korochka/theme.dart';
import 'package:korochka/widgets/app_illustration.dart';
import 'package:korochka/widgets/loyalty_card_view.dart';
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
        return ListView(
          padding: const EdgeInsets.all(AppSpacing.l),
          children: [
            LoyaltyCardView(card: buildLoyaltyCard(orders)),
            if (orders.isEmpty) _buildEmptyList(),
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
    return const Padding(
      padding: EdgeInsets.only(top: AppSpacing.xl),
      child: Column(
        children: [
          AppIllustration(
            name: 'empty_orders',
            fallbackIcon: Icons.receipt_long_outlined,
          ),
          SizedBox(height: AppSpacing.l),
          Text('У вас пока нет заказов', style: AppTextStyles.sectionTitle),
        ],
      ),
    );
  }
}
