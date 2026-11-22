import 'package:korochka/data/bakery_store.dart';
import 'package:korochka/models/order.dart';
import 'package:korochka/screens/order_details_screen.dart';
import 'package:korochka/theme.dart';
import 'package:korochka/widgets/app_illustration.dart';
import 'package:korochka/widgets/glass_icon_button.dart';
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
    return Scaffold(
      appBar: AppBar(
        leading: Center(
          child: GlassIconButton(
            icon: Icons.arrow_back_ios_new,
            tooltip: 'Назад',
            onPressed: () => Navigator.pop(context),
          ),
        ),
        title: const Text('Мои заказы'),
      ),
      body: ListenableBuilder(
        listenable: store,
        builder: (context, child) => _buildOrders(context),
      ),
    );
  }

  Widget _buildOrders(BuildContext context) {
    final orders = store.myOrders;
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
            Text(
              'У вас пока нет заказов',
              style: Theme.of(context).textTheme.titleLarge,
            ),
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
            now: store.now,
            showCustomer: false,
            onTap: () => _openOrder(context, order),
          ),
      ],
    );
  }
}
