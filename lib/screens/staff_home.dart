import 'package:korochka/data/bakery_store.dart';
import 'package:korochka/screens/auth_screen.dart';
import 'package:korochka/screens/report_screen.dart';
import 'package:korochka/screens/staff_orders_screen.dart';
import 'package:korochka/screens/stock_screen.dart';
import 'package:korochka/theme.dart';
import 'package:korochka/widgets/glass_panel.dart';
import 'package:korochka/widgets/glow_background.dart';
import 'package:material_ui/material_ui.dart';

class StaffHome extends StatefulWidget {
  const StaffHome({super.key, required this.store});

  final BakeryStore store;

  @override
  State<StaffHome> createState() => _StaffHomeState();
}

class _StaffHomeState extends State<StaffHome> {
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
    const titles = ['Очередь заказов', 'Товары в наличии', 'Отчёт за сегодня'];
    return Scaffold(
      extendBody: true,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: FittedBox(fit: BoxFit.scaleDown, child: Text(titles[_tabIndex])),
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
        glow: const Alignment(0, -0.7),
        child: SafeArea(child: _buildBody()),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(
          AppSpacing.l,
          0,
          AppSpacing.l,
          AppSpacing.s,
        ),
        child: GlassPanel(
          padding: EdgeInsets.zero,
          radius: AppRadius.bar,
          child: _buildNavigationBar(),
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_tabIndex == 0) {
      return StaffOrdersScreen(store: widget.store);
    }
    if (_tabIndex == 1) {
      return StockScreen(store: widget.store);
    }
    return ReportScreen(store: widget.store);
  }

  Widget _buildNavigationBar() {
    return NavigationBar(
      selectedIndex: _tabIndex,
      onDestinationSelected: (index) {
        setState(() {
          _tabIndex = index;
        });
      },
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.receipt_long_outlined),
          label: 'Заказы',
        ),
        NavigationDestination(
          icon: Icon(Icons.inventory_2_outlined),
          label: 'Товары',
        ),
        NavigationDestination(icon: Icon(Icons.bar_chart), label: 'Отчёт'),
      ],
    );
  }
}
