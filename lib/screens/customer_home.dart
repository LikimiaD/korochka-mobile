import 'package:korochka/data/bakery_store.dart';
import 'package:korochka/screens/auth_screen.dart';
import 'package:korochka/screens/cart_screen.dart';
import 'package:korochka/screens/catalog_screen.dart';
import 'package:korochka/screens/my_orders_screen.dart';
import 'package:korochka/theme.dart';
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

  @override
  Widget build(BuildContext context) {
    const titles = ['Корочка', 'Корзина', 'Мои заказы'];
    return Scaffold(
      appBar: AppBar(
        title: Text(titles[_tabIndex]),
        actions: [
          IconButton(
            onPressed: _logout,
            tooltip: 'Выйти',
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: _buildBody(),
      bottomNavigationBar: ListenableBuilder(
        listenable: widget.store,
        builder: (context, child) => _buildNavigationBar(),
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

  Widget _buildNavigationBar() {
    final cartCount = widget.store.cartCount;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Divider(height: 1),
        NavigationBar(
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
                backgroundColor: AppColors.accent,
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
        ),
      ],
    );
  }
}
