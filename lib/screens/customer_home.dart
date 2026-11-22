import 'package:korochka/data/bakery_store.dart';
import 'package:korochka/models/order.dart';
import 'package:korochka/screens/auth_screen.dart';
import 'package:korochka/screens/cart_screen.dart';
import 'package:korochka/screens/catalog_screen.dart';
import 'package:korochka/screens/my_orders_screen.dart';
import 'package:korochka/screens/order_details_screen.dart';
import 'package:korochka/theme.dart';
import 'package:korochka/widgets/glass_panel.dart';
import 'package:korochka/widgets/glow_background.dart';
import 'package:korochka/widgets/order_capsule.dart';
import 'package:material_ui/material_ui.dart';

class CustomerHome extends StatefulWidget {
  const CustomerHome({super.key, required this.store});

  final BakeryStore store;

  @override
  State<CustomerHome> createState() => _CustomerHomeState();
}

class _CustomerHomeState extends State<CustomerHome> {
  int _tabIndex = 0;

  void _logout() {
    widget.store.logoutAccount();
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => AuthScreen(store: widget.store)),
      (route) => false,
    );
  }

  void _openOrder(Order order) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => OrderDetailsScreen(
          store: widget.store,
          orderNumber: order.number,
          byStaff: false,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const titles = ['', 'Корзина', 'Мои заказы'];
    const glows = [Alignment(0, -0.7), Alignment(0, 0.7), Alignment(0, -0.7)];
    return Scaffold(
      extendBody: true,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(titles[_tabIndex]),
        titleTextStyle: Theme.of(context).textTheme.headlineMedium,
        actions: [
          IconButton(
            onPressed: _logout,
            tooltip: 'Выйти',
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: GlowBackground(
        glow: glows[_tabIndex],
        child: SafeArea(bottom: _tabIndex != 0, child: _buildBody()),
      ),
      bottomNavigationBar: ListenableBuilder(
        listenable: widget.store,
        builder: (context, child) => _buildBottomPanel(),
      ),
    );
  }

  Widget _buildBody() {
    if (_tabIndex == 0) {
      return CatalogScreen(store: widget.store);
    }
    if (_tabIndex == 1) {
      return CartScreen(
        store: widget.store,
        onOrderPlaced: () {
          setState(() {
            _tabIndex = 2;
          });
        },
      );
    }
    return MyOrdersScreen(store: widget.store);
  }

  Widget _buildBottomPanel() {
    final order = widget.store.activeOrder;
    return SafeArea(
      minimum: const EdgeInsets.fromLTRB(
        AppSpacing.l,
        0,
        AppSpacing.l,
        AppSpacing.s,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.s,
        children: [
          if (order != null)
            OrderCapsule(order: order, onTap: () => _openOrder(order)),
          GlassPanel(
            padding: EdgeInsets.zero,
            radius: AppRadius.bar,
            child: _buildNavigationBar(),
          ),
        ],
      ),
    );
  }

  Widget _buildNavigationBar() {
    final cartCount = widget.store.cartCount;
    return NavigationBar(
      selectedIndex: _tabIndex,
      onDestinationSelected: (index) {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        setState(() {
          _tabIndex = index;
        });
      },
      destinations: [
        const NavigationDestination(
          icon: Icon(Icons.storefront_outlined),
          label: 'Каталог',
        ),
        NavigationDestination(
          icon: Badge(
            isLabelVisible: cartCount > 0,
            backgroundColor: Theme.of(context).colorScheme.tertiary,
            label: Text('$cartCount'),
            child: const Icon(Icons.shopping_bag_outlined),
          ),
          label: 'Корзина',
        ),
        const NavigationDestination(
          icon: Icon(Icons.receipt_long_outlined),
          label: 'Заказы',
        ),
      ],
    );
  }
}
